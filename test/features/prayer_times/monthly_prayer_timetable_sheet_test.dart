import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/monthly_prayer_timetable_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en', null);
  });

  const testLocation = UserLocation(
    34.1688,
    73.2215,
    city: 'Abbottabad',
    country: 'Pakistan',
  );

  testWidgets('MonthlyPrayerTimetableSheet renders single-prayer mode and filter pills', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final testDate = DateTime(2026, 11, 10);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MonthlyPrayerTimetableSheet(
              location: testLocation,
              initialDate: testDate,
              initialPrayer: Prayer.asr,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prayer Schedule'), findsOneWidget);
    expect(find.text('November 2026 • Abbottabad'), findsOneWidget);
    expect(find.text('Fajr'), findsWidgets);
    expect(find.text('Sunrise'), findsWidgets);
    expect(find.text('Dhuhr'), findsWidgets);
    expect(find.text('Asr'), findsWidgets);
    expect(find.text('Maghrib'), findsWidgets);
  });

  testWidgets('MonthlyPrayerTimetableSheet switches to All Prayers without overflow', (
    tester,
  ) async {
    // Test on narrow phone screen (360x640)
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final testDate = DateTime(2026, 11, 10);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MonthlyPrayerTimetableSheet(
              location: testLocation,
              initialDate: testDate,
              initialPrayer: null, // Open directly in All Prayers mode
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify day cards rendered in all-prayers mode
    expect(find.text('Fajr'), findsWidgets);
    expect(find.text('Dhuhr'), findsWidgets);
    expect(find.text('Asr'), findsWidgets);
    expect(find.text('Maghrib'), findsWidgets);
    expect(find.text('Isha'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
