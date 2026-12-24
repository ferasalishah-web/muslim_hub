import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestUserLocationNotifier extends UserLocationNotifier {
  @override
  UserLocation? build() => const UserLocation(
        34.1688,
        73.2215,
        city: 'Abbottabad',
        country: 'Pakistan',
      );
}

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    await initializeDateFormatting('en', null);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget createWidget({
    required Prayer prayer,
    required DateTime date,
  }) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        userLocationNotifierProvider.overrideWith(
          _TestUserLocationNotifier.new,
        ),
      ],
      child: MaterialApp(
        home: PrayerSolaceScreen(
          args: PrayerSolaceArgs(prayer: prayer, date: date),
        ),
      ),
    );
  }

  group('PrayerSolaceScreen Widget Tests', () {
    testWidgets('renders Fajr prayer details, hero title, and Rakat breakdown', (
      tester,
    ) async {
      final date = DateTime(2026, 11, 10);
      await tester.pumpWidget(createWidget(prayer: Prayer.fajr, date: date));
      await tester.pumpAndSettle();

      // Arabic Calligraphy & English title
      expect(find.text('صَلَاةُ الفَجْرِ'), findsOneWidget);
      expect(find.text('Fajr (Dawn Prayer)'), findsOneWidget);

      // Rakat breakdown
      expect(find.text("Prescribed Rak'ahs"), findsOneWidget);
      expect(find.text("2 Sunnah Mu'akkadah"), findsOneWidget);
      expect(find.text('2 Fard'), findsOneWidget);

      // Daily wisdom
      final wisdom = PrayerDailyWisdomCatalog.getDailyWisdom(Prayer.fajr, date);
      expect(find.text(wisdom.titleEn), findsOneWidget);
    });

    testWidgets('renders Asr prayer and prophetic guidance card', (
      tester,
    ) async {
      final date = DateTime(2026, 11, 10);
      await tester.pumpWidget(createWidget(prayer: Prayer.asr, date: date));
      await tester.pumpAndSettle();

      expect(find.text('صَلَاةُ العَصْرِ'), findsOneWidget);
      expect(find.text('Asr (Afternoon Prayer)'), findsOneWidget);
      expect(find.text('Prophetic Sunnah & Guidance'), findsOneWidget);
    });

    testWidgets(
      'renders Celestial Solar Window and switches prayers via in-page switcher',
      (tester) async {
        final date = DateTime(2026, 11, 10);
        await tester.pumpWidget(createWidget(prayer: Prayer.fajr, date: date));
        await tester.pumpAndSettle();

        // Check Prayer Time Horizon HUD with Start & Exact Qada Time
        expect(find.text('Prayer Time Horizon'), findsOneWidget);
        expect(find.text('STARTS AT'), findsOneWidget);
        expect(find.text('DURATION'), findsOneWidget);
        expect(find.text('QADA AT'), findsOneWidget);

        // Tap Dhuhr in the in-page prayer switcher
        await tester.tap(find.text('Dhuhr'));
        await tester.pumpAndSettle();

        // Verify updated prayer title to Dhuhr
        expect(find.text('صَلَاةُ الظُّهْرِ'), findsOneWidget);
        expect(find.text('Dhuhr (Midday Prayer)'), findsOneWidget);
      },
    );

    testWidgets('Urdu mode renders pure Urdu switcher and Qada labels', (
      tester,
    ) async {
      await initializeDateFormatting('ur', null);
      final date = DateTime(2026, 11, 10);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            userLocationNotifierProvider.overrideWith(
              _TestUserLocationNotifier.new,
            ),
          ],
          child: MaterialApp(
            locale: const Locale('ur'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PrayerSolaceScreen(
              args: PrayerSolaceArgs(prayer: Prayer.dhuhr, date: date),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('وقتِ آغاز'), findsOneWidget);
      expect(find.text('قضا کا وقت'), findsOneWidget);
      expect(find.text('فجر'), findsOneWidget);
      expect(find.text('ظہر'), findsOneWidget);
      expect(find.text('Dhuhr'), findsNothing);
    });

    test('Pakistan auto-sync fixes stale 15-degree method to Google Karachi+Hanafi and offsets apply instantly', () async {
      SharedPreferences.setMockInitialValues({
        'prayer_times_settings': '{"prayerCalcMethod":"north_america","asrCalculationMethod":"others"}',
      });
      final mockPrefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(mockPrefs),
        ],
      );
      addTearDown(container.dispose);

      // Before sync: stale north_america
      expect(
        container.read(prayerTimesSettingsNotifierProvider).prayerCalcMethod,
        PrayerCalcMethod.north_america,
      );

      // Auto-sync for Peshawar, Pakistan -> instantly switches to Karachi + Hanafi
      container
          .read(prayerTimesSettingsNotifierProvider.notifier)
          .syncCountryDefaultsIfNeeded(country: 'Pakistan', countryCode: 'PK');
      final synced = container.read(prayerTimesSettingsNotifierProvider);
      expect(synced.prayerCalcMethod, PrayerCalcMethod.karachi);
      expect(synced.asrCalculationMethod, AsrCalculationMethod.hanafi);

      // Verify minute offset updates prayerTimesForDateProvider immediately
      const peshawar = UserLocation(
        34.0151,
        71.5249,
        city: 'Peshawar',
        country: 'Pakistan',
        countryCode: 'PK',
      );
      final dec19 = DateTime(2026, 12, 19);
      final baseFajr = container.read(prayerTimesForDateProvider((peshawar, dec19))).fajr;
      container
          .read(prayerTimesSettingsNotifierProvider.notifier)
          .setPrayerOffset(Prayer.fajr, -2);
      final adjustedFajr = container.read(prayerTimesForDateProvider((peshawar, dec19))).fajr;
      expect(baseFajr.difference(adjustedFajr).inMinutes, 2);
    });
  });
}
