import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/typography/protected_script_font_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('script_pack.bin is obfuscated on disk and decodes to valid OpenType OTF', () {
    final file = File(ProtectedScriptFontLoader.assetPath);
    expect(file.existsSync(), isTrue);

    final packed = file.readAsBytesSync();
    // Must not expose raw OpenType ("OTTO") or TrueType header at rest.
    expect(String.fromCharCodes(packed.sublist(0, 4)), 'MHSP');

    final decoded = ProtectedScriptFontLoader.decode(packed);
    expect(String.fromCharCodes(decoded.sublist(0, 4)), 'OTTO');
    expect(decoded.length, greaterThan(400000));

    // Round-trip encode -> decode is lossless.
    final sample = Uint8List.fromList(List<int>.generate(256, (i) => i));
    final roundTrip = ProtectedScriptFontLoader.decode(
      ProtectedScriptFontLoader.encode(sample),
    );
    expect(roundTrip, sample);
  });

  test('raw DigitalKhattIndoPak.otf is no longer present in assets/fonts', () {
    expect(File('assets/fonts/DigitalKhattIndoPak.otf').existsSync(), isFalse);
  });
}

