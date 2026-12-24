import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';

/// Runtime loader for Muslim Hub's protected Quranic script pack
/// (`assets/data/script_pack.bin`).
///
/// The raw `.otf` is never bundled in `pubspec.yaml` or shipped as a plaintext
/// OpenType file inside the APK/AAB. Instead, it is stored gzipped + rolling-XOR
/// obfuscated and decoded in memory into Flutter's [FontLoader] during startup.
abstract final class ProtectedScriptFontLoader {
  static const String assetPath = 'assets/data/script_pack.bin';

  /// 4-byte container signature (`MHSP` — Muslim Hub Script Pack).
  static const List<int> _magic = <int>[0x4D, 0x48, 0x53, 0x50];

  /// Rolling obfuscation key (combined with byte index).
  static const List<int> _key = <int>[
    0xA7,
    0x3C,
    0x91,
    0x5E,
    0xD4,
    0x2B,
    0x6F,
    0x88,
    0x19,
    0xE3,
    0x4A,
    0xC2,
    0x75,
    0x0D,
    0xB6,
    0x51,
  ];

  static Future<void>? _loadFuture;
  static bool _loaded = false;

  static bool get isLoaded => _loaded;

  /// Encodes raw font bytes into the protected container format (gzip + rolling XOR).
  static Uint8List encode(Uint8List rawFontBytes) {
    final compressed = Uint8List.fromList(gzip.encode(rawFontBytes));
    final out = Uint8List(_magic.length + compressed.length);
    for (var i = 0; i < _magic.length; i++) {
      out[i] = _magic[i];
    }
    for (var i = 0; i < compressed.length; i++) {
      final mask = (_key[i % _key.length] ^ ((i * 31) & 0xFF)) & 0xFF;
      out[_magic.length + i] = compressed[i] ^ mask;
    }
    return out;
  }

  /// Decodes the protected container bytes back into raw OpenType font bytes.
  static Uint8List decode(Uint8List packedBytes) {
    if (packedBytes.length <= _magic.length) {
      throw const FormatException('Invalid script pack payload.');
    }
    for (var i = 0; i < _magic.length; i++) {
      if (packedBytes[i] != _magic[i]) {
        throw const FormatException('Invalid script pack header.');
      }
    }
    final payloadLen = packedBytes.length - _magic.length;
    final compressed = Uint8List(payloadLen);
    for (var i = 0; i < payloadLen; i++) {
      final mask = (_key[i % _key.length] ^ ((i * 31) & 0xFF)) & 0xFF;
      compressed[i] = packedBytes[_magic.length + i] ^ mask;
    }
    return Uint8List.fromList(gzip.decode(compressed));
  }

  /// Loads and registers `DigitalKhattIndoPak` once in memory.
  /// Safe to call multiple times concurrently; no-ops gracefully on error.
  static Future<void> ensureLoaded() {
    if (_loaded) return Future<void>.value();
    return _loadFuture ??= _loadInternal();
  }

  static Future<void> _loadInternal() async {
    try {
      final byteData = await rootBundle.load(assetPath);
      final packed = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      final rawFontBytes = decode(packed);
      final loader = FontLoader(HubTypography.indopakFontFamily)
        ..addFont(Future<ByteData>.value(ByteData.sublistView(rawFontBytes)));
      await loader.load();
      _loaded = true;
    } catch (e) {
      debugPrint('[ProtectedScriptFontLoader] Load skipped: $e');
      _loadFuture = null;
    }
  }
}
