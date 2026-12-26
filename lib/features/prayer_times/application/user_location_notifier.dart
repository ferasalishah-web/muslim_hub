import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/geocoding_service.dart';
import 'package:muslim_hub/data/services/worldwide_place_search_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Result of an automatic GPS location request so the UI can give honest,
/// actionable feedback (e.g. opening Location settings when GPS is OFF)
/// instead of misleadingly saying "permission denied".
enum LocationUpdateResult {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  failed,
}

final userLocationNotifierProvider =
    NotifierProvider<UserLocationNotifier, UserLocation?>(
      UserLocationNotifier.new,
    );

class UserLocationNotifier extends Notifier<UserLocation?> {
  late final SharedPreferences _sharedPreferences = ref.read(
    sharedPreferencesProvider,
  );

  @override
  UserLocation? build() {
    final location = _sharedPreferences.getUserLocation();
    if (location != null) {
      if (location.city == null && location.country == null) {
        _reverseGeocodeLegacyLocation(location);
      } else {
        Future.microtask(() {
          if (ref.mounted) {
            ref
                .read(prayerTimesSettingsNotifierProvider.notifier)
                .syncCountryDefaultsIfNeeded(
                  country: location.country,
                  countryCode: location.countryCode,
                );
          }
        });
      }
    }
    return location;
  }

  Future<void> _reverseGeocodeLegacyLocation(UserLocation location) async {
    final resolved = await _reverseGeocodeVillageFirst(
      location.latitude,
      location.longitude,
    );
    if (resolved.city == null && resolved.country == null) return;

    final newLocation = UserLocation(
      location.latitude,
      location.longitude,
      city: resolved.city,
      country: resolved.country,
      countryCode: resolved.countryCode,
      source: location.source,
    );
    state = newLocation;
    await _sharedPreferences.setUserLocation(newLocation);
    if (ref.mounted) {
      ref
          .read(prayerTimesSettingsNotifierProvider.notifier)
          .syncCountryDefaultsIfNeeded(
            country: newLocation.country,
            countryCode: newLocation.countryCode,
          );
    }
  }

