import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/screens/home_screen.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_continue_strip.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_essentials_dock.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_sanctuary_header.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_forbidden_times_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_hero_prayer.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_prayer_timeline.dart';
import 'package:muslim_hub/features/home/presentation/widgets/prayer_horizon_painter.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    await initializeDateFormatting('en', null);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  PrayerTimes createFakePrayerTimes(DateTime date) {
    final params = CalculationMethod.karachi.getParameters();
    return PrayerTimes(
      Coordinates(33.6844, 73.0479),
      DateComponents(date.year, date.month, date.day),
      params,
    );
  }

  group('HomeHeroPrayer & HomePrayerTimeline Tests', () {
    testWidgets('HomeHeroPrayer displays Timetable label and Upcoming Prayer', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 11, 10, 0);
      final today = createFakePrayerTimes(now);
      final snapshot = PrayerSnapshot(
        previousPrayer: Prayer.fajr,
        previousPrayerTime: today.fajr,
        nextPrayer: Prayer.dhuhr,
        nextPrayerTime: today.dhuhr,
        progress: 0.5,
        tahajjudStart: now.subtract(const Duration(hours: 6)),
        today: today,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            homePrayerSnapshotProvider.overrideWithValue(snapshot),
            homeLiveTimeProvider.overrideWith((ref) => Stream.value(now)),
          ],
          child: const MaterialApp(home: Scaffold(body: HomeHeroPrayer())),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify original animated Muslim Hub Sanctuary card & prayer labels
      expect(find.textContaining('Fajr'), findsOneWidget);
      expect(find.textContaining('Dhuhr'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PrayerHorizonPainter,
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'HomeHeroPrayer card tap navigates directly to PrayerSolaceScreen',
      (tester) async {
        final now = DateTime(2026, 11, 11, 10, 0);
        final today = createFakePrayerTimes(now);
        final snapshot = PrayerSnapshot(
          previousPrayer: Prayer.fajr,
          previousPrayerTime: today.fajr,
          nextPrayer: Prayer.dhuhr,
          nextPrayerTime: today.dhuhr,
          progress: 0.5,
          tahajjudStart: now.subtract(const Duration(hours: 6)),
          today: today,
        );

        PrayerSolaceArgs? solaceArgs;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              homePrayerSnapshotProvider.overrideWithValue(snapshot),
              homeLiveTimeProvider.overrideWith((ref) => Stream.value(now)),
            ],
            child: MaterialApp(
              onGenerateRoute: (settings) {
                if (settings.name == AppRoutes.prayerSolace) {
                  solaceArgs = settings.arguments as PrayerSolaceArgs;
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Solace Screen')),
                  );
                }
                return null;
              },
              home: const Scaffold(body: HomeHeroPrayer()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Tap the card body
        await tester.tap(find.byType(HomeHeroPrayer));
        await tester.pumpAndSettle();

        expect(solaceArgs, isNotNull);
        expect(solaceArgs!.prayer, Prayer.dhuhr);
        expect(find.text('Solace Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'HomeHeroPrayer drops empty 00h under 1 hour, shows HR when >= 1h, and renders cleanly on narrow 320px Light/Dark',
      (tester) async {
        final baseToday = createFakePrayerTimes(DateTime(2026, 11, 11, 12, 0));

        // 1. Sub-hour window: 56m 44s before Asr -> hides empty HR, shows MIN & SEC
        final subHourNow = baseToday.asr.subtract(
          const Duration(minutes: 56, seconds: 44),
        );
        final subHourSnap = PrayerSnapshot(
          previousPrayer: Prayer.dhuhr,
          previousPrayerTime: baseToday.dhuhr,
          nextPrayer: Prayer.asr,
          nextPrayerTime: baseToday.asr,
          progress: 0.62,
          tahajjudStart: baseToday.isha.add(const Duration(hours: 4)),
          today: baseToday,
        );

        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final brightness in [Brightness.dark, Brightness.light]) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey('sub_${brightness.name}'),
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                homePrayerSnapshotProvider.overrideWithValue(subHourSnap),
                homeLiveTimeProvider.overrideWith(
                  (ref) => Stream.value(subHourNow),
                ),
              ],
              child: MaterialApp(
                theme: AppTheme.getTheme(
                  0,
                  languageCode: 'en',
                  brightness: brightness,
                ),
                home: const Scaffold(body: HomeHeroPrayer()),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));

          expect(find.text('Hr'), findsNothing);
          expect(find.text('Min'), findsOneWidget);
          expect(find.text('Sec'), findsOneWidget);
          expect(find.text('62%'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        // 2. Multi-hour window: 1h 12m 07s remaining -> displays HR, MIN, SEC
        final multiHourNow = baseToday.asr.subtract(
          const Duration(hours: 1, minutes: 12, seconds: 7),
        );
        final multiHourSnap = PrayerSnapshot(
          previousPrayer: Prayer.dhuhr,
          previousPrayerTime: baseToday.dhuhr,
          nextPrayer: Prayer.asr,
          nextPrayerTime: baseToday.asr,
          progress: 0.45,
          tahajjudStart: baseToday.isha.add(const Duration(hours: 4)),
          today: baseToday,
        );

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('multi_dark'),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              homePrayerSnapshotProvider.overrideWithValue(multiHourSnap),
              homeLiveTimeProvider.overrideWith(
                (ref) => Stream.value(multiHourNow),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.getTheme(
                0,
                languageCode: 'en',
                brightness: Brightness.dark,
              ),
              home: const Scaffold(body: HomeHeroPrayer()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('Hr'), findsOneWidget);
        expect(find.text('Min'), findsOneWidget);
        expect(find.text('Sec'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'HomePrayerTimeline renders full names including Maghrib and taps to PrayerSolace',
      (tester) async {
        final now = DateTime(2026, 11, 11, 10, 0);
        final today = createFakePrayerTimes(now);
        final snapshot = PrayerSnapshot(
          previousPrayer: Prayer.fajr,
          previousPrayerTime: today.fajr,
          nextPrayer: Prayer.dhuhr,
          nextPrayerTime: today.dhuhr,
          progress: 0.5,
          tahajjudStart: now.subtract(const Duration(hours: 6)),
          today: today,
        );

        PrayerSolaceArgs? capturedArgs;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              homePrayerSnapshotProvider.overrideWithValue(snapshot),
              homeLiveTimeProvider.overrideWith((ref) => Stream.value(now)),
            ],
            child: MaterialApp(
              onGenerateRoute: (settings) {
                if (settings.name == AppRoutes.prayerSolace) {
                  capturedArgs = settings.arguments as PrayerSolaceArgs;
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Solace Screen')),
                  );
                }
                return null;
              },
              home: const Scaffold(body: HomePrayerTimeline()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Check that Maghrib is rendered without truncation
        expect(find.text('Maghrib'), findsOneWidget);
        expect(find.text('Fajr'), findsOneWidget);
        expect(find.text('Dhuhr'), findsOneWidget);
        expect(find.text('Asr'), findsOneWidget);
        expect(find.text('Isha'), findsOneWidget);

        // Tap on Maghrib
        await tester.tap(find.text('Maghrib'));
        await tester.pumpAndSettle();

        // Verify navigation pushed AppRoutes.prayerSolace with Prayer.maghrib
        expect(capturedArgs, isNotNull);
        expect(capturedArgs!.prayer, Prayer.maghrib);
        expect(find.text('Solace Screen'), findsOneWidget);
      },
    );
  });

  group('HomeScreen Redesign UX & Sequence', () {
    for (final locale in const [Locale('en'), Locale('ur')]) {
      testWidgets(
        'renders HomeScreen in clean sequence without Share card (${locale.languageCode})',
        (tester) async {
          await initializeDateFormatting(locale.languageCode, null);
          tester.view.physicalSize = const Size(1080, 3600);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final isUrdu = locale.languageCode == 'ur';
          final now = DateTime(2026, 11, 11, 10, 0);
          final today = createFakePrayerTimes(now);
          final snapshot = PrayerSnapshot(
            previousPrayer: Prayer.fajr,
            previousPrayerTime: today.fajr,
            nextPrayer: Prayer.dhuhr,
            nextPrayerTime: today.dhuhr,
            progress: 0.5,
            tahajjudStart: now.subtract(const Duration(hours: 6)),
            today: today,
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                homePrayerSnapshotProvider.overrideWithValue(snapshot),
                homeLiveTimeProvider.overrideWith((ref) => Stream.value(now)),
              ],
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.getTheme(
                  0,
                  languageCode: locale.languageCode,
                  brightness: Brightness.light,
                ),
                home: const HomeScreen(),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 120));

          // Compact localized header
          expect(
            find.text(isUrdu ? 'السلام علیکم!' : 'Assalamu Alaikum!'),
            findsOneWidget,
          );

          // Share Muslim Hub must be completely absent from HomeScreen
          expect(find.text('Share Muslim Hub'), findsNothing);
          expect(find.text('مسلم ہب شیئر کریں'), findsNothing);

          // Logical order check: Sanctuary Header -> Floating Essentials Dock -> Continue Strip
          final headerY =
              tester.getTopLeft(find.byType(HomeSanctuaryHeader)).dy;
          final dockY =
              tester.getTopLeft(find.byType(HomeEssentialsDock)).dy;
          final continueY =
              tester.getTopLeft(find.byType(HomeContinueStrip)).dy;
          expect(headerY, lessThan(dockY));
          expect(dockY, lessThan(continueY));

          // Today's Amal card must be absent from HomeScreen (lives in its own Amal tab)
          expect(find.text("Today's Amal"), findsNothing);
          expect(find.text('آج کے اعمال'), findsNothing);

          final quranCard = find.byKey(const ValueKey('home-continue-quran'));
          expect(quranCard, findsOneWidget);
          expect(tester.getSize(quranCard).width, greaterThan(400));

          // Tapping Hafizi Quran Continue card navigates cleanly to 16-Line Mushaf
          String? pushedRoute;
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                homePrayerSnapshotProvider.overrideWithValue(snapshot),
                homeLiveTimeProvider.overrideWith((ref) => Stream.value(now)),
              ],
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                onGenerateRoute: (settings) {
                  pushedRoute = settings.name;
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Mushaf Reader')),
                  );
                },
                home: const HomeScreen(),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 120));

          await tester.tap(find.byKey(const ValueKey('home-continue-quran')));
          await tester.pumpAndSettle();

          expect(pushedRoute, AppRoutes.sixteenLineQuran);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'HomeForbiddenTimesCard renders all 3 prohibited windows always open and localized to Urdu',
      (tester) async {
        final now = DateTime(2026, 11, 11, 10, 0);
        final today = createFakePrayerTimes(now);
        final windows = HomeLogics.getForbiddenWindows(today);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              homeForbiddenWindowsProvider.overrideWithValue(windows),
              homeCurrentForbiddenWindowProvider.overrideWithValue(null),
            ],
            child: MaterialApp(
              locale: const Locale('ur'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.getTheme(
                0,
                languageCode: 'ur',
                brightness: Brightness.dark,
              ),
              home: const Scaffold(body: HomeForbiddenTimesCard()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('ممنوعہ اوقاتِ نماز'), findsOneWidget);
        expect(find.text('طلوعِ آفتاب'), findsOneWidget);
        expect(find.text('زوالِ آفتاب'), findsOneWidget);
        expect(find.text('غروبِ آفتاب'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'PrayerSnapshot.activeStripPrayer advances cleanly through Sunrise and all 5 prayers',
      () {
        final date = DateTime(2026, 12, 26);
        final yesterday = createFakePrayerTimes(date.subtract(const Duration(days: 1)));
        final today = createFakePrayerTimes(date);
        final tomorrow = createFakePrayerTimes(date.add(const Duration(days: 1)));

        PrayerSnapshot snapAt(DateTime t) => PrayerSnapshot.fromPrayerTimes(
          now: t,
          yesterday: yesterday,
          today: today,
          tomorrow: tomorrow,
        )!;

        // Before Fajr -> Isha strip active, next fard is Fajr
        final beforeFajr = snapAt(today.fajr.subtract(const Duration(minutes: 10)));
        expect(beforeFajr.activeStripPrayer, Prayer.isha);
        expect(beforeFajr.nextPrayer, Prayer.fajr);

        // Exact Fajr start -> Fajr active, next fard is Dhuhr
        final atFajr = snapAt(today.fajr);
        expect(atFajr.activeStripPrayer, Prayer.fajr);
        expect(atFajr.nextPrayer, Prayer.dhuhr);

        // After Sunrise -> Sunrise strip active, next fard stays Dhuhr
        final afterSunrise = snapAt(today.sunrise.add(const Duration(minutes: 30)));
        expect(afterSunrise.activeStripPrayer, Prayer.sunrise);
        expect(afterSunrise.previousPrayer, Prayer.fajr);
        expect(afterSunrise.nextPrayer, Prayer.dhuhr);

        // Dhuhr -> Dhuhr active, next fard is Asr
        final atDhuhr = snapAt(today.dhuhr);
        expect(atDhuhr.activeStripPrayer, Prayer.dhuhr);
        expect(atDhuhr.nextPrayer, Prayer.asr);

        // Asr -> Asr active, next fard is Maghrib
        final atAsr = snapAt(today.asr);
        expect(atAsr.activeStripPrayer, Prayer.asr);
        expect(atAsr.nextPrayer, Prayer.maghrib);

        // Maghrib -> Maghrib active, next fard is Isha
        final atMaghrib = snapAt(today.maghrib);
        expect(atMaghrib.activeStripPrayer, Prayer.maghrib);
        expect(atMaghrib.nextPrayer, Prayer.isha);

        // After Isha -> Isha active, next fard is tomorrow's Fajr
        final afterIsha = snapAt(today.isha.add(const Duration(minutes: 15)));
        expect(afterIsha.activeStripPrayer, Prayer.isha);
        expect(afterIsha.nextPrayer, Prayer.fajr);
        expect(afterIsha.nextPrayerTime, tomorrow.fajr);
      },
    );
  });
}
