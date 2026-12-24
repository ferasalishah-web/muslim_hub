import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:path_provider/path_provider.dart';

/// Fetches the `Outfit` clock font online once, caches it permanently in
/// `ApplicationSupportDirectory/fonts/`, and registers it via [FontLoader].
///
/// - **0 KB APK overhead** (no bundled asset in `pubspec.yaml`).
/// - **Offline-forever** after the first successful fetch.
/// - Gracefully falls back to `Urbanist` until loaded or when offline.
abstract final class RuntimeClockFontLoader {
  static const String family = 'OutfitClock';
  static const String _fileName = 'Outfit-Variable.ttf';
  static final Uri _fontUri = Uri.parse(
    'https://raw.githubusercontent.com/google/fonts/main/ofl/outfit/Outfit%5Bwght%5D.ttf',
  );

  static final ValueNotifier<bool> isLoaded = ValueNotifier<bool>(false);
  static bool _started = false;

  static Future<void> ensureLoaded() async {
    if (_started || isLoaded.value || isTestBinding) return;
    _started = true;

    try {
      final supportDir = await getApplicationSupportDirectory();
      final fontsDir = Directory('${supportDir.path}${Platform.pathSeparator}fonts');
      if (!await fontsDir.exists()) {
        await fontsDir.create(recursive: true);
      }
      final file = File('${fontsDir.path}${Platform.pathSeparator}$_fileName');

      Uint8List? bytes;
      if (await file.exists() && await file.length() > 20000) {
        bytes = await file.readAsBytes();
      } else {
        bytes = await _downloadFont();
        if (bytes != null && bytes.length > 20000) {
          await file.writeAsBytes(bytes, flush: true);
        }
      }

      if (bytes != null && bytes.length > 20000) {
        final loader = FontLoader(family);
        loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
        await loader.load();
        isLoaded.value = true;
      } else {
        _started = false;
      }
    } catch (e) {
      debugPrint('[RuntimeClockFontLoader] Skipped/offline: $e');
      _started = false;
    }
  }

  static Future<Uint8List?> _downloadFont() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(_fontUri).timeout(const Duration(seconds: 8));
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final builder = BytesBuilder(copy: false);
      await for (final chunk in res) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
