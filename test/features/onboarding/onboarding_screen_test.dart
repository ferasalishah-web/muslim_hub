import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestNotificationService extends NotificationService {
  int permissionRequests = 0;

  @override
  Future<void> init() async {}

  @override
  Future<bool?> requestPermissions() async {
    permissionRequests++;
    return true;
  }
}

class _TestUserLocationNotifier extends UserLocationNotifier {
  int automaticRequests = 0;
  int autoRequestsIfNeeded = 0;

  @override
  build() => null;

  @override
  Future<bool> updateUserLocation() async {
    automaticRequests++;
    state = const UserLocation(
      34.0151,
      71.5249,
      country: 'Pakistan',
      countryCode: 'PK',
      city: 'Peshawar',
      source: UserLocationSource.automatic,
    );
    return true;
  }

  @override
  Future<void> autoRequestLocationIfNeeded() async {
    autoRequestsIfNeeded++;
    state = const UserLocation(
      34.0151,
      71.5249,
      country: 'Pakistan',
      countryCode: 'PK',
      city: 'Peshawar',
      source: UserLocationSource.automatic,
    );
  }
}

Future<ProviderContainer> _pumpOnboarding(
  WidgetTester tester, {
  NotificationService? notificationService,
  bool useTestLocationNotifier = false,
  Map<String, Object> initialPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(Map<String, Object>.from(initialPrefs));
  final preferences = await SharedPreferences.getInstance();

  late ProviderContainer container;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        if (notificationService != null)
          notificationServiceProvider.overrideWithValue(notificationService),
        if (useTestLocationNotifier)
          userLocationNotifierProvider.overrideWith(
            _TestUserLocationNotifier.new,
          ),
      ],
      child: Consumer(
        builder: (context, ref, child) {
          container = ProviderScope.containerOf(context);
          final settings = ref.watch(appSettingsNotifierProvider);
          return MaterialApp(
            locale: Locale(settings.language.languageCode),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingScreen(),
          );
        },
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 350));
  return container;
}

void main() {
  testWidgets(
    'step 1 starts with English default and shows language & appearance selectors',
    (tester) async {
      await _pumpOnboarding(tester);

      expect(find.text('Welcome to Muslim Hub'), findsOneWidget);
      expect(find.byKey(const ValueKey('onboarding_lang_en')), findsOneWidget);
      expect(find.byKey(const ValueKey('onboarding_lang_ur')), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    },
  );

  testWidgets('switching language to Urdu updates UI cleanly', (tester) async {
    final container = await _pumpOnboarding(tester);

    await tester.tap(find.byKey(const ValueKey('onboarding_lang_ur')));
    await tester.pump(const Duration(milliseconds: 350));

    expect(
      container.read(appSettingsNotifierProvider).language,
      AppLanguage.ur,
    );
    expect(find.text('مسلم ہب میں خوش آمدید'), findsOneWidget);
    expect(find.text('آگے بڑھیں'), findsOneWidget);
  });

  testWidgets(
    'advances through Focus Goals to Horizon Location with shared HubLocationSetupPanel',
    (tester) async {
      await _pumpOnboarding(tester);

      // Step 1 -> Step 2 (Daily Spiritual Focus)
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Personalize Your Journey'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('onboarding_goal_prayers')),
        findsOneWidget,
      );

      // Step 2 -> Step 3 (Horizon Location + shared HubLocationSetupPanel)
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Accurate times for your sky'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('hub_location_auto_card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('hub_location_manual_card')),
        findsOneWidget,
      );
    },
  );

  testWidgets('back button navigates back to step 1 from step 2', (
    tester,
  ) async {
    await _pumpOnboarding(tester);

    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Personalize Your Journey'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding_back_btn')));
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Welcome to Muslim Hub'), findsOneWidget);
  });

  testWidgets(
    'location continue triggers auto location request and advances to notifications',
    (tester) async {
      final container = await _pumpOnboarding(
        tester,
        useTestLocationNotifier: true,
      );

      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Accurate times for your sky'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));

      final locationNotifier =
          container.read(userLocationNotifierProvider.notifier)
              as _TestUserLocationNotifier;
      expect(locationNotifier.autoRequestsIfNeeded, 1);

      expect(find.text('Never miss a sacred moment'), findsOneWidget);
      expect(find.text('Enable Adhan & Begin'), findsOneWidget);
      expect(find.text('Skip for now'), findsOneWidget);
    },
  );

  testWidgets(
    'notifications step tapping Enable Adhan & Begin requests permissions and sets onboarding complete flag',
    (tester) async {
      final service = _TestNotificationService();
      final container = await _pumpOnboarding(
        tester,
        notificationService: service,
        useTestLocationNotifier: true,
      );

      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Never miss a sacred moment'), findsOneWidget);

      await tester.tap(find.text('Enable Adhan & Begin'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(service.permissionRequests, 1);
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getBool('onboarding_completed_v2'), isTrue);
    },
  );

  testWidgets(
    'notifications step tapping skip finishes onboarding without requesting permissions',
    (tester) async {
      final service = _TestNotificationService();
      final container = await _pumpOnboarding(
        tester,
        notificationService: service,
        useTestLocationNotifier: true,
      );

      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Skip for now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(service.permissionRequests, 0);
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getBool('onboarding_completed_v2'), isTrue);
    },
  );
}