  /// Acquires a fast, non-hanging device position suitable for village-level
  /// prayer times:
  /// 1) Fails fast if device Location Service is disabled.
  /// 2) Requests `LocationAccuracy.medium` (fused Wi-Fi/Cell/GPS, resolves in
  ///    <1s indoors vs 20-60s for `high` satellite lock) with a strict 6s cap.
  /// 3) Falls back immediately to `getLastKnownPosition()` on timeout.
  Future<Position?> _acquireFastPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
    } catch (e) {
      debugPrint(
        '[UserLocation] Live fix timed out/failed ($e) — using last known position',
      );
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  /// Resolves GPS coordinates to the most granular village/town/city name
  /// with parallel OSM + native lookup so offline/slow networks never stall:
  /// 1) Fires OSM Village Reverse Geocoding (2.5s cap) and native device
  ///    `placemarkFromCoordinates` (2.5s cap) in parallel.
  /// 2) Waits at most 3s total; prefers OSM village-level result
  ///    (`village`/`hamlet`/`town`) when available, otherwise falls back
  ///    immediately to the already-resolved native placemark.
  Future<({String? city, String? country, String? countryCode})>
  _reverseGeocodeVillageFirst(double latitude, double longitude) async {
    final osmFuture = ref
        .read(worldwidePlaceSearchServiceProvider)
        .reverseGeocodeVillage(latitude: latitude, longitude: longitude)
        .timeout(const Duration(seconds: 3))
        .catchError((_) => null);

    final nativeFuture = placemarkFromCoordinates(latitude, longitude)
        .timeout(const Duration(milliseconds: 2500))
        .catchError((_) => <Placemark>[]);

    final results = await Future.wait([osmFuture, nativeFuture]);
    final osmPlace = results[0] as WorldwidePlace?;
    if (osmPlace != null) {
      debugPrint(
        '[UserLocation] ✓ Village-first OSM reverse: ${osmPlace.name}, ${osmPlace.country} (${osmPlace.countryCode})',
      );
      return (
        city: osmPlace.name,
        country: osmPlace.country,
        countryCode: osmPlace.countryCode.isNotEmpty
            ? osmPlace.countryCode
            : null,
      );
    }

    final placemarks = results[1] as List<Placemark>;
    if (placemarks.isNotEmpty) {
      final pm = placemarks.first;
      return (
        city: _resolveBestPlaceName(pm),
        country: pm.country,
        countryCode: pm.isoCountryCode,
      );
    }

    return (city: null, country: null, countryCode: null);
  }

  Future<LocationUpdateResult> updateUserLocationWithStatus() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return LocationUpdateResult.permissionDenied;
      }

      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        return LocationUpdateResult.permissionDeniedForever;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationUpdateResult.serviceDisabled;
      }

      final position = await _acquireFastPosition();
      if (position == null) return LocationUpdateResult.failed;

      // Phase 1 (Instant): publish coordinates immediately so prayer times
      // update on screen in <0.1s without waiting for network reverse geocode.
      final initialLocation = UserLocation(
        position.latitude,
        position.longitude,
        city: state?.city,
        country: state?.country,
        countryCode: state?.countryCode,
        source: UserLocationSource.automatic,
      );
      state = initialLocation;
      await _sharedPreferences.setUserLocation(initialLocation);

      // Phase 2 (Parallel village-first name lookup): update card & defaults
      // as soon as the village/town name resolves.
      final resolved = await _reverseGeocodeVillageFirst(
        position.latitude,
        position.longitude,
      );
      if (resolved.city != null || resolved.country != null) {
        final fullLocation = UserLocation(
          position.latitude,
          position.longitude,
          city: resolved.city,
          country: resolved.country,
          countryCode: resolved.countryCode,
          source: UserLocationSource.automatic,
        );
        state = fullLocation;
        await _sharedPreferences.setUserLocation(fullLocation);
        if (ref.mounted) {
          ref
              .read(prayerTimesSettingsNotifierProvider.notifier)
              .syncCountryDefaultsIfNeeded(
                country: fullLocation.country,
                countryCode: fullLocation.countryCode,
              );
        }
      }
      return LocationUpdateResult.success;
    } catch (e) {
      debugPrint('[UserLocation] Auto update failed: $e');
      return LocationUpdateResult.failed;
    }
  }

  Future<bool> updateUserLocation() async {
    return (await updateUserLocationWithStatus()) ==
        LocationUpdateResult.success;
  }

  /// Resolves the most granular human-readable village/town/city name from a
  /// reverse-geocoded [Placemark], prioritizing village/sub-locality names
  /// (e.g., "Urmar Payan") over broader district/city fallbacks while filtering
  /// out raw plus-codes or numeric-only strings.
  static String? _resolveBestPlaceName(Placemark pm) {
    bool isMeaningful(String? raw) {
      if (raw == null) return false;
      final trimmed = raw.trim();
      if (trimmed.length < 2) return false;
      if (trimmed.contains('+')) return false; // Google Plus Code
      if (RegExp(r'^[\d\s\-/]+$').hasMatch(trimmed)) return false;
      return true;
    }

    for (final candidate in [
      pm.subLocality,
      pm.locality,
      pm.subAdministrativeArea,
      pm.administrativeArea,
    ]) {
      if (isMeaningful(candidate)) return candidate!.trim();
    }
    return null;
  }

  Future<bool> setManualLocation({
    required String country,
    required String countryCode,
    required String city,
  }) async {
    try {
      final geocodingService = ref.read(geocodingServiceProvider);
      final coords = await geocodingService.resolveCoordinates(
        city: city,
        country: country,
        countryCode: countryCode,
      );
      if (coords == null) {
        debugPrint('[UserLocation] Geocoding returned null for $city, $country');
        return false;
      }

      final location = UserLocation(
        coords.latitude,
        coords.longitude,
        city: city,
        country: country,
        countryCode: countryCode,
        timezone: coords.timezone,
        source: UserLocationSource.manual,
      );
      state = location;
      await _sharedPreferences.setUserLocation(location);
      if (ref.mounted) {
        ref
            .read(prayerTimesSettingsNotifierProvider.notifier)
            .syncCountryDefaultsIfNeeded(
              country: location.country,
              countryCode: location.countryCode,
            );
      }
      debugPrint(
        '[UserLocation] ✓ Set manual location to $city ($countryCode): (${coords.latitude}, ${coords.longitude}) tz: ${coords.timezone}',
      );
      return true;
    } catch (error) {
      debugPrint('Manual location geocoding failed: $error');
      return false;
    }
  }

  /// Directly saves a worldwide village/town/city with pre-resolved coordinates
  /// from [WorldwidePlaceSearchService] and syncs regional prayer defaults.
  Future<bool> setExactManualLocation({
    required double latitude,
    required double longitude,
    required String city,
    required String country,
    required String countryCode,
  }) async {
    try {
      final location = UserLocation(
        latitude,
        longitude,
        city: city,
        country: country,
        countryCode: countryCode,
        source: UserLocationSource.manual,
      );
      state = location;
      await _sharedPreferences.setUserLocation(location);
      if (ref.mounted) {
        ref
            .read(prayerTimesSettingsNotifierProvider.notifier)
            .syncCountryDefaultsIfNeeded(
              country: location.country,
              countryCode: location.countryCode,
            );
      }
      debugPrint(
        '[UserLocation] ✓ Set exact manual location to $city ($countryCode): ($latitude, $longitude)',
      );
      return true;
    } catch (error) {
      debugPrint('Exact manual location save failed: $error');
      return false;
    }
  }

  /// Silently requests location if not already saved.
  /// Called automatically on first app load.
  Future<void> autoRequestLocationIfNeeded() async {
    // Already have a saved location
    if (state != null) return;

    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final newPermission = await Geolocator.requestPermission();
        if (newPermission == LocationPermission.denied ||
            newPermission == LocationPermission.deniedForever) {
          return; // User denied, don't force
        }
      } else if (permission == LocationPermission.deniedForever) {
        return; // Can't request, don't bother
      }

      final position = await _acquireFastPosition();
      if (position == null) return;

      final resolved = await _reverseGeocodeVillageFirst(
        position.latitude,
        position.longitude,
      );

      final location = UserLocation(
        position.latitude,
        position.longitude,
        city: resolved.city,
        country: resolved.country,
        countryCode: resolved.countryCode,
        source: UserLocationSource.automatic,
      );
      state = location;
      await _sharedPreferences.setUserLocation(location);
      if (ref.mounted) {
        ref
            .read(prayerTimesSettingsNotifierProvider.notifier)
            .syncCountryDefaultsIfNeeded(
              country: location.country,
              countryCode: location.countryCode,
            );
      }
    } catch (_) {
      // Silently fail — user will see the placeholder
    }
  }
}

extension UserLocationX on SharedPreferences {
  UserLocation? getUserLocation() {
    final value = getString(UserLocation.prefsKey);
    if (value == null || value.isEmpty) return null;
    return UserLocation.fromMap(jsonDecode(value) as Map<String, dynamic>);
  }

  Future<void> setUserLocation(UserLocation location) async {
    await setString(UserLocation.prefsKey, jsonEncode(location.toMap()));
  }
}
