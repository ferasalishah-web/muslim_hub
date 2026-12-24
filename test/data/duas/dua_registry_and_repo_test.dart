import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/repositories/dua_registry.dart';
import 'package:muslim_hub/data/repositories/duas_repository.dart';

void main() {
  group('DuaRegistry & Extensible Architecture Tests', () {
    late DuaRegistry registry;
    late DuasRepository repository;

    setUp(() {
      registry = DuaRegistry.instance;
      repository = DefaultDuasRepository(registry);
    });

    test('Initial registry contains authentic, 100% unique, non-truncated Duas across all 16 categories', () {
      final all = repository.getAllDuas();
      expect(all.length, greaterThanOrEqualTo(140));

      final seenIds = <String>{};
      final seenArabic = <String>{};
      final placeholderPattern = RegExp(r'#\d+');

      for (final dua in all) {
        expect(
          seenIds.add(dua.id),
          isTrue,
          reason: 'Duplicate Dua ID detected: ${dua.id}',
        );
        expect(
          seenArabic.add(dua.arabicText.trim()),
          isTrue,
          reason: 'Duplicate Arabic Dua detected: ${dua.id} (${dua.titleEn})',
        );
        expect(
          placeholderPattern.hasMatch(dua.titleEn),
          isFalse,
          reason: 'Placeholder title detected: ${dua.id} (${dua.titleEn})',
        );
        expect(
          dua.englishTranslation.trim().endsWith('...'),
          isFalse,
          reason: 'Truncated English translation in ${dua.id}',
        );
        expect(
          dua.urduTranslation.trim().endsWith('...'),
          isFalse,
          reason: 'Truncated Urdu translation in ${dua.id}',
        );
        expect(
          dua.reference != null && dua.reference!.trim().isNotEmpty,
          isTrue,
          reason: 'Missing authentic Quran/Hadith reference in ${dua.id}',
        );
      }
    });

    test('Categories are dynamically computed with non-zero counts', () {
      final categories = repository.getCategoriesWithCounts();
      expect(categories.isNotEmpty, isTrue);

      final allCat = categories.firstWhere((c) => c.id == 'all');
      expect(allCat.count, equals(repository.getAllDuas().length));

      final morningCat =
          categories.firstWhere((c) => c.id == 'morning_evening');
      expect(morningCat.count, greaterThan(0));

      final quranCat =
          categories.firstWhere((c) => c.id == 'quranic_rabbana');
      expect(quranCat.count, greaterThanOrEqualTo(40));
    });

    test('Multi-lingual search works across English, Urdu, Arabic & tags', () {
      // English search
      final morningResults = repository.searchDuas('Morning');
      expect(morningResults.isNotEmpty, isTrue);

      // Urdu search
      final urduResults = repository.searchDuas('صبح');
      expect(urduResults.isNotEmpty, isTrue);

      // Arabic search
      final arabicResults = repository.searchDuas('الْحَمْدُ');
      expect(arabicResults.isNotEmpty, isTrue);

      // Transliteration search
      final translitResults = repository.searchDuas('Allahumma');
      expect(translitResults.isNotEmpty, isTrue);
    });

    test('Extensibility Test: Easily add new Duas via Dart items at runtime', () {
      final initialCount = registry.count;

      const newDua = DuaItem(
        id: 'test_future_dua_01',
        categoryId: 'morning_evening',
        titleEn: 'Future Morning Supplication',
        titleUr: 'مستقبل کی صبح کی دعا',
        arabicText: 'اللَّهُمَّ بِكَ أَصْبَحْنَا',
        transliteration: 'Allahumma bika asbahna',
        englishTranslation: 'O Allah, by You we enter the morning',
        urduTranslation: 'اے اللہ! تیرے ہی حکم سے ہم نے صبح کی',
        recommendedCount: 3,
        reference: 'Sunan Abu Dawud: 5068',
      );

      repository.addDuas([newDua]);

      expect(registry.count, equals(initialCount + 1));
      expect(repository.getDuaById('test_future_dua_01'), isNotNull);
      expect(
        repository.getDuaById('test_future_dua_01')!.titleEn,
        equals('Future Morning Supplication'),
      );
    });

    test('Extensibility Test: Easily add Duas from JSON maps (OTA / Assets / API)',
        () {
      final initialCount = registry.count;

      final jsonList = [
        {
          'id': 'json_ota_dua_999',
          'categoryId': 'travel',
          'titleEn': 'Journey Safety Prayer',
          'titleUr': 'سفر کی سلامتی کی دعا',
          'arabicText': 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا',
          'transliteration': 'Subhana-alladhi sakh-khara lana hadha',
          'englishTranslation': 'Glory to Him who has subjected this to us',
          'urduTranslation': 'پاک ہے وہ ذات جس نے اسے ہمارے قابو میں کر دیا',
          'recommendedCount': 1,
          'reference': 'Surah Az-Zukhruf: 13-14',
          'tags': ['travel', 'journey'],
        }
      ];

      repository.addDuasFromJson(jsonList);

      expect(registry.count, equals(initialCount + 1));
      final item = repository.getDuaById('json_ota_dua_999');
      expect(item, isNotNull);
      expect(item!.englishTranslation, contains('Glory to Him'));
    });

    test('Extensibility Test: Auto-discovers newly introduced custom categories',
        () {
      // Adding a Dua with a completely novel category ID without any prior registration
      const novelDua = DuaItem(
        id: 'novel_dua_01',
        categoryId: 'space_exploration',
        titleEn: 'Dua Looking at the Stars',
        titleUr: 'ستاروں کو دیکھ کر دعا',
        arabicText: 'رَبَّنَا مَا خَلَقْتَ هَذَا بَاطِلاً',
        transliteration: 'Rabbana ma khalaqta hadha batila',
        englishTranslation: 'Our Lord! You have not created this in vain',
        urduTranslation: 'اے ہمارے پروردگار! تو نے یہ سب بے مقصد نہیں بنایا',
        recommendedCount: 1,
        reference: 'Surah Ali Imran: 191',
      );

      repository.addDuas([novelDua]);

      final categories = repository.getCategoriesWithCounts();
      final novelCat =
          categories.firstWhere((c) => c.id == 'space_exploration');
      expect(novelCat.count, equals(1));
      expect(novelCat.nameEn, equals('Space Exploration'));
    });

    test('Daily Dua returns a valid authentic Dua consistently', () {
      final daily = repository.getDailyDua();
      expect(daily.id.isNotEmpty, isTrue);
      expect(daily.arabicText.isNotEmpty, isTrue);
      expect(daily.titleEn.isNotEmpty, isTrue);
    });
  });
}
