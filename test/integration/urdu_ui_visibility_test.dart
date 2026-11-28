import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/screens/amal_screen.dart';
import 'package:muslim_hub/features/app_shell/presentation/widgets/hub_bottom_nav_bar.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_hero_prayer.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_night_prayer_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_prayer_timeline.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_special_event_card.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_hub_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/language_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/settings_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestLocationNotifier extends UserLocationNotifier {
  @override
  UserLocation? build() => const UserLocation(
        34.0151,
        71.5249,
        country: 'Pakistan',
        city: 'Peshawar',
      );
}

Widget _wrapLocalizedApp({
  required SharedPreferences prefs,
  required Widget home,
  required Brightness brightness,
  required Locale locale,
  DateTime? fixedNow,
}) {
  final langCode = locale.languageCode;
  final effectiveNow = fixedNow ?? DateTime(2026, 11, 27, 18, 14, 0);
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      userLocationNotifierProvider.overrideWith(_TestLocationNotifier.new),
      homeLiveTimeProvider.overrideWith((ref) => Stream.value(effectiveNow)),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.getTheme(
        0,
        languageCode: langCode,
        brightness: Brightness.light,
      ),
      darkTheme: AppTheme.getTheme(
        0,
        languageCode: langCode,
        brightness: Brightness.dark,
      ),
      themeMode:
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(412, 915),
          padding: EdgeInsets.only(top: 24, bottom: 48),
        ),
        child: home,
      ),
    ),
  );
}

Widget _wrapUrduApp({
  required SharedPreferences prefs,
  required Widget home,
  required Brightness brightness,
  DateTime? fixedNow,
}) => _wrapLocalizedApp(
      prefs: prefs,
      home: home,
      brightness: brightness,
      locale: const Locale('ur'),
      fixedNow: fixedNow,
    );

