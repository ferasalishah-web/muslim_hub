import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hifz_routine_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_index_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HifzRoutineNotifier Logic & Persistence', () {
    final quran = HafiziQuranData.instance;

    test('Classical 7 Manzil divisions cover pages 1..548 continuously', () {
      expect(ManzilSection.classicalSeven.length, 7);
      expect(ManzilSection.classicalSeven.first.startPage, 1);
      expect(ManzilSection.classicalSeven.last.endPage, 548);
      for (var i = 1; i < ManzilSection.classicalSeven.length; i++) {
        expect(
          ManzilSection.classicalSeven[i].startPage,
          ManzilSection.classicalSeven[i - 1].endPage + 1,
        );
      }
    });

    test('Sabaq completion advances page and auto-derives Sabqi Juz window', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(hifzRoutineProvider.notifier);

      // Juz 14 starts at page 236; setting Sabaq to 240 derives Sabqi 236..239
      await notifier.setSabaqPage(
        240,
        surahName: 'An-Nahl',
        juzNumber: 14,
      );
      await notifier.setDailyTargetPages(2);

      var state = container.read(hifzRoutineProvider);
      expect(state.sabaqPage, 240);
      var sabqi = state.sabqiRangeFor(quran);
      expect(sabqi, isNotNull);
      expect(sabqi!.juzNumber, 14);
      expect(sabqi.startPage, 236);
      expect(sabqi.endPage, 239);
      expect(sabqi.isAutoDerived, isTrue);

      // Completing Sabaq advances Sabaq to 242 and logs today's completion
      final today = DateTime(2026, 11, 27);
      await notifier.completeSabaqToday(
        surahNameForPage: (p) => 'Surah at $p',
        now: today,
      );
      state = container.read(hifzRoutineProvider);
      expect(state.sabaqPage, 242);
      expect(state.isSabaqDoneToday(today), isTrue);
      expect(state.totalSabaqPagesDone, 2);

      // Sabqi now covers 236..241 automatically
      sabqi = state.sabqiRangeFor(quran);
      expect(sabqi!.startPage, 236);
      expect(sabqi.endPage, 241);

      // Synced bookmark matches updated Sabaq page
      final sabaqBm = container
          .read(sixteenLineBookmarksProvider)
          .where((b) => b.type == HafizBookmarkType.sabaq)
          .single;
      expect(sabaqBm.page, 242);

      // On first page of Juz 14 (236), Sabqi falls back to previous Juz 13 (218..235)
      await notifier.setSabaqPage(236, surahName: 'Al-Hijr', juzNumber: 14);
      sabqi = container.read(hifzRoutineProvider).sabqiRangeFor(quran);
      expect(sabqi!.juzNumber, 13);
      expect(sabqi.startPage, 218);
      expect(sabqi.endPage, 235);
    });

    test('7-Day Manzil rotation logs completion and wraps cleanly 7 -> 1', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(hifzRoutineProvider.notifier);
      await notifier.setManzilDay(7, surahNameForPage: (p) => 'Surah $p');
      expect(container.read(hifzRoutineProvider).manzilTargetPage(quran), 466);

      final today = DateTime(2026, 11, 27);
      await notifier.completeManzilToday(
        surahNameForPage: (p) => 'Surah $p',
        now: today,
      );
      final state = container.read(hifzRoutineProvider);
      expect(state.isManzilDoneToday(today), isTrue);
      expect(state.manzilDay, 1);
      expect(state.manzilTargetPage(quran), 1);
    });
  });

  group('Hafizi Quran Unified Screen Hifz UI', () {
    for (final locale in [const Locale('en'), const Locale('ur')]) {
      testWidgets(
        'renders Sabaq · Sabqi · Manzil strip and sheet cleanly in ${locale.languageCode}',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                sixteenLineQuranProvider
                    .overrideWith((ref) => HafiziQuranData.instance),
              ],
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.getTheme(
                  0,
                  languageCode: locale.languageCode,
                  brightness: Brightness.dark,
                ),
                routes: {
                  AppRoutes.sixteenLineQuran: (_) => const Scaffold(),
                },
                home: const MediaQuery(
                  data: MediaQueryData(
                    size: Size(412, 915),
                    padding: EdgeInsets.only(top: 24, bottom: 48),
                  ),
                  child: HafiziQuranIndexScreen(
                    currentPage: 240,
                    standalone: true,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final isUrdu = locale.languageCode == 'ur';
          expect(find.text(isUrdu ? 'حفظی قرآن' : 'Hafizi Quran'), findsOneWidget);
          expect(find.byKey(const ValueKey('hifz-pillar-sabaq')), findsOneWidget);
          expect(find.byKey(const ValueKey('hifz-pillar-sabqi')), findsOneWidget);
          expect(find.byKey(const ValueKey('hifz-pillar-manzil')), findsOneWidget);

          // Tapping unconfigured Sabaq opens humanized setup sheet
          await tester.tap(find.byKey(const ValueKey('hifz-pillar-sabaq')));
          await tester.pumpAndSettle();
          expect(
            find.text(isUrdu ? 'حفظ کا روزانہ معمول' : 'Daily Hifz Routine'),
            findsOneWidget,
          );

          // Save Page 240 directly from sheet
          await tester.tap(find.text(isUrdu ? 'محفوظ' : 'Save Page'));
          await tester.pumpAndSettle();

          // Complete Sabaq -> advances to page 241 & Sabqi auto-computes pp. 236-240
          await tester.tap(find.text(isUrdu ? 'آج کا سبق مکمل' : 'Complete Today'));
          await tester.pumpAndSettle();
          // Advance past Toastification's 2s auto-dismiss timer cleanly.
          await tester.pump(const Duration(seconds: 3));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}

