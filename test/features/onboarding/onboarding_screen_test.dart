import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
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
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('step 1 starts with English default and shows HubIllustratedHero', (tester) async {
    await _pumpOnboarding(tester);

    expect(find.text('Welcome to Muslim Hub'), findsOneWidget);
    expect(find.byType(HubIllustratedHero), findsOneWidget);
    expect(find.byKey(const ValueKey('lang_en')), findsOneWidget);
    expect(find.byKey(const ValueKey('lang_ur')), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    final enCard = tester.widget<HubSelectionCard>(find.byKey(const ValueKey('lang_en')));
    expect(enCard.isSelected, isTrue);

    final urCard = tester.widget<HubSelectionCard>(find.byKey(const ValueKey('lang_ur')));
    expect(urCard.isSelected, isFalse);
  });

  testWidgets('switching language to Urdu updates UI to Nastaleeq without jumping', (tester) async {
    final container = await _pumpOnboarding(tester);

    await tester.tap(find.byKey(const ValueKey('lang_ur')));
    await tester.pumpAndSettle();

    expect(container.read(appSettingsNotifierProvider).language, AppLanguage.ur);
    expect(find.text('خوش آمدید'), findsOneWidget);
    expect(find.text('آگے بڑھیں'), findsOneWidget);
  });

  testWidgets('advances to step 2 (location) with automatic GPS and manual options', (tester) async {
    await _pumpOnboarding(tester);

    // Tap Continue on Step 1
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Precise Prayer Times'), findsOneWidget);
    expect(find.byKey(const ValueKey('loc_auto')), findsOneWidget);
    expect(find.byKey(const ValueKey('loc_manual')), findsOneWidget);
  });

  testWidgets('back button navigates back to step 1 from step 2', (tester) async {
    await _pumpOnboarding(tester);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Precise Prayer Times'), findsOneWidget);

    // Tap back button
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Muslim Hub'), findsOneWidget);
  });

  testWidgets('step 2 continue triggers auto location request and advances to notifications', (tester) async {
    final container = await _pumpOnboarding(
      tester,
      useTestLocationNotifier: true,
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Precise Prayer Times'), findsOneWidget);

    // Tap Continue on Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    final locationNotifier = container.read(userLocationNotifierProvider.notifier) as _TestUserLocationNotifier;
    expect(locationNotifier.autoRequestsIfNeeded, 1);

    expect(find.text('Prayer Reminders'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
  });

  testWidgets('step 3 tapping notification button requests permissions and sets onboarding complete flag', (tester) async {
    final service = _TestNotificationService();
    final container = await _pumpOnboarding(
      tester,
      notificationService: service,
      useTestLocationNotifier: true,
    );

    // Step 1 -> Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2 -> Step 3
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Prayer Reminders'), findsOneWidget);

    // Step 3: Get Started
    await tester.tap(find.text('Get Started'));
    // Pump frames for async request
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(service.permissionRequests, 1);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getBool('onboarding_completed_v2'), isTrue);
  });

  testWidgets('step 3 tapping skip finishes onboarding without requesting permissions', (tester) async {
    final service = _TestNotificationService();
    final container = await _pumpOnboarding(
      tester,
      notificationService: service,
      useTestLocationNotifier: true,
    );

    // Step 1 -> Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2 -> Step 3
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Skip
    await tester.tap(find.text('Skip for now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(service.permissionRequests, 0);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getBool('onboarding_completed_v2'), isTrue);
  });
}
