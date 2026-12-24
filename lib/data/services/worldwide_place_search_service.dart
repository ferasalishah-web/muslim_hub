import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// A worldwide place (village, town, tehsil, suburb, or city) resolved via
/// OpenStreetMap Photon geocoding (HTTPS-only, zero API key, zero tracking).
class WorldwidePlace {
  const WorldwidePlace({
    required this.name,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    this.region,
    this.placeType,
  });

  final String name;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String? region;
  final String? placeType;

  /// Converts 2-letter ISO country code (e.g. `PK`) to flag emoji (`🇵🇰`).
  String get flagEmoji {
    final code = countryCode.trim().toUpperCase();
    if (code.length != 2) return '';
    final a = code.codeUnitAt(0);
    final b = code.codeUnitAt(1);
    if (a < 65 || a > 90 || b < 65 || b > 90) return '';
    return String.fromCharCodes([0x1F1E6 + (a - 65), 0x1F1E6 + (b - 65)]);
  }

  /// Concise secondary line: e.g. "Khyber Pakhtunkhwa, Pakistan".
  String get subtitle {
    final parts = <String>[
      if (region != null &&
          region!.trim().isNotEmpty &&
          region!.trim().toLowerCase() != name.trim().toLowerCase())
        region!.trim(),
      if (country.trim().isNotEmpty) country.trim(),
    ];
    return parts.join(', ');
  }
}

/// Privacy-first HTTPS geocoding search backed by OpenStreetMap Photon.
/// Supports millions of villages, towns, tehsils, and cities worldwide with
/// zero API keys, zero personal data sent, and graceful offline fallback.
class WorldwidePlaceSearchService {
  const WorldwidePlaceSearchService();

  static const Duration _timeout = Duration(seconds: 6);

