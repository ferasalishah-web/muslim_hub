import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_index_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockBuildContext extends Fake implements BuildContext {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HafiziQuranData Metadata & Indexing', () {
    test(
      'Verifies HafiziQuranData.instance structure and lookup functions',
      () {
        final quran = HafiziQuranData.instance;

        expect(quran.pageCount, 548);
        expect(quran.surahStartPages.length, 114);
        expect(quran.juzStartPages.length, 30);
        expect(quran.juzQuarters.length, 120);

        // Surah 1 (Al-Fatihah) starts on page 1
        expect(quran.surahStart(1).page, 1);
        // Surah 2 (Al-Baqarah) starts on page 2
        expect(quran.surahStart(2).page, 2);
        // Surah 114 (An-Nas) starts on page 548
        expect(quran.surahStart(114).page, 548);

        // Juz 1 starts on page 1
        expect(quran.juzForPage(1), 1);
        // Juz 2 starts on page 22
        expect(quran.juzForPage(22), 2);
        // Juz 30 includes page 548
        expect(quran.juzForPage(548), 30);

        expect(quran.surahForPage(1), 1);
        expect(quran.surahForPage(2), 2);

        final q1 = quran.juzQuarter(1, JuzQuarter.start);
        expect(q1.page, 1);
      },
    );

    test('HafiziPagePosition equality and hash code', () {
      const pos1 = HafiziPagePosition(15, 3);
      const pos2 = HafiziPagePosition(15, 3);
      const pos3 = HafiziPagePosition(15, 4);

      expect(pos1, equals(pos2));
      expect(pos1.hashCode, equals(pos2.hashCode));
      expect(pos1, isNot(equals(pos3)));
      expect(pos1.toString(), 'HafiziPagePosition(15, 3)');
    });
  });

  group('HafiziPageColors Themes', () {
    test('All 3 themes have distinct, valid high-contrast colors', () {
      final classic = HafiziPageColors.classic;
      final sepia = HafiziPageColors.sepia;
      final midnight = HafiziPageColors.midnight;

      expect(classic.background, const Color(0xFFFAF7F2));
      expect(classic.text, const Color(0xFF1C1A17));

      expect(sepia.background, const Color(0xFFF6EEDB));
      expect(sepia.text, const Color(0xFF281F17));

      expect(midnight.background, const Color(0xFF11100E));
      expect(midnight.text, const Color(0xFFF3EFE6));
    });
  });

  group('HafizBookmarkType & Bookmarks Persistence', () {
    test(
      'HafizBookmarkType provides localized titles and distinctive theme colors',
      () {
        for (final type in HafizBookmarkType.values) {
          expect(type.getUrduTitle().isNotEmpty, isTrue);
          expect(type.getEnglishTitle().isNotEmpty, isTrue);
          expect(type.color, isNotNull);
        }
        expect(HafizBookmarkType.sabaq.getUrduTitle(), 'سبق');
        expect(HafizBookmarkType.sabqi.getUrduTitle(), 'سبقی');
        expect(HafizBookmarkType.manzil.getUrduTitle(), 'منزل');
      },
    );

    test(
      'HafiziBookmarksNotifier handles add, remove, and category overwrite',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );

        final notifier = container.read(sixteenLineBookmarksProvider.notifier);

        expect(container.read(sixteenLineBookmarksProvider), isEmpty);

        // Add Sabaq on Page 15
        await notifier.saveBookmark(
          page: 15,
          surahName: 'Al-Baqarah',
          juzNumber: 1,
          type: HafizBookmarkType.sabaq,
        );

        var bookmarks = container.read(sixteenLineBookmarksProvider);
        expect(bookmarks.length, 1);
        expect(bookmarks.first.page, 15);
        expect(bookmarks.first.type, HafizBookmarkType.sabaq);
        expect(notifier.isPageBookmarked(15), isTrue);

        // Update Sabaq to Page 20 (Sabaq moves forward in Hifz practice)
        await notifier.saveBookmark(
          page: 20,
          surahName: 'Al-Baqarah',
          juzNumber: 2,
          type: HafizBookmarkType.sabaq,
        );

        bookmarks = container.read(sixteenLineBookmarksProvider);
        expect(bookmarks.length, 1);
        expect(bookmarks.first.page, 20);

        // Add Sabqi on Page 10
        await notifier.saveBookmark(
          page: 10,
          surahName: 'Al-Baqarah',
          juzNumber: 1,
          type: HafizBookmarkType.sabqi,
        );

        bookmarks = container.read(sixteenLineBookmarksProvider);
        expect(bookmarks.length, 2);

        // Remove bookmark on page 20
        await notifier.removeBookmark(20);

        bookmarks = container.read(sixteenLineBookmarksProvider);
        expect(bookmarks.length, 1);
        expect(bookmarks.first.type, HafizBookmarkType.sabqi);
      },
    );

    test(
      'HafiziLastPageNotifier persists and updates last read page',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );

        expect(container.read(sixteenLineLastPageProvider), 1);

        container.read(sixteenLineLastPageProvider.notifier).save(42);
        expect(container.read(sixteenLineLastPageProvider), 42);
      },
    );
  });

  group('AppRoutes Navigation Resolution for 16-Line Hafizi Quran', () {
    test('Resolves sixteenLineQuran route to HafiziQuranScreen', () {
      final route =
          AppRoutes.onGenerateRoute(
                const RouteSettings(
                  name: AppRoutes.sixteenLineQuran,
                  arguments: 25,
                ),
              )
              as MaterialPageRoute;

      final widget = route.builder(_MockBuildContext());
      expect(widget, isA<HafiziQuranScreen>());
    });

    test('Resolves sixteenLineQuranIndex route to HafiziQuranIndexScreen', () {
      final route =
          AppRoutes.onGenerateRoute(
                const RouteSettings(
                  name: AppRoutes.sixteenLineQuranIndex,
                  arguments: 10,
                ),
              )
              as MaterialPageRoute;

      final widget = route.builder(_MockBuildContext());
      expect(widget, isA<HafiziQuranIndexScreen>());
    });
  });
}