void main() {
  testWidgets(
    'HubSegmentedTabBar aligns active indicator pill properly in RTL Urdu',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapUrduApp(
          prefs: prefs,
          brightness: Brightness.light,
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: HubSegmentedTabBar(
                  items: const ['آج', 'ہفتہ وار', 'ماہانہ', 'سالانہ'],
                  selectedIndex: 1,
                  onTabSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // AnimatedPositionedDirectional places `start` at index 1 * width, keeping
      // the active pill visually synced with the RTL `ہفتہ وار` label.
      final indicator = tester.widget<AnimatedPositionedDirectional>(
        find.byType(AnimatedPositionedDirectional),
      );
      expect(indicator.start, indicator.width! * 1);

      final selectedText = tester.widget<Text>(find.text('ہفتہ وار'));
      final unselectedText = tester.widget<Text>(find.text('ماہانہ'));
      expect(selectedText.style?.color, Colors.white);
      expect(unselectedText.style?.color, HubColors.textSecondary(false));
      expect(tester.takeException(), isNull);
    },
  );

  for (final brightness in [Brightness.light, Brightness.dark]) {
    final modeLabel = brightness == Brightness.dark ? 'Dark' : 'Light';

    testWidgets(
      'LanguageScreen & SettingsScreen render all Urdu text cleanly in $modeLabel mode',
      (tester) async {
        SharedPreferences.setMockInitialValues({'selected_language_v2': 'ur'});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          _wrapUrduApp(
            prefs: prefs,
            brightness: brightness,
            home: const LanguageScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('زبان'), findsOneWidget);
        expect(find.text('انگریزی'), findsOneWidget);
        expect(find.text('اردو'), findsOneWidget);
        final enTileText = tester.widget<Text>(find.text('انگریزی'));
        expect(enTileText.style?.fontSize, 15);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          _wrapUrduApp(
            prefs: prefs,
            brightness: brightness,
            home: const SettingsScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('ترتیبات'), findsOneWidget);
        expect(find.text('صدقہ جاریہ'), findsOneWidget);
        expect(find.text('مسلم ہب شیئر کریں'), findsOneWidget);
        expect(find.text('زبان'), findsOneWidget);
        expect(find.text('ایپ تھیم'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Home Urdu widgets localize prayer names, Friday card, and bottom nav contrast in $modeLabel mode',
      (tester) async {
        SharedPreferences.setMockInitialValues({'selected_language_v2': 'ur'});
        final prefs = await SharedPreferences.getInstance();
        // Friday 18:14 local time
        final fridayNow = DateTime(2026, 11, 27, 18, 14, 0);

        await tester.pumpWidget(
          _wrapUrduApp(
            prefs: prefs,
            brightness: brightness,
            fixedNow: fridayNow,
            home: Scaffold(
              bottomNavigationBar: HubBottomNavBar(
                currentIndex: 0,
                onDestinationSelected: (_) {},
              ),
              body: const SingleChildScrollView(
                child: Column(
                  children: [
                    HomeHeroPrayer(),
                    SizedBox(height: 12),
                    HomeSpecialEventCard(),
                    SizedBox(height: 12),
                    HomePrayerTimeline(),
                    SizedBox(height: 12),
                    HomeNightPrayerCard(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Localized prayer names (never English 'Isha' or 'Maghrib' mixed into Urdu)
        expect(find.textContaining('Isha'), findsNothing);
        expect(find.textContaining('Maghrib'), findsNothing);
        expect(find.textContaining("Jumu'ah Mubarak"), findsNothing);
        expect(find.text('جمعہ مبارک'), findsOneWidget);
        expect(find.text('سورۃ الکہف تلاوت کریں'), findsOneWidget);
        expect(find.text('آج کی نمازیں'), findsOneWidget);
        expect(find.text('مکمل اوقات'), findsOneWidget);
        expect(find.text('سحری'), findsOneWidget);
        expect(find.text('افطار'), findsOneWidget);
        expect(find.text('تہجد'), findsOneWidget);

        // Active bottom nav uses high-contrast adaptive accent color
        final activeNavText = tester.widget<Text>(find.text('ہوم'));
        expect(
          activeNavText.style?.color,
          HubColors.accentText(brightness == Brightness.dark),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'QuranHubScreen & AmalScreen render Urdu copy cleanly with zero overflow in $modeLabel mode',
      (tester) async {
        SharedPreferences.setMockInitialValues({'selected_language_v2': 'ur'});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          _wrapUrduApp(
            prefs: prefs,
            brightness: brightness,
            home: const QuranHubScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('القرآن الکریم'), findsOneWidget);
        expect(find.text('تلاوت جاری رکھیں'), findsOneWidget);
        expect(find.text('حفظی قرآن'), findsWidgets);
        expect(find.textContaining('آف لائن مطالعہ'), findsOneWidget);
        expect(find.textContaining('معروف قراء کی تلاوت'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          _wrapUrduApp(
            prefs: prefs,
            brightness: brightness,
            home: const AmalScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('عمل ٹریکر'), findsOneWidget);

        await tester.tap(find.text('ہفتہ وار'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('نمازوں کی تقسیم'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('نمازوں کی تقسیم'), findsOneWidget);
        expect(find.textContaining('رکعات'), findsOneWidget);
        expect(find.textContaining('صفحات'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'English UI renders with equalized minimalist sizes, Arabic minimalism, and zero overflow in $modeLabel mode',
      (tester) async {
        SharedPreferences.setMockInitialValues({'selected_language_v2': 'en'});
        final prefs = await SharedPreferences.getInstance();
        final fridayNow = DateTime(2026, 11, 27, 18, 14, 0);

        await tester.pumpWidget(
          _wrapLocalizedApp(
            prefs: prefs,
            locale: const Locale('en'),
            brightness: brightness,
            fixedNow: fridayNow,
            home: Scaffold(
              bottomNavigationBar: HubBottomNavBar(
                currentIndex: 0,
                onDestinationSelected: (_) {},
              ),
              body: const SingleChildScrollView(
                child: Column(
                  children: [
                    HomeHeroPrayer(),
                    SizedBox(height: 12),
                    HomeSpecialEventCard(),
                    SizedBox(height: 12),
                    HomePrayerTimeline(),
                    SizedBox(height: 12),
                    HomeNightPrayerCard(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("Jumu'ah Mubarak"), findsOneWidget);
        expect(find.text('Today Prayers'), findsOneWidget);
        expect(find.text('Full Times'), findsOneWidget);

        // Arabic hadith text stays refined & minimalist (<= 21px)
        final hadithArabic = tester.widget<Text>(
          find.textContaining('مَنْ قَرَأَ سُورَةَ الْكَهْفِ'),
        );
        expect(hadithArabic.style?.fontSize, lessThanOrEqualTo(20.0));

        final activeNavText = tester.widget<Text>(find.text('Home'));
        expect(
          activeNavText.style?.color,
          HubColors.accentText(brightness == Brightness.dark),
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          _wrapLocalizedApp(
            prefs: prefs,
            locale: const Locale('en'),
            brightness: brightness,
            home: const SettingsScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Share Muslim Hub'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

