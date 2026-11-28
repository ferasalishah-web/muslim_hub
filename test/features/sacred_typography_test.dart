import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/raw/duas_data_part1.dart';
import 'package:muslim_hub/data/raw/duas_data_part2.dart';
import 'package:muslim_hub/data/raw/duas_data_part3.dart';

void main() {
  group('Sacred Islamic Typography & Glyph Integrity Tests', () {
    test('Dua datasets have zero broken U+06DD (۝) characters', () {
      final allDuas = [...kDuasPart1, ...kDuasPart2, ...kDuasPart3];

      for (final dua in allDuas) {
        expect(
          dua.arabicText.contains('\u06DD'),
          isFalse,
          reason: 'Dua ${dua.id} contains unhandled U+06DD: ${dua.arabicText}',
        );
        expect(
          dua.cleanArabicText.contains('\u06DD'),
          isFalse,
          reason: 'Dua ${dua.id} cleanArabicText contains unhandled U+06DD',
        );
        expect(
          dua.cleanArabicText.contains('۝'),
          isFalse,
          reason: 'Dua ${dua.id} contains literal ۝ glyph',
        );
      }
    });

    test('Nature & Weather Supplication #8 has clean bullet separator', () {
      final dua8 = kDuasPart3.firstWhere((d) => d.id == 'nw_08');
      expect(dua8.arabicText, contains(' • '));
      expect(dua8.arabicText, isNot(contains('۝')));
      expect(dua8.arabicText, isNot(contains('\u06DD')));
    });

    test('DuaItem.fromJson cleans any stray U+06DD and ۝ characters', () {
      final testJson = {
        'id': 'test_dua',
        'categoryId': 'general',
        'titleEn': 'Test Dua',
        'titleUr': 'ٹیسٹ دعا',
        'arabicText': 'سُبْحَانَ اللَّهِ ۝ الْحَمْدُ لِلَّهِ \u06DD',
        'transliteration': '',
        'englishTranslation': '',
        'urduTranslation': '',
      };

      final parsedDua = DuaItem.fromJson(testJson);
      expect(parsedDua.arabicText, equals('سُبْحَانَ اللَّهِ  •  الْحَمْدُ لِلَّهِ  • '));
      expect(parsedDua.cleanArabicText, equals('سُبْحَانَ اللَّهِ  •  الْحَمْدُ لِلَّهِ  • '));
      expect(parsedDua.arabicText.contains('۝'), isFalse);
      expect(parsedDua.arabicText.contains('\u06DD'), isFalse);
    });
  });
}
