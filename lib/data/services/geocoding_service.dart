import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart' as native_geo;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;

class GeocodingCoordinates {
  final double latitude;
  final double longitude;
  final String? timezone;
  final String? displayName;
  final String? country;
  final String? countryCode;

  const GeocodingCoordinates({
    required this.latitude,
    required this.longitude,
    this.timezone,
    this.displayName,
    this.country,
    this.countryCode,
  });
}

final geocodingServiceProvider = Provider<GeocodingService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return GeocodingService(client: client);
});

class GeocodingService {
  GeocodingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Resolves coordinates for a given city and country using a 3-tier fallback:
  /// 1. Open-Meteo Geocoding API (Fast, Free, No API key, includes Timezone)
  /// 2. OpenStreetMap Nominatim API (Comprehensive global coverage)
  /// 3. Native Device Geocoder (Fallback on Android/iOS)
  Future<GeocodingCoordinates?> resolveCoordinates({
    required String city,
    required String country,
    String? countryCode,
  }) async {
    final cleanCity = city.trim();
    final cleanCountry = country.trim();
    if (cleanCity.isEmpty) return null;

    // 1. Primary: Open-Meteo Geocoding API
    try {
      final openMeteoResult = await _resolveWithOpenMeteo(
        city: cleanCity,
        country: cleanCountry,
        countryCode: countryCode?.trim().toUpperCase(),
      );
      if (openMeteoResult != null) {
        debugPrint(
          '[Geocoding] ✓ Resolved via Open-Meteo: (${openMeteoResult.latitude}, ${openMeteoResult.longitude}, tz: ${openMeteoResult.timezone})',
        );
        return openMeteoResult;
      }
    } catch (e) {
      debugPrint('[Geocoding] Open-Meteo tier failed: $e');
    }

    // 2. Fallback 1: OpenStreetMap Nominatim API
    try {
      final nominatimResult = await _resolveWithNominatim(
        city: cleanCity,
        country: cleanCountry,
      );
      if (nominatimResult != null) {
        debugPrint(
          '[Geocoding] ✓ Resolved via Nominatim: (${nominatimResult.latitude}, ${nominatimResult.longitude})',
        );
        return nominatimResult;
      }
    } catch (e) {
      debugPrint('[Geocoding] Nominatim tier failed: $e');
    }

    // 3. Fallback 2: Native Device Geocoder
    try {
      final nativeResult = await _resolveWithNativeGeocoder(
        city: cleanCity,
        country: cleanCountry,
      );
      if (nativeResult != null) {
        debugPrint(
          '[Geocoding] ✓ Resolved via Native Geocoder: (${nativeResult.latitude}, ${nativeResult.longitude})',
        );
        return nativeResult;
      }
    } catch (e) {
      debugPrint('[Geocoding] Native Geocoder tier failed: $e');
    }

    debugPrint(
      '[Geocoding] ❌ All 3 geocoding tiers failed for "$cleanCity, $cleanCountry"',
    );
    return null;
  }

  Future<GeocodingCoordinates?> _resolveWithOpenMeteo({
    required String city,
    required String country,
    String? countryCode,
  }) async {
    final uri = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(city)}&count=10&language=en&format=json',
    );

    final response = await _client.get(
      uri,
      headers: const {HttpHeaders.acceptHeader: 'application/json'},
    ).timeout(const Duration(seconds: 6));

    if (response.statusCode != HttpStatus.ok) return null;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;

    // Find best match matching countryCode or country name
    Map<String, dynamic>? match;
    if (countryCode != null && countryCode.isNotEmpty) {
      for (final item in results) {
        final code = (item['country_code'] as String?)?.toUpperCase();
        if (code == countryCode) {
          match = item as Map<String, dynamic>;
          break;
        }
      }
    }

    if (match == null && country.isNotEmpty) {
      final lowerCountry = country.toLowerCase();
      for (final item in results) {
        final c = (item['country'] as String?)?.toLowerCase();
        if (c == lowerCountry) {
          match = item as Map<String, dynamic>;
          break;
        }
      }
    }

    // Fall back to first result if no exact country match
    match ??= results.first as Map<String, dynamic>;

    final lat = (match['latitude'] as num?)?.toDouble();
    final lng = (match['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    return GeocodingCoordinates(
      latitude: lat,
      longitude: lng,
      timezone: match['timezone'] as String?,
      displayName: match['name'] as String?,
      country: match['country'] as String?,
      countryCode: (match['country_code'] as String?)?.toUpperCase(),
    );
  }

  Future<GeocodingCoordinates?> _resolveWithNominatim({
    required String city,
    required String country,
  }) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search?city=${Uri.encodeComponent(city)}&country=${Uri.encodeComponent(country)}&format=json&limit=1',
    );

    final response = await _client.get(
      uri,
      headers: const {
        HttpHeaders.acceptHeader: 'application/json',
        HttpHeaders.userAgentHeader: 'MuslimPlanner/1.0 (support@muslimplanner.app)',
      },
    ).timeout(const Duration(seconds: 6));

    if (response.statusCode != HttpStatus.ok) return null;

    final list = jsonDecode(response.body) as List<dynamic>?;
    if (list == null || list.isEmpty) return null;

    final first = list.first as Map<String, dynamic>;
    final latStr = first['lat']?.toString();
    final lonStr = first['lon']?.toString();
    if (latStr == null || lonStr == null) return null;

    final lat = double.tryParse(latStr);
    final lng = double.tryParse(lonStr);
    if (lat == null || lng == null) return null;

    return GeocodingCoordinates(
      latitude: lat,
      longitude: lng,
      displayName: first['display_name'] as String?,
      country: country,
    );
  }

  Future<GeocodingCoordinates?> _resolveWithNativeGeocoder({
    required String city,
    required String country,
  }) async {
    final query = country.isNotEmpty ? '$city, $country' : city;
    final matches = await native_geo.locationFromAddress(query);
    if (matches.isEmpty) return null;

    final match = matches.first;
    return GeocodingCoordinates(
      latitude: match.latitude,
      longitude: match.longitude,
      displayName: '$city, $country',
      country: country,
    );
  }
}

