import 'package:adhan/adhan.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/monthly_prayer_timetable_screen.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en', null);
  });

  const testLocation = UserLocation(
    34.1688,
    73.2215,
    city: 'Peshawar',
    country: 'Pakistan',
  );

  testWidgets('MonthlyPrayerTimetableScreen renders full sub-page bar and realistic solar drift', (
    tester,
  ) async {
    // Fixed clock: the TODAY badge only renders when the displayed month is
    // the real current month, so the assertion must not depend on wall time.
    await withClock(Clock.fixed(DateTime(2026, 11, 11, 9)), () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final testDate = DateTime(2026, 11, 11);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: MonthlyPrayerTimetableScreen(
              location: testLocation,
              initialDate: testDate,
              initialPrayer: Prayer.fajr,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify sub-page bar title (Two words: Prayer Schedule)
      expect(find.text('Prayer Schedule'), findsOneWidget);

      // Verify month and city navigator
      expect(find.text('November 2026 • Peshawar'), findsOneWidget);

      // Verify prayer filter tabs render cleanly without Arabic/Urdu badges
      expect(find.text('Fajr'), findsWidgets);
      expect(find.text('Sunrise'), findsWidgets);
      expect(find.text('Dhuhr'), findsWidgets);
      expect(find.text('الفجر'), findsNothing);
      expect(find.text('الشروق'), findsNothing);

      // Verify TODAY indicator is present
      expect(find.text('TODAY'), findsOneWidget);

      // Verify solar drift DOES NOT have the old bug (e.g. +14408 m)
      expect(find.textContaining('14408'), findsNothing);
      expect(find.textContaining('17289'), findsNothing);

      // Verify vs 1st metric label is present
      expect(find.text('vs 1st'), findsWidgets);

      // Verify duration and Hijri info does not clip
      expect(find.textContaining('Ends at Sunrise'), findsWidgets);
      expect(find.textContaining('duration'), findsWidgets);

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('MonthlyPrayerTimetableScreen switches prayers and supports All Prayers mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final testDate = DateTime(2026, 11, 11);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          home: MonthlyPrayerTimetableScreen(
            location: testLocation,
            initialDate: testDate,
            initialPrayer: Prayer.fajr,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Dhuhr filter pill (already visible on screen)
    await tester.tap(find.text('Dhuhr').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Ends at Asr'), findsWidgets);

    // Tap Sunrise filter pill (already visible on screen)
    await tester.tap(find.text('Sunrise').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Forbidden prayer time'), findsWidgets);

    // Now test directly opening in All Prayers mode
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          home: MonthlyPrayerTimetableScreen(
            location: testLocation,
            initialDate: testDate,
            initialPrayer: null, // All prayers
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // All prayers micro-tiles should be rendered without any overflow
    expect(find.text('Fajr'), findsWidgets);
    expect(find.text('Dhuhr'), findsWidgets);
    expect(find.text('Asr'), findsWidgets);
    expect(find.text('Maghrib'), findsWidgets);
    expect(find.text('Isha'), findsWidgets);

    expect(tester.takeException(), isNull);
  });

  testWidgets('MonthlyPrayerTimetableScreen tapping calendar icon opens date picker and banner jumps to today', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2026, 11, 11, 9)), () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final testDate = DateTime(2026, 11, 11);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: MonthlyPrayerTimetableScreen(
              location: testLocation,
              initialDate: testDate,
              initialPrayer: Prayer.dhuhr,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tapping month banner jumps to today
      await tester.tap(find.text('November 2026 • Peshawar'));
      await tester.pumpAndSettle();
      expect(find.text('TODAY'), findsOneWidget);

      // 2. Tapping top bar calendar icon opens date picker dialog
      final calendarIconFinder = find.byWidgetPredicate(
        (widget) =>
            widget is PhosphorIcon && widget.icon == PhosphorIcons.calendarDots,
      );
      expect(calendarIconFinder, findsOneWidget);
      await tester.tap(calendarIconFinder);
      await tester.pumpAndSettle();

      // Date picker dialog should be open
      expect(find.byType(DatePickerDialog), findsOneWidget);

      // Tap cancel to close dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