  Future<List<WorldwidePlace>> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) return const [];

    final uri = Uri.https('photon.komoot.io', '/api/', {
      'q': query,
      'limit': '12',
      'lang': 'en',
    });

    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(uri).timeout(_timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'MuslimHubApp/1.0 (PrayerTimesLocationSearch)',
      );
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != 200) return const [];

      final body = await response.transform(utf8.decoder).join().timeout(_timeout);
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return const [];

      final features = decoded['features'];
      if (features is! List) return const [];

      final results = <WorldwidePlace>[];
      final seenKeys = <String>{};

      for (final item in features) {
        if (item is! Map<String, dynamic>) continue;
        final geometry = item['geometry'];
        final properties = item['properties'];
        if (geometry is! Map<String, dynamic> ||
            properties is! Map<String, dynamic>) {
          continue;
        }
        final coords = geometry['coordinates'];
        if (coords is! List || coords.length < 2) continue;

        final lng = (coords[0] as num?)?.toDouble();
        final lat = (coords[1] as num?)?.toDouble();
        if (lat == null || lng == null) continue;

        final name = (properties['name'] as String?)?.trim() ??
            (properties['city'] as String?)?.trim() ??
            '';
        final country = (properties['country'] as String?)?.trim() ?? '';
        final countryCode =
            (properties['countrycode'] as String?)?.trim().toUpperCase() ?? '';
        final state = (properties['state'] as String?)?.trim();
        final county = (properties['county'] as String?)?.trim();
        final region = (state != null && state.isNotEmpty) ? state : county;
        final osmValue = (properties['osm_value'] as String?)?.trim();

        if (name.isEmpty || country.isEmpty) continue;

        final dedupeKey =
            '${name.toLowerCase()}|${(region ?? '').toLowerCase()}|$countryCode';
        if (!seenKeys.add(dedupeKey)) continue;

        results.add(
          WorldwidePlace(
            name: name,
            country: country,
            countryCode: countryCode,
            latitude: lat,
            longitude: lng,
            region: region,
            placeType: osmValue,
          ),
        );
      }

      return results;
    } catch (e) {
      debugPrint('[WorldwidePlaceSearch] Search skipped/offline: $e');
      return const [];
    } finally {
      client.close(force: true);
    }
  }

  /// Reverse-geocodes exact GPS coordinates to the most granular village,
  /// hamlet, town, suburb, or city name using OpenStreetMap Nominatim (primary)
  /// and Photon (fallback). Returns `null` when offline so callers can fall
  /// back seamlessly to native device geocoding.
  Future<WorldwidePlace?> reverseGeocodeVillage({
    required double latitude,
    required double longitude,
  }) async {
    final nominatim = await _reverseViaNominatim(latitude, longitude);
    if (nominatim != null) return nominatim;
    return _reverseViaPhoton(latitude, longitude);
  }

  Future<WorldwidePlace?> _reverseViaNominatim(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': latitude.toStringAsFixed(6),
      'lon': longitude.toStringAsFixed(6),
      'zoom': '14',
      'addressdetails': '1',
      'accept-language': 'en',
    });

    const reverseTimeout = Duration(milliseconds: 2500);
    final client = HttpClient()..connectionTimeout = reverseTimeout;
    try {
      final request = await client.getUrl(uri).timeout(reverseTimeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'MuslimHubApp/1.0 (PrayerTimesVillageReverseGeocode)',
      );
      final response = await request.close().timeout(reverseTimeout);
      if (response.statusCode != 200) return null;

      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(reverseTimeout);
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;

      final address = decoded['address'];
      if (address is! Map<String, dynamic>) return null;

      String? firstValid(List<String> keys) {
        for (final key in keys) {
          final raw = (address[key] as String?)?.trim();
          if (raw != null &&
              raw.length >= 2 &&
              !raw.contains('+') &&
              !RegExp(r'^[\d\s\-/]+$').hasMatch(raw)) {
            return raw;
          }
        }
        return null;
      }

      // Strict village-first hierarchy for rural & urban accuracy worldwide
      final name = firstValid(const [
        'village',
        'hamlet',
        'town',
        'suburb',
        'neighbourhood',
        'quarter',
        'city_district',
        'municipality',
        'city',
        'county',
        'state_district',
        'state',
      ]);
      final country = (address['country'] as String?)?.trim() ?? '';
      final countryCode =
          (address['country_code'] as String?)?.trim().toUpperCase() ?? '';
      final region = firstValid(const ['state', 'county', 'state_district']);

      if (name == null || country.isEmpty) return null;

      return WorldwidePlace(
        name: name,
        country: country,
        countryCode: countryCode,
        latitude: latitude,
        longitude: longitude,
        region: region,
      );
    } catch (e) {
      debugPrint('[WorldwidePlaceSearch] Nominatim reverse skipped: $e');
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<WorldwidePlace?> _reverseViaPhoton(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('photon.komoot.io', '/reverse', {
      'lat': latitude.toStringAsFixed(6),
      'lon': longitude.toStringAsFixed(6),
      'lang': 'en',
    });

    const reverseTimeout = Duration(milliseconds: 2500);
    final client = HttpClient()..connectionTimeout = reverseTimeout;
    try {
      final request = await client.getUrl(uri).timeout(reverseTimeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'MuslimHubApp/1.0 (PrayerTimesVillageReverseGeocode)',
      );
      final response = await request.close().timeout(reverseTimeout);
      if (response.statusCode != 200) return null;

      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(reverseTimeout);
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;

      final features = decoded['features'];
      if (features is! List || features.isEmpty) return null;
      final first = features.first;
      if (first is! Map<String, dynamic>) return null;
      final props = first['properties'];
      if (props is! Map<String, dynamic>) return null;

      String? firstValid(List<String> keys) {
        for (final key in keys) {
          final raw = (props[key] as String?)?.trim();
          if (raw != null &&
              raw.length >= 2 &&
              !raw.contains('+') &&
              !RegExp(r'^[\d\s\-/]+$').hasMatch(raw)) {
            return raw;
          }
        }
        return null;
      }

      final name = firstValid(const [
        'locality',
        'district',
        'name',
        'city',
        'county',
        'state',
      ]);
      final country = (props['country'] as String?)?.trim() ?? '';
      final countryCode =
          (props['countrycode'] as String?)?.trim().toUpperCase() ?? '';
      final region = firstValid(const ['state', 'county']);

      if (name == null || country.isEmpty) return null;

      return WorldwidePlace(
        name: name,
        country: country,
        countryCode: countryCode,
        latitude: latitude,
        longitude: longitude,
        region: region,
      );
    } catch (e) {
      debugPrint('[WorldwidePlaceSearch] Photon reverse skipped: $e');
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

final worldwidePlaceSearchServiceProvider =
    Provider<WorldwidePlaceSearchService>(
  (ref) => const WorldwidePlaceSearchService(),
);

