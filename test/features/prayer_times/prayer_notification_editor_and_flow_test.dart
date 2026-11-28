import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/notification_sound_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_notification_settings_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/adhan_status_hero_card.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

class _RecordingNotificationService extends NotificationService {
  _RecordingNotificationService({this.permissionGranted = true});

  final bool permissionGranted;
  int hasPermissionCalls = 0;
  int requestPermissionCalls = 0;
  final List<
    ({
      String prayerName,
      String? soundAsset,
      String? volumeType,
      int delaySeconds,
    })
  >
  scheduledTests = [];

  @override
  Future<void> init() async {}

  @override
  Future<bool> hasPermission() async {
    hasPermissionCalls++;
    return permissionGranted;
  }

  @override
  Future<bool?> requestPermissions() async {
    requestPermissionCalls++;
    return permissionGranted;
  }

  @override
  Future<bool> hasExactAlarmPermission() async => true;

  @override
  Future<void> scheduleTestNotification({
    required String prayerName,
    String? soundAsset,
    String? volumeType,
    int delaySeconds = 5,
  }) async {
    scheduledTests.add((
      prayerName: prayerName,
      soundAsset: soundAsset,
      volumeType: volumeType,
      delaySeconds: delaySeconds,
    ));
  }
}

class _FixedBatteryService extends BatteryOptimizationService {
  const _FixedBatteryService(this.ignored);
  final bool ignored;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => ignored;
}

class _MockReliabilityBridge extends NativeAdhanBridge {
  _MockReliabilityBridge({this.battery = true, this.exact = true});
  final bool battery;
  final bool exact;

  @override
  Future<AdhanReliabilityDiagnostics?> getReliabilityDiagnostics() async {
    return AdhanReliabilityDiagnostics(
      notificationsEnabled: true,
      exactAlarmsGranted: exact,
      batteryUnrestricted: battery,
      fullScreenIntentGranted: true,
      promotedLiveUpdatesSupported: false,
      promotedLiveUpdatesGranted: false,
      manufacturer: 'Samsung',
      sdkInt: 34,
      nextMutedOnce: false,
      hasNativeOfflineConfig: true,
    );
  }
}

class _FixedLocationNotifier extends UserLocationNotifier {
  @override
  UserLocation? build() => const UserLocation(
    34.0151,
    71.5249,
    city: 'Peshawar',
    country: 'Pakistan',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prayer Notification Settings & Per-Prayer Editor Flow', () {
    test(
      'setAllNotificationsEnabled toggles all keys atomically & getNotificationVolumeType respects defaults',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final notif = _RecordingNotificationService();

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            notificationServiceProvider.overrideWithValue(notif),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(
          prayerTimesSettingsNotifierProvider.notifier,
        );

        // Daily prayer defaults to alarm volume, non-daily defaults to notification
        expect(
          notifier.getNotificationVolumeType(PrayerNotifKey.dhuhr),
          NotificationVolumeType.alarm,
        );
        expect(
          notifier.getNotificationVolumeType(PrayerNotifKey.suhoor),
          NotificationVolumeType.notification,
        );

        // Turn all OFF, then turn all back ON checking permission once
        final offOk = await notifier.setAllNotificationsEnabled(false);
        expect(offOk, isTrue);
        var current = container.read(prayerTimesSettingsNotifierProvider);
        expect(current.notificationSettings.values.every((v) => !v), isTrue);

        final onOk = await notifier.setAllNotificationsEnabled(true);
        expect(onOk, isTrue);
        expect(notif.hasPermissionCalls, 1);
        current = container.read(prayerTimesSettingsNotifierProvider);
        expect(current.notificationSettings.values.every((v) => v), isTrue);
      },
    );

