import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/calendar/presentation/screens/hijri_calendar_screen.dart';
import 'package:muslim_hub/features/calendar/presentation/screens/ramadan_calendar_screen.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_day_tile.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('uses the refreshed app bar and calendar palette', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(useMaterial3: true, fontFamily: 'GoogleSans'),
          home: const HijriCalendarScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(HubAppBar), findsOneWidget);
    expect(find.text('Hijri Calendar'), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, SettingsPalette.light.background);
    expect(tester.takeException(), isNull);
  });

  group('hijri_calendar_events math & catalog', () {
    test('round-trips corrected Hijri <-> Gregorian across all offsets', () {
      final baseDate = DateTime(2026, 11, 27); // Friday
      for (final correction in HijriCorrection.values) {
        final hijri = correctedHijriForGregorian(baseDate, correction);
        final roundTripped = gregorianForCorrectedHijri(
          hijri.hYear,
          hijri.hMonth,
          hijri.hDay,
          correction,
        );
        expect(roundTripped, baseDate, reason: 'Failed for $correction');
        expect(roundTripped.weekday, DateTime.friday);
      }
    });

    test('formats spanning Gregorian months accurately for 1448-06', () {
      final span = formatGregorianSpanForHijriMonth(
        hYear: 1448,
        hMonth: 6,
        correction: HijriCorrection.none,
        languageCode: 'en',
      );
      expect(span, contains('Nov'));
      expect(span, contains('Dec'));
      expect(span, contains('2026'));
    });

    test('clamps month stepping within supported Hijri year bounds', () {
      final minPrev = stepHijriMonth(kMinSupportedHijriYear, 1, -1);
      expect(minPrev.year, kMinSupportedHijriYear);
      expect(minPrev.month, 1);
      expect(canStepHijriMonth(kMinSupportedHijriYear, 1, -1), isFalse);

      final maxNext = stepHijriMonth(kMaxSupportedHijriYear, 12, 1);
      expect(maxNext.year, kMaxSupportedHijriYear);
      expect(maxNext.month, 12);
      expect(canStepHijriMonth(kMaxSupportedHijriYear, 12, 1), isFalse);
    });

    test('resolves major Islamic events, moon phases, and milestones', () {
      expect(majorEventForHijriDate(1, 10)?.titleEn, 'Day of Ashura');
      expect(majorEventForHijriDate(12, 9)?.titleEn, 'Day of Arafah');
      expect(lunarPhaseForHijriDay(14, 29).labelEn, 'Full Moon (Badr)');

      final milestones = upcomingMilestonesFrom(
        todayGregorian: DateTime(2026, 11, 27),
        correction: HijriCorrection.none,
      );
      expect(milestones, isNotEmpty);
      expect(
        milestones.every((m) => m.daysRemaining >= 0),
        isTrue,
      );
    });
  });

  group('HijriCalendarScreen redesigned UX', () {
    Future<void> pumpCalendar(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      Brightness brightness = Brightness.dark,
      DateTime? fixedNow,
    }) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        UserLocation.prefsKey: jsonEncode(
          const UserLocation(
            34.0151,
            71.5249,
            city: 'Peshawar',
            country: 'Pakistan',
          ).toMap(),
        ),
      });
      final preferences = await SharedPreferences.getInstance();

      await withClock(
        Clock.fixed(fixedNow ?? DateTime(2026, 11, 27, 16, 48)),
        () async {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(preferences),
              ],
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.getTheme(
                  0,
                  languageCode: locale.languageCode,
                  brightness: brightness,
                ),
                home: const HijriCalendarScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
        },
      );
    }

    testWidgets(
      'renders inspector, spanning header, prayer strip, and milestones cleanly in EN',
      (tester) async {
        await pumpCalendar(tester, fixedNow: DateTime(2026, 11, 27, 16, 48));

        expect(find.byKey(const ValueKey('hijri_calendar_grid')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('hijri_selected_day_inspector')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('hijri_upcoming_milestones')),
          findsOneWidget,
        );
        // Header shows Gregorian span (Nov – Dec 2026) and Auto correction pill.
        expect(find.textContaining('Nov – Dec 2026'), findsOneWidget);
        // Prayer times section renders for the selected date.
        expect(find.text('Prayer Times on Selected Date'), findsOneWidget);

        // Selecting the 13th (Ayyam al-Beed) updates inspector & shows Today action.
        await tester.tap(find.byKey(const ValueKey('hijri_day_6_13')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('hijri_jump_today_button')), findsOneWidget);
        expect(find.text('Ayyam al-Beed (White Days)'), findsOneWidget);

        // Tapping Today restores today and hides Today jump button.
        await tester.tap(find.byKey(const ValueKey('hijri_jump_today_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('hijri_jump_today_button')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders cleanly with zero overflow in Urdu locale & light theme', (
      tester,
    ) async {
      await pumpCalendar(
        tester,
        locale: const Locale('ur'),
        brightness: Brightness.light,
        fixedNow: DateTime(2026, 11, 27, 16, 48),
      );

      expect(find.text('ہجری کیلنڈر'), findsOneWidget);
      expect(find.text('منتخب دن کے اوقاتِ نماز'), findsOneWidget);
      expect(find.text('آنے والے مبارک ایام'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('RamadanCalendarScreen non-Ramadan & UI fixes', () {
    testWidgets(
      'shows upcoming Ramadan 1448 AH timetable instead of blank screen in Jumada Al-Thani',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({
          UserLocation.prefsKey: jsonEncode(
            const UserLocation(
              34.0151,
              71.5249,
              city: 'Peshawar',
              country: 'Pakistan',
            ).toMap(),
          ),
        });
        final preferences = await SharedPreferences.getInstance();

        await withClock(Clock.fixed(DateTime(2026, 11, 27, 17, 50)), () async {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(preferences),
              ],
              child: MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.getTheme(
                  0,
                  languageCode: 'en',
                  brightness: Brightness.light,
                ),
                home: const RamadanCalendarScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
        });

        expect(
          find.byKey(const ValueKey('ramadan_summary_banner')),
          findsOneWidget,
        );
        expect(find.text('Ramadan 1448 AH'), findsOneWidget);
        expect(find.byType(RamadanDayTile), findsWidgets);
        // Never duplicate weekday prefix (e.g. "Fri, Fri, Feb 19, 2027").
        expect(find.textContaining('Fri, Fri,'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
