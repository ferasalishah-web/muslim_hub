import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotificationService extends NotificationService {
  int cancelAllCalls = 0;
  int cancelStaleCalls = 0;
  int activeScheduleOps = 0;
  int maxConcurrentScheduleOps = 0;
  final List<DateTime> scheduledDates = [];

  @override
  Future<void> init() async {}

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }

  @override
  Future<void> cancelStalePrayerNotifications(List<int> ids) async {
    cancelStaleCalls++;
  }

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
  }) async {
    activeScheduleOps++;
    if (activeScheduleOps > maxConcurrentScheduleOps) {
      maxConcurrentScheduleOps = activeScheduleOps;
    }
    await Future<void>.delayed(const Duration(milliseconds: 2));
    scheduledDates.add(scheduledDate);
    activeScheduleOps--;
  }
}

class _FixedLocationNotifier extends UserLocationNotifier {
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

  test('PrayerNotificationManager serializes concurrent calls, awaits all alarms, and never calls cancelAll()', () async {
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
    final fakeNotif = _FakeNotificationService();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(fakeNotif),
        userLocationNotifierProvider.overrideWith(_FixedLocationNotifier.new),
      ],
    );
    addTearDown(container.dispose);

    final manager = container.read(prayerNotificationManagerProvider);

    // Trigger 3 overlapping reschedules concurrently
    await Future.wait([
      manager.scheduleNotifications(force: true),
      manager.scheduleNotifications(force: true),
      manager.scheduleNotifications(force: true),
    ]);

    // Must never call global cancelAll() (protects ForegroundPrayerService id=7777)
    expect(fakeNotif.cancelAllCalls, 0);
    expect(fakeNotif.cancelStaleCalls, greaterThanOrEqualTo(1));

    // Must serialize and await every single scheduleNotification call cleanly
    expect(fakeNotif.maxConcurrentScheduleOps, 1);
    expect(fakeNotif.scheduledDates, isNotEmpty);

    // Every scheduled time must strictly be in the future
    final now = DateTime.now();
    for (final dt in fakeNotif.scheduledDates) {
      expect(dt.isAfter(now.subtract(const Duration(seconds: 5))), isTrue);
    }
  });
}

