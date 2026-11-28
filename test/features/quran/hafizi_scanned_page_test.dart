import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_page_cache_manager.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';

Uint8List _fakeWebpBytes({int size = 2048}) {
  final bytes = Uint8List(size);
  // "RIFF"
  bytes[0] = 0x52;
  bytes[1] = 0x49;
  bytes[2] = 0x46;
  bytes[3] = 0x46;
  // "WEBP"
  bytes[8] = 0x57;
  bytes[9] = 0x45;
  bytes[10] = 0x42;
  bytes[11] = 0x50;
  return bytes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HafiziPageCacheManager & Scanned Mushaf Tests', () {
    late Directory tempRoot;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('mushaf_test_');
      HafiziPageCacheManager.resetTestState();
      HafiziPageCacheManager.storageDirectoryOverride = () async => tempRoot;
    });

    tearDown(() async {
      HafiziPageCacheManager.storageDirectoryOverride = null;
      HafiziPageCacheManager.resetTestState();
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('Resolves correct 5K WebP URL for page 2 (Al-Fatiha)', () {
      final url = HafiziPageCacheManager.getPageUrl(2);
      expect(
        url,
        'https://github.com/ferasalishah-web/mulsim_hub_16_lines_quran/releases/download/v1/002.webp',
      );
    });

    test('Resolves correct 5K WebP URL for page 33 (Al-Baqarah)', () {
      final url = HafiziPageCacheManager.getPageUrl(33);
      expect(
        url,
        'https://github.com/ferasalishah-web/mulsim_hub_16_lines_quran/releases/download/v1/033.webp',
      );
    });

    test('Resolves correct 5K WebP URL for page 399 (Surah Yaseen)', () {
      final url = HafiziPageCacheManager.getPageUrl(399);
      expect(
        url,
        'https://github.com/ferasalishah-web/mulsim_hub_16_lines_quran/releases/download/v1/399.webp',
      );
    });

    test('Resolves correct 5K WebP URL for page 549 (An-Nas)', () {
      final url = HafiziPageCacheManager.getPageUrl(549);
      expect(
        url,
        'https://github.com/ferasalishah-web/mulsim_hub_16_lines_quran/releases/download/v1/549.webp',
      );
    });

    test('Clamps out of bounds pages to 2..549 range', () {
      expect(HafiziPageCacheManager.getPageUrl(0), contains('002.webp'));
      expect(HafiziPageCacheManager.getPageUrl(999), contains('549.webp'));
    });

    test('Downloads once to permanent folder and reads offline with 0 network calls', () async {
      int networkCalls = 0;
      final client = MockClient((request) async {
        networkCalls++;
        return http.Response.bytes(_fakeWebpBytes(size: 4096), 200);
      });

      final file1 = await HafiziPageCacheManager.getOrDownloadPage(2, client: client);
      expect(await file1.exists(), isTrue);
      expect(file1.path, contains('quran_16_line'));
      expect(networkCalls, 1);

      // Second read must return cached file with zero additional network requests.
      final file2 = await HafiziPageCacheManager.getOrDownloadPage(2, client: client);
      expect(file2.path, file1.path);
      expect(networkCalls, 1);
      expect(HafiziPageCacheManager.getLocalPageFileSync(2), isNotNull);

      final status = await HafiziPageCacheManager.getOfflineStatus();
      expect(status.downloadedPages, 1);
      expect(status.totalBytes, 4096);
    });

    test('Falls back automatically from Primary CDN to Fallback URL on failure', () async {
      HafiziPageCacheManager.configureCdnUrls(
        primaryBaseUrl: 'https://primary.example.com/16line',
        fallbackBaseUrl: 'https://fallback.example.com/16line',
      );

      final visitedUrls = <String>[];
      final client = MockClient((request) async {
        visitedUrls.add(request.url.toString());
        if (request.url.host == 'primary.example.com') {
          return http.Response('Service Unavailable', 503);
        }
        return http.Response.bytes(_fakeWebpBytes(size: 2048), 200);
      });

      final file = await HafiziPageCacheManager.getOrDownloadPage(33, client: client);
      expect(await file.exists(), isTrue);
      // Primary 503 triggers 1 transient retry before failing over cleanly to Fallback.
      expect(visitedUrls, [
        'https://primary.example.com/16line/033.webp',
        'https://primary.example.com/16line/033.webp',
        'https://fallback.example.com/16line/033.webp',
      ]);
    });

    test('Concurrent getOrDownloadPage calls deduplicate without temp-file race', () async {
      int networkCalls = 0;
      final client = MockClient((request) async {
        networkCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return http.Response.bytes(_fakeWebpBytes(size: 3072), 200);
      });

      final files = await Future.wait(
        List.generate(
          6,
          (_) => HafiziPageCacheManager.getOrDownloadPage(4, client: client),
        ),
      );

      expect(networkCalls, 1);
      for (final f in files) {
        expect(await f.exists(), isTrue);
        expect(await f.length(), 3072);
      }
    });

    test('HafiziPageColors defines valid ColorFilter for Midnight and Emerald', () {
      expect(HafiziPageColors.midnight.colorFilter, isNotNull);
      expect(HafiziPageColors.emerald.colorFilter, isNotNull);
      expect(HafiziPageColors.sepia.colorFilter, isNotNull);
      expect(HafiziPageColors.classic.colorFilter, isNull);
    });
  });
}
