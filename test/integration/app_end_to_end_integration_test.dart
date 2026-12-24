import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/navigation/app_router.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/core_providers.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/screens/amal_screen.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/amal_day_selector.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_insights_view.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/app_shell/presentation/widgets/hub_bottom_nav_bar.dart';
import 'package:muslim_hub/features/dhikr/presentation/screens/dhikr_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/duas_hub_screen.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/screens/home_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_adhan_reminders_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_arrival_language_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_focus_goals_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_horizon_location_step.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_notification_settings_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_hub_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_index_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/language_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/settings_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/theme_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<bool?> requestPermissions() async => true;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> hasExactAlarmPermission() async => true;

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    String? soundAsset,
    String? volumeType,
    int? timeoutAfter,
  }) async {}

  @override
  Future<void> cancelStalePrayerNotifications(List<int> ids) async {}
}

class _StaticLocationNotifier extends UserLocationNotifier {
  @override
  UserLocation? build() => const UserLocation(
        34.0151,
        71.5249,
        country: 'Pakistan',
        countryCode: 'PK',
        city: 'Peshawar',
        source: UserLocationSource.automatic,
      );

  @override
  Future<bool> updateUserLocation() async => true;

  @override
  Future<void> autoRequestLocationIfNeeded() async {}
}

QuranData _fakeQuranData() => QuranData(
      surah: [
        Surah(
          surahNumber: 1,
          name: 'الفاتحة',
          englishName: 'Al-Faatiha',
          englishNameTranslation: 'The Opening',
          revelationType: 'Meccan',
          ayahs: const [
            Ayah(
              number: 1,
              surahNumber: 1,
              numberInSurah: 1,
              text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
              juz: 1,
            ),
          ],
        ),
        Surah(
          surahNumber: 2,
          name: 'البقرة',
          englishName: 'Al-Baqara',
          englishNameTranslation: 'The Cow',
          revelationType: 'Medinan',
          ayahs: const [
            Ayah(
              number: 8,
              surahNumber: 2,
              numberInSurah: 1,
              text: 'الم',
              juz: 1,
            ),
          ],
        ),
      ],
    );

