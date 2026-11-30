import 'dart:convert';

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_hero_prayer.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OfflineFakeNotifService extends NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> hasExactAlarmPermission() async => true;

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> cancelStalePrayerNotifications(List<int> ids) async {}
}

class _TrackingNativeBridge extends NativeAdhanBridge {
  int ensureHealthyCalls = 0;
  int syncNativeConfigCalls = 0;
  bool nextEnsureHealthyResult = true;
  NativePrayerConfigPayload? lastSyncedPayload;

  @override
  Future<bool> ensureHealthySchedule() async {
    ensureHealthyCalls++;
    return nextEnsureHealthyResult;
  }

  @override
  Future<bool> syncNativeConfig(NativePrayerConfigPayload config) async {
    syncNativeConfigCalls++;
    lastSyncedPayload = config;
    return true;
  }
}

class _PeshawarOfflineLocation extends UserLocationNotifier {
  @override
  UserLocation? build() {
    return const UserLocation(
      34.0151,
      71.5249,
      city: 'Peshawar',
      country: 'Pakistan',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Offline Adhan Reliability & Self-Healing Integration Tests', () {
    test('Same-day app open repairs wiped native alarms when ensureHealthySchedule reports unhealthy', () async {
      SharedPreferences.setMockInitialValues({
        'prayer_times_settings': jsonEncode({
          'notificationSettings': {
            'fajr': true,
            'sunrise': false,
            'dhuhr': true,
            'asr': true,
            'maghrib': true,
            'isha': true,
            'suhoor': false,
            'iftar': false,
            'eid': false,
          },
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final bridge = _TrackingNativeBridge();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(_OfflineFakeNotifService()),
          nativeAdhanBridgeProvider.overrideWithValue(bridge),
          userLocationNotifierProvider.overrideWith(_PeshawarOfflineLocation.new),
        ],
      );
      addTearDown(container.dispose);

      final manager = container.read(prayerNotificationManagerProvider);
      manager.overrideNativeAndroidForTest = true;

      // Baseline sync: writes offline config + daily signature cleanly
      await manager.scheduleNotifications(force: true);
      expect(bridge.syncNativeConfigCalls, greaterThanOrEqualTo(1));
      expect(bridge.lastSyncedPayload?.city, 'Peshawar');

      final baselineSyncCalls = bridge.syncNativeConfigCalls;
      final baselineHealthCalls = bridge.ensureHealthyCalls;

      // Simulate Play Store update or OEM freezer wiping OS AlarmManager slots later same day:
      // signature matches, yet ensureHealthySchedule() returns false -> must self-heal offline!
      bridge.nextEnsureHealthyResult = false;
      await manager.scheduleNotificationsIfNeeded();
      expect(bridge.ensureHealthyCalls, baselineHealthCalls + 1);
      expect(bridge.syncNativeConfigCalls, baselineSyncCalls + 1);

      // Subsequent healthy launch skips redundant rescheduling
      bridge.nextEnsureHealthyResult = true;
      await manager.scheduleNotificationsIfNeeded();
      expect(bridge.ensureHealthyCalls, baselineHealthCalls + 2);
      expect(bridge.syncNativeConfigCalls, baselineSyncCalls + 1);
    });

    test('AdhanReliabilityDiagnostics preserves backward-compatible defaults and tracks activeAlarmCount', () {
      final legacyMap = {
        'notificationsEnabled': true,
        'exactAlarmsGranted': true,
        'batteryUnrestricted': false,
        'fullScreenIntentGranted': true,
        'manufacturer': 'TECNO',
        'sdkInt': 34,
      };
      final legacy = AdhanReliabilityDiagnostics.fromMap(legacyMap);
      expect(legacy.activeAlarmCount, 0);
      expect(legacy.allCoreChecksPassed, isFalse);

      final healthy = AdhanReliabilityDiagnostics.fromMap({
        ...legacyMap,
        'batteryUnrestricted': true,
        'activeAlarmCount': 10,
      });
      expect(healthy.activeAlarmCount, 10);
      expect(healthy.allCoreChecksPassed, isTrue);
    });

    testWidgets('HomeHeroPrayer renders non-negative countdown even at exact prayer transition boundary', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final today = PrayerTimes(
        Coordinates(34.0151, 71.5249),
        DateComponents(2026, 11, 30),
        CalculationMethod.karachi.getParameters()..madhab = Madhab.hanafi,
      );
      // 3 seconds past nextPrayerTime in snapshot simulation -> must clamp to zero, never negative
      final pastBoundaryNow = today.asr.add(const Duration(seconds: 3));
      final snapshot = PrayerSnapshot(
        previousPrayer: Prayer.dhuhr,
        previousPrayerTime: today.dhuhr,
        nextPrayer: Prayer.asr,
        nextPrayerTime: today.asr,
        progress: 1.0,
        tahajjudStart: today.fajr.subtract(const Duration(hours: 2)),
        today: today,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            homePrayerSnapshotProvider.overrideWithValue(snapshot),
            homeLiveTimeProvider.overrideWith((ref) => Stream.value(pastBoundaryNow)),
          ],
          child: const MaterialApp(home: Scaffold(body: HomeHeroPrayer())),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('-'), findsNothing);
      expect(find.text('100%'), findsOneWidget);
    });
  });
}

