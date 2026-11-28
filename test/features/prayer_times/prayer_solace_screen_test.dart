import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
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

        // Check Prayer Time Horizon HUD
        expect(find.text('Prayer Time Horizon'), findsOneWidget);
        expect(find.text('ADHAN'), findsOneWidget);
        expect(find.text('DURATION'), findsOneWidget);
        expect(find.text('ENDS AT'), findsOneWidget);

        // Tap Dhuhr in the in-page prayer switcher
        await tester.tap(find.text('Dhuhr'));
        await tester.pumpAndSettle();

        // Verify updated prayer title to Dhuhr
        expect(find.text('صَلَاةُ الظُّهْرِ'), findsOneWidget);
        expect(find.text('Dhuhr (Midday Prayer)'), findsOneWidget);
      },
    );
  });
}