Future<void> _pumpMuslimHubApp(
  WidgetTester tester, {
  Map<String, Object> extraPrefs = const {},
  Widget home = const AppShellScreen(),
  DateTime? fixedNow,
}) async {
  await tester.binding.setSurfaceSize(const Size(412, 915));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final now = fixedNow ?? DateTime(2026, 11, 10, 10, 0); // Tuesday
  final seenEvents = {
    for (final occ in homeEventsOn(now, HijriCalendar.fromDate(now), const {}))
      'home_event_dialog_seen_${occ.event.name}': occ.id,
  };

  SharedPreferences.setMockInitialValues({
    'app_settings': jsonEncode({
      'language': 'en',
      'hijriCorrection': 'none',
      'themeMode': 'light',
      'themeIndex': 0,
      'ramadanViewMode': 0,
    }),
    'onboarding_completed_v2': true,
    ...seenEvents,
    ...extraPrefs,
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        packageInfoProvider.overrideWithValue(
          PackageInfo(
            appName: 'Muslim Hub',
            packageName: 'com.smartailabs.muslim.hub',
            version: '1.0.0',
            buildNumber: '1',
          ),
        ),
        notificationServiceProvider.overrideWithValue(_FakeNotificationService()),
        userLocationNotifierProvider.overrideWith(_StaticLocationNotifier.new),
        homeLiveTimeProvider.overrideWith((ref) => Stream.value(now)),
        quranDataProvider.overrideWith((ref) async => _fakeQuranData()),
        sixteenLineQuranProvider.overrideWith((ref) => HafiziQuranData.instance),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(appSettingsNotifierProvider);
          return MaterialApp(
            navigatorKey: navigatorKey,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(settings.language.languageCode, ''),
            theme: AppTheme.getTheme(
              settings.themeIndex,
              languageCode: settings.language.languageCode,
              brightness: Brightness.light,
            ),
            darkTheme: AppTheme.getTheme(
              settings.themeIndex,
              languageCode: settings.language.languageCode,
              brightness: Brightness.dark,
            ),
            themeMode: settings.themeMode,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: home,
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder target, {
  Finder? scrollable,
}) async {
  await tester.scrollUntilVisible(
    target,
    240,
    scrollable: scrollable ?? find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Muslim Hub End-to-End Integration Tests', () {
    testWidgets('1. Onboarding completes Welcome -> Location -> Notifications -> Home', (
      tester,
    ) async {
      await _pumpMuslimHubApp(
        tester,
        extraPrefs: {'onboarding_completed_v2': false},
        home: const OnboardingScreen(),
      );

      // Welcome step -> Continue
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(OnboardingWelcomeStep), findsOneWidget);
      await tester.tap(find.text('Continue').last);
      await tester.pumpAndSettle();

      // Focus goals step -> Continue
      expect(find.byType(OnboardingFocusGoalsStep), findsOneWidget);
      await tester.tap(find.text('Continue').last);
      await tester.pumpAndSettle();

      // Location step -> Continue (a location is already stored)
      expect(find.byType(OnboardingLocationStep), findsOneWidget);
      await tester.tap(find.text('Continue').last);
      await tester.pumpAndSettle();

      // Notifications step is last -> Skip for now -> AppShellScreen
      expect(find.byType(OnboardingNotificationStep), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();

      expect(find.byType(AppShellScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_completed_v2'), isTrue);
    });

    testWidgets('2. AppShell BottomNav switches all tabs and pops step-by-step history', (
      tester,
    ) async {
      await _pumpMuslimHubApp(tester);

      // Start on Home (index 0)
      expect(find.byType(HomeScreen), findsOneWidget);

      // Navigate Home -> Quran -> Amal -> Settings
      await tester.tap(find.text('Quran'));
      await tester.pumpAndSettle();
      expect(find.byType(QuranHubScreen), findsOneWidget);

      await tester.tap(find.text('Amal'));
      await tester.pumpAndSettle();
      expect(find.byType(AmalScreen), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // System back must walk step-by-step: Settings -> Amal -> Quran -> Home
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AmalScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(QuranHubScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('3. Quran Hub suppresses download banner when completed & Mushaf Index searches/tabs/pops step-by-step', (
      tester,
    ) async {
      await _pumpMuslimHubApp(
        tester,
        extraPrefs: {'mushaf_offline_complete_v1': true},
      );

      // Open Quran tab
      await tester.tap(find.text('Quran'));
      await tester.pump();

      // Completed download card must NOT flash on frame 1 or after settle
      expect(
        find.byKey(const ValueKey('mushaf-offline-download-card')),
        findsNothing,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('mushaf-offline-download-card')),
        findsNothing,
      );

      // Open Hafizi Quran index screen
      await tester.tap(find.text('Hafizi Quran').last);
      await tester.pumpAndSettle();
      expect(find.byType(HafiziQuranIndexScreen), findsOneWidget);

      // Search Surah Baqara
      await tester.enterText(find.byType(TextField), 'Baqara');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sixteen-line-surah-2')), findsOneWidget);

      // First back clears search rather than closing screen
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HafiziQuranIndexScreen), findsOneWidget);

      // Switch to Juz tab, verify back returns to Surah tab first
      await tester.tap(find.text('Juz'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sixteen-line-juz-1')), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HafiziQuranIndexScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('sixteen-line-surah-1')), findsOneWidget);

      // Final back pops back to QuranHubScreen
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(QuranHubScreen), findsOneWidget);
    });

    testWidgets('4. Settings -> Theme Changer & Language Changer persist & update app live', (
      tester,
    ) async {
      await _pumpMuslimHubApp(tester);

      // Open Settings tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Open ThemeScreen
      final settingsScroll = find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await _scrollAndTap(
        tester,
        find.text('App Theme'),
        scrollable: settingsScroll,
      );
      expect(find.byType(ThemeScreen), findsOneWidget);

      // Switch to Dark mode
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ThemeScreen)),
      );
      expect(
        container.read(appSettingsNotifierProvider).themeMode,
        ThemeMode.dark,
      );

      // Pop back to Settings
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // Open LanguageScreen -> switch to Urdu -> verify Urdu nav labels appear
      await _scrollAndTap(
        tester,
        find.text('Language'),
        scrollable: find
            .descendant(
              of: find.byType(SettingsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.byType(LanguageScreen), findsOneWidget);

      await tester.tap(find.text('Urdu'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      // Bottom nav should now display Urdu labels
      expect(
        find.descendant(
          of: find.byType(HubBottomNavBar),
          matching: find.text('ہوم'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(HubBottomNavBar),
          matching: find.text('ترتیبات'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('5. Home Quick Hub -> Dhikr & Tasbeeh counts and switches presets', (
      tester,
    ) async {
      await _pumpMuslimHubApp(tester);

      final homeScroll = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await _scrollAndTap(
        tester,
        find.text('Dhikr & Tasbeeh'),
        scrollable: homeScroll,
      );

      expect(find.byType(DhikrScreen), findsOneWidget);
      expect(find.text('0'), findsOneWidget);

      // Tap Tasbeeh tap zone twice
      await tester.tap(find.text('Tap anywhere to count'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tap anywhere to count'));
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('6. Home Quick Hub -> Duas Hub searches & opens Dua Detail', (
      tester,
    ) async {
      await _pumpMuslimHubApp(tester);

      final homeScroll = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await _scrollAndTap(
        tester,
        find.text('Daily Duas'),
        scrollable: homeScroll,
      );

      expect(find.byType(DuasHubScreen), findsOneWidget);

      // Search & open a Dua detail screen
      await tester.enterText(find.byType(TextField).first, 'Morning');
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.textContaining('Morning').last,
        scrollable: find
            .descendant(
              of: find.byType(DuasHubScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.byType(DuaDetailScreen), findsOneWidget);

      // Pop back to DuasHubScreen
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DuasHubScreen), findsOneWidget);
    });

    testWidgets('7. Amal Tracker toggles Insights & Settings Notification screen renders alive hero', (
      tester,
    ) async {
      await _pumpMuslimHubApp(tester);

      // Switch to Amal tab
      await tester.tap(find.text('Amal'));
      await tester.pumpAndSettle();
      expect(find.byType(AmalDaySelector), findsOneWidget);

      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      expect(find.byType(AmalInsightsView), findsOneWidget);

      // Switch to Settings -> Notification
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      final settingsScroll = find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await _scrollAndTap(
        tester,
        find.text('Notification'),
        scrollable: settingsScroll,
      );

      expect(find.byType(PrayerNotificationSettingsScreen), findsOneWidget);
      expect(find.text('Adhan & Alarms Active'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Test Adhan Notification (5s)'),
        240,
        scrollable: find
            .descendant(
              of: find.byType(PrayerNotificationSettingsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Test Adhan Notification (5s)'), findsOneWidget);
    });
  });
}