    testWidgets(
      'Dhuhr editor connects Sound + Volume, Timing, Test (with Default & Adhan), Reliability, and Live Tracker end-to-end',
      (tester) async {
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
        final prefs = await SharedPreferences.getInstance();
        final notif = _RecordingNotificationService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              notificationServiceProvider.overrideWithValue(notif),
              userLocationNotifierProvider.overrideWith(
                _FixedLocationNotifier.new,
              ),
              batteryOptimizationServiceProvider.overrideWithValue(
                const _FixedBatteryService(true),
              ),
              nativeAdhanBridgeProvider.overrideWithValue(
                _MockReliabilityBridge(battery: true, exact: true),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const PrayerNotificationSettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Dhuhr row from main notification settings list -> opens Dhuhr editor
        await tester.scrollUntilVisible(
          find.text('Dhuhr'),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dhuhr'));
        await tester.pumpAndSettle();

        expect(find.byType(PrayerNotificationEditorScreen), findsOneWidget);
        expect(find.text('Dhuhr'), findsOneWidget);
        expect(find.text('Salah Sound · Alarm Volume'), findsOneWidget);
        expect(find.text('On exact prayer time'), findsOneWidget);

        // 1. Test Adhan on Dhuhr -> fires Adhan sound + Alarm volume + live countdown
        await tester.tap(find.text('Test Adhan Notification (5s)'));
        await tester.pump();
        expect(notif.scheduledTests.length, 1);
        expect(notif.scheduledTests.last.prayerName, 'Dhuhr');
        expect(notif.scheduledTests.last.soundAsset, 'assets/sounds/azan1.mp3');
        expect(notif.scheduledTests.last.volumeType, 'alarm');
        expect(find.text('5s'), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));

        // 2. Tap Sound -> opens full NotificationSoundScreen (with Volume Control!)
        await tester.tap(find.text('Sound'));
        await tester.pumpAndSettle();
        expect(find.byType(NotificationSoundScreen), findsOneWidget);
        expect(find.text('VOLUME CONTROL'), findsOneWidget);
        expect(find.text('Notification Volume'), findsOneWidget);

        // Switch volume stream to Notification Volume, then pick Default sound
        await tester.scrollUntilVisible(
          find.text('Notification Volume'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Notification Volume'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Default'),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Default'));
        await tester.pumpAndSettle();

        // Pop back to Dhuhr editor -> Sound subtitle updates & Default test passes '' (not null)
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Default'), findsOneWidget);

        await tester.tap(find.text('Test Adhan Notification (5s)'));
        await tester.pump();
        expect(notif.scheduledTests.length, 2);
        expect(notif.scheduledTests.last.soundAsset, '');
        expect(notif.scheduledTests.last.volumeType, 'notification');
        await tester.pump(const Duration(seconds: 6));

        // 3. Tap Notification Time -> opens NotificationTimingScreen -> select 5m prep
        await tester.tap(find.text('Notification Time'));
        await tester.pumpAndSettle();
        expect(find.byType(NotificationTimingScreen), findsOneWidget);
        expect(find.text('5m Wudu prep + exact Adhan'), findsOneWidget);
        await tester.tap(find.text('5m Wudu prep + exact Adhan'));
        await tester.pumpAndSettle();

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('5m Wudu prep + exact Adhan'), findsOneWidget);

        // 4. Tap Reliable Background Adhan -> opens BatteryOptimizationGuideSheet
        await tester.scrollUntilVisible(
          find.text('Reliable Background Adhan'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Reliable Background Adhan'));
        await tester.pumpAndSettle();
        expect(find.byType(BatteryOptimizationGuideSheet), findsOneWidget);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        // 5. Toggle Live Status Bar Prayer Tracker OFF -> updates persisted state cleanly
        await tester.scrollUntilVisible(
          find.text('Live Status Bar Prayer Tracker'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Live Status Bar Prayer Tracker'));
        await tester.pumpAndSettle();

        final savedRaw = prefs.getString('prayer_times_settings')!;
        final savedMap = jsonDecode(savedRaw) as Map<String, dynamic>;
        expect(savedMap['showOngoingPrayerNotification'], isFalse);
      },
    );

    testWidgets(
      'Reliable Background Adhan shows 3/4 warning badge when Exact Alarm is denied',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final notif = _RecordingNotificationService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              notificationServiceProvider.overrideWithValue(notif),
              batteryOptimizationServiceProvider.overrideWithValue(
                const _FixedBatteryService(true),
              ),
              nativeAdhanBridgeProvider.overrideWithValue(
                _MockReliabilityBridge(battery: true, exact: false),
              ),
              adhanReliabilityProvider.overrideWith(
                () => _StubReliabilityNotifier(
                  const AdhanReliabilityState(
                    notificationsEnabled: true,
                    exactAlarmsGranted: false,
                    batteryUnrestricted: true,
                    fullScreenIntentGranted: true,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const PrayerNotificationEditorScreen(
                prayerKey: PrayerNotifKey.dhuhr,
                prayerName: 'Dhuhr',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('3/4'), findsOneWidget);
      },
    );

    testWidgets(
      'Permission denied prevents enabling Live Tracker and keeps prayer toggle unchanged',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'prayer_times_settings': jsonEncode({
            'showOngoingPrayerNotification': false,
            'notificationSettings': {'dhuhr': false},
          }),
        });
        final prefs = await SharedPreferences.getInstance();
        final notif = _RecordingNotificationService(permissionGranted: false);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              notificationServiceProvider.overrideWithValue(notif),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const PrayerNotificationEditorScreen(
                prayerKey: PrayerNotifKey.dhuhr,
                prayerName: 'Dhuhr',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Live Status Bar Prayer Tracker'));
        await tester.pumpAndSettle(const Duration(milliseconds: 250));

        expect(
          find.text(
            'Allow notification permission to show Live Prayer Tracker.',
          ),
          findsOneWidget,
        );
        toastification.dismissAll(delayForAnimation: false);
        await tester.pumpAndSettle();

        final savedRaw = prefs.getString('prayer_times_settings')!;
        final savedMap = jsonDecode(savedRaw) as Map<String, dynamic>;
        expect(savedMap['showOngoingPrayerNotification'], isFalse);
      },
    );

    testWidgets(
      'AdhanStatusHeroCard renders healthy 4/4 state, partial 2/4 Action Needed state with Fix Now, and Urdu cleanly',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final notif = _RecordingNotificationService();

        // 1. Healthy 4/4 state in Dark English mode
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('hero_4_4'),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              notificationServiceProvider.overrideWithValue(notif),
              userLocationNotifierProvider.overrideWith(
                _FixedLocationNotifier.new,
              ),
              adhanReliabilityProvider.overrideWith(
                () => _StubReliabilityNotifier(
                  const AdhanReliabilityState(
                    notificationsEnabled: true,
                    exactAlarmsGranted: true,
                    batteryUnrestricted: true,
                    fullScreenIntentGranted: true,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: ThemeData.dark(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: AdhanStatusHeroCard(
                    palette: SettingsPalette.dark,
                    isUrdu: false,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        expect(find.text('Adhan & Alarms Active'), findsOneWidget);
        expect(find.text('4/4 Ready'), findsOneWidget);
        expect(find.text('Fix Now'), findsNothing);
        expect(tester.takeException(), isNull);

        // 2. Partial 2/4 safeguard missing state -> shows Action Needed & Fix Now
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('hero_2_4'),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              notificationServiceProvider.overrideWithValue(notif),
              userLocationNotifierProvider.overrideWith(
                _FixedLocationNotifier.new,
              ),
              adhanReliabilityProvider.overrideWith(
                () => _StubReliabilityNotifier(
                  const AdhanReliabilityState(
                    notificationsEnabled: true,
                    exactAlarmsGranted: false,
                    batteryUnrestricted: false,
                    fullScreenIntentGranted: true,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: AdhanStatusHeroCard(
                    palette: SettingsPalette.light,
                    isUrdu: false,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        expect(find.text('Action Needed: Enable Exact Alarms'), findsOneWidget);
        expect(find.text('2/4 Ready'), findsOneWidget);
        expect(find.text('Fix Now'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 3. Urdu localization with RTL renders with zero overflow
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('hero_ur'),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              notificationServiceProvider.overrideWithValue(notif),
              userLocationNotifierProvider.overrideWith(
                _FixedLocationNotifier.new,
              ),
              adhanReliabilityProvider.overrideWith(
                () => _StubReliabilityNotifier(
                  const AdhanReliabilityState(
                    notificationsEnabled: true,
                    exactAlarmsGranted: true,
                    batteryUnrestricted: true,
                    fullScreenIntentGranted: true,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ur'),
              theme: ThemeData.dark(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: AdhanStatusHeroCard(
                    palette: SettingsPalette.dark,
                    isUrdu: true,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        expect(find.text('اذان اور نوٹیفکیشن فعال ہیں'), findsOneWidget);
        expect(find.text('4/4 محفوظ'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _StubReliabilityNotifier extends AdhanReliabilityNotifier {
  _StubReliabilityNotifier(this._initial);
  final AdhanReliabilityState _initial;

  @override
  AdhanReliabilityState build() => _initial;
}
