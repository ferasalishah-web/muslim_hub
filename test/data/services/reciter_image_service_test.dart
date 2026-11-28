import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muslim_hub/core/components/cards/reciter_avatar.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:path/path.dart' as p;

/// Minimal valid 1x1 PNG padded to >512 bytes so magic-byte + size checks pass.
Uint8List _validPngBytes() {
  const header = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ];
  return Uint8List.fromList([
    ...header,
    ...List<int>.filled(600, 0),
  ]);
}

void main() {
  group('ReciterImageService Permanent Storage & Auto-Load', () {
    late Directory tempRoot;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('reciter_avatar_test_');
    });

    tearDown(() async {
      if (tempRoot.existsSync()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('downloads valid avatar once, saves permanently + history, and never refetches', () async {
      var httpCallCount = 0;
      final pngBytes = _validPngBytes();
      final mockClient = MockClient((request) async {
        httpCallCount++;
        return http.Response.bytes(pngBytes, 200);
      });

      final service = ReciterImageService(
        client: mockClient,
        baseDirectoryProvider: () async => tempRoot,
      );

      final downloaded = await service.ensureReciterImage(
        Reciter.parhizgar.identifier,
        Reciter.parhizgar.imageUrl,
      );

      expect(downloaded, isNotNull);
      expect(downloaded!.existsSync(), isTrue);
      expect(httpCallCount, 1);
      expect(service.isSavedPermanently(Reciter.parhizgar.identifier), isTrue);

      // Re-request on same instance hits memory cache (0 network calls).
      final cachedSameInstance = await service.ensureReciterImage(
        Reciter.parhizgar.identifier,
        Reciter.parhizgar.imageUrl,
      );
      expect(p.normalize(cachedSameInstance!.path), p.normalize(downloaded.path));
      expect(httpCallCount, 1);

      // Simulate full app restart with a brand new service pointing at same docs dir.
      final restartedService = ReciterImageService(
        client: mockClient,
        baseDirectoryProvider: () async => tempRoot,
      );
      await restartedService.getPermanentDirectory();

      // Synchronous Frame-1 lookup succeeds immediately with 0 HTTP calls!
      final syncFile = restartedService.getPermanentFileSync(
        Reciter.parhizgar.identifier,
      );
      expect(syncFile, isNotNull);
      expect(p.normalize(syncFile!.path), p.normalize(downloaded.path));
      expect(
        restartedService.isSavedPermanently(Reciter.parhizgar.identifier),
        isTrue,
      );

      // Even ensureReciterImage after restart uses permanent disk copy (0 HTTP calls).
      final asyncAfterRestart = await restartedService.ensureReciterImage(
        Reciter.parhizgar.identifier,
        Reciter.parhizgar.imageUrl,
      );
      expect(p.normalize(asyncAfterRestart!.path), p.normalize(downloaded.path));
      expect(httpCallCount, 1);

      service.dispose();
      restartedService.dispose();
    });

    test('rejects HTML/invalid error responses instead of saving corrupt images', () async {
      final mockClient = MockClient((request) async {
        return http.Response('<html><body>Forbidden</body></html>' * 30, 200);
      });
      final service = ReciterImageService(
        client: mockClient,
        baseDirectoryProvider: () async => tempRoot,
      );

      final result = await service.ensureReciterImage(
        Reciter.alafasy.identifier,
        Reciter.alafasy.imageUrl,
      );
      expect(result, isNull);
      expect(service.getPermanentFileSync(Reciter.alafasy.identifier), isNull);

      service.dispose();
    });

    test('concurrent background sync saves all reciter portraits and emits revisions', () async {
      final requestedUrls = <String>[];
      final pngBytes = _validPngBytes();
      final mockClient = MockClient((request) async {
        requestedUrls.add(request.url.toString());
        return http.Response.bytes(pngBytes, 200);
      });

      final service = ReciterImageService(
        client: mockClient,
        baseDirectoryProvider: () async => tempRoot,
      );

      final revisions = <int>[];
      final sub = service.revisionStream.listen(revisions.add);

      await service.syncAllRecitersInBackground();
      await sub.cancel();

      expect(requestedUrls, isNotEmpty);
      expect(revisions, isNotEmpty);
      expect(service.getPermanentFileSync(Reciter.parhizgar.identifier), isNotNull);
      expect(service.getPermanentFileSync(Reciter.abdulsamad.identifier), isNotNull);

      // Calling syncAllRecitersInBackground again is an instant no-op.
      final countBefore = requestedUrls.length;
      await service.syncAllRecitersInBackground();
      expect(requestedUrls.length, countBefore);

      service.dispose();
    });

    testWidgets('ReciterAvatar renders permanently stored portrait on Frame 1 with zero initials', (tester) async {
      final pngBytes = _validPngBytes();
      final mockClient = MockClient((request) async {
        return http.Response.bytes(pngBytes, 200);
      });
      final service = ReciterImageService(
        client: mockClient,
        baseDirectoryProvider: () async => tempRoot,
      );

      await tester.runAsync(() async {
        await service.ensureReciterImage(
          Reciter.parhizgar.identifier,
          Reciter.parhizgar.imageUrl,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reciterImageServiceProvider.overrideWithValue(service),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ReciterAvatar(
                identifier: Reciter.parhizgar.identifier,
                imageUrl: Reciter.parhizgar.imageUrl,
                name: Reciter.parhizgar.englishName,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('PA'), findsNothing);

      service.dispose();
    });
  });
}
