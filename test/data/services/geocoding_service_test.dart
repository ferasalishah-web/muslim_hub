import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muslim_hub/data/services/geocoding_service.dart';

void main() {
  group('GeocodingService', () {
    test('resolves coordinates via Open-Meteo successfully with timezone', () async {
      final mockClient = MockClient((request) async {
        if (request.url.host == 'geocoding-api.open-meteo.com') {
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'id': 1172451,
                  'name': 'Lahore',
                  'latitude': 31.558,
                  'longitude': 74.35071,
                  'country_code': 'PK',
                  'country': 'Pakistan',
                  'timezone': 'Asia/Karachi',
                }
              ]
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final service = GeocodingService(client: mockClient);
      final result = await service.resolveCoordinates(
        city: 'Lahore',
        country: 'Pakistan',
        countryCode: 'PK',
      );

      expect(result, isNotNull);
      expect(result!.latitude, 31.558);
      expect(result.longitude, 74.35071);
      expect(result.timezone, 'Asia/Karachi');
      expect(result.countryCode, 'PK');
    });

    test('falls back to Nominatim when Open-Meteo fails', () async {
      final mockClient = MockClient((request) async {
        if (request.url.host == 'geocoding-api.open-meteo.com') {
          return http.Response('Internal Server Error', 500);
        }
        if (request.url.host == 'nominatim.openstreetmap.org') {
          return http.Response(
            jsonEncode([
              {
                'lat': '34.0158',
                'lon': '71.9812',
                'display_name': 'Nowshera, Khyber Pakhtunkhwa, Pakistan',
              }
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final service = GeocodingService(client: mockClient);
      final result = await service.resolveCoordinates(
        city: 'Nowshera',
        country: 'Pakistan',
        countryCode: 'PK',
      );

      expect(result, isNotNull);
      expect(result!.latitude, 34.0158);
      expect(result.longitude, 71.9812);
    });

    test('returns null for empty city query', () async {
      final service = GeocodingService();
      final result = await service.resolveCoordinates(
        city: '',
        country: 'Pakistan',
      );

      expect(result, isNull);
    });
  });
}

