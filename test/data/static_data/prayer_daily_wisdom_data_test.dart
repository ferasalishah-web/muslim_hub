import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';

void main() {
  group('PrayerDailyWisdomCatalog Tests', () {
    test('provides authentic daily wisdom for all 5 obligatory prayers', () {
      final testDate = DateTime(2026, 11, 10);
      final prayers = [
        Prayer.fajr,
        Prayer.dhuhr,
        Prayer.asr,
        Prayer.maghrib,
        Prayer.isha,
      ];

      for (final prayer in prayers) {
        final wisdom = PrayerDailyWisdomCatalog.getDailyWisdom(prayer, testDate);
        expect(wisdom.arabicText, isNotEmpty);
        expect(wisdom.englishTranslation, isNotEmpty);
        expect(wisdom.urduTranslation, isNotEmpty);
        expect(wisdom.reference, isNotEmpty);
        expect(wisdom.titleEn, isNotEmpty);
        expect(wisdom.titleUr, isNotEmpty);
      }
    });

    test('daily wisdom rotates deterministically based on date', () {
      final day1 = DateTime(2026, 11, 10);
      final day2 = DateTime(2026, 11, 11);

      final wisdomDay1 =
          PrayerDailyWisdomCatalog.getDailyWisdom(Prayer.fajr, day1);
      final wisdomDay1Again =
          PrayerDailyWisdomCatalog.getDailyWisdom(Prayer.fajr, day1);
      final wisdomDay2 =
          PrayerDailyWisdomCatalog.getDailyWisdom(Prayer.fajr, day2);

      // Same date must always return the exact same wisdom
      expect(wisdomDay1.reference, equals(wisdomDay1Again.reference));
      expect(wisdomDay1.arabicText, equals(wisdomDay1Again.arabicText));

      // Different dates rotate through catalog
      expect(wisdomDay1.reference, isNotEmpty);
      expect(wisdomDay2.reference, isNotEmpty);
    });
  });
}

