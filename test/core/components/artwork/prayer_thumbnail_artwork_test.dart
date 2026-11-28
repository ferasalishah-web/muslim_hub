import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/components/artwork/prayer_thumbnail_artwork.dart';

void main() {
  group('PrayerThumbnailArtwork Tests', () {
    testWidgets('Renders all thumbnail types in Light Mode', (tester) async {
      for (final type in PrayerThumbnailType.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            home: Scaffold(
              body: Center(
                child: PrayerThumbnailArtwork(type: type),
              ),
            ),
          ),
        );
        expect(find.byType(PrayerThumbnailArtwork), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);
      }
    });

    testWidgets('Renders all thumbnail types in Dark Mode', (tester) async {
      for (final type in PrayerThumbnailType.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: Center(
                child: PrayerThumbnailArtwork(type: type),
              ),
            ),
          ),
        );
        expect(find.byType(PrayerThumbnailArtwork), findsOneWidget);
      }
    });

    test('PrayerThumbnailArtwork.fromPrayerName maps names correctly', () {
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Fajr').type,
        PrayerThumbnailType.fajr,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Sunrise').type,
        PrayerThumbnailType.sunrise,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Shuruq').type,
        PrayerThumbnailType.sunrise,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Dhuhr').type,
        PrayerThumbnailType.dhuhr,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Asr').type,
        PrayerThumbnailType.asr,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Maghrib').type,
        PrayerThumbnailType.maghrib,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('Isha').type,
        PrayerThumbnailType.isha,
      );
    });

    test('PrayerThumbnailArtwork.fromPrayerName maps Urdu names correctly', () {
      expect(
        PrayerThumbnailArtwork.fromPrayerName('نماز فجر').type,
        PrayerThumbnailType.fajr,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('طلوعِ آفتاب').type,
        PrayerThumbnailType.sunrise,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('نماز ظہر').type,
        PrayerThumbnailType.dhuhr,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('نماز عصر').type,
        PrayerThumbnailType.asr,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('نماز مغرب').type,
        PrayerThumbnailType.maghrib,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('نماز عشاء').type,
        PrayerThumbnailType.isha,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('تہجد').type,
        PrayerThumbnailType.tahajjud,
      );
      expect(
        PrayerThumbnailArtwork.fromPrayerName('زوال').type,
        PrayerThumbnailType.noon,
      );
    });
  });
}

