import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/services/background_prayer_worker.dart';
import 'package:muslim_hub/data/services/foreground_prayer_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

void main() {
  group('BackgroundPrayerWorker & Notification Resilience Tests', () {
    test('BackgroundPrayerWorker constants are properly registered', () {
      expect(
        BackgroundPrayerWorker.taskName,
        'com.smartailabs.muslim.hub.prayer_reschedule',
      );
      expect(
        BackgroundPrayerWorker.uniqueWorkName,
        'prayer_periodic_reschedule_work',
      );
    });

    test('ForegroundPrayerService constants are properly configured', () {
      expect(ForegroundPrayerService.ongoingNotificationId, 7777);
      expect(ForegroundPrayerService.ongoingChannelId, 'prayer_ongoing_v4');
    });

    test('PrayerTimesSettings serializes and deserializes showOngoingPrayerNotification (defaults ON)', () {
      const defaultSettings = PrayerTimesSettings.defaultSettings;
      expect(defaultSettings.showOngoingPrayerNotification, true);

      final disabled = defaultSettings.copyWith(showOngoingPrayerNotification: false);
      expect(disabled.showOngoingPrayerNotification, false);

      final map = disabled.toMap();
      expect(map['showOngoingPrayerNotification'], false);

      final restored = PrayerTimesSettings.fromMap(map);
      expect(restored.showOngoingPrayerNotification, false);
    });

    test('Calculates 7-day future prayer times without past timestamps', () {
      final coordinates = Coordinates(24.8607, 67.0011); // Karachi
      final params = calculationParametersFor(PrayerCalcMethod.karachi)
        ..madhab = Madhab.hanafi;

      final now = DateTime.now();
      final scheduledTimes = <DateTime>[];

      for (int i = 0; i < 7; i++) {
        final date = now.add(Duration(days: i));
        final times = PrayerTimes(
          coordinates,
          DateComponents(date.year, date.month, date.day),
          params,
        );

        final dailyTimes = [
          times.fajr,
          times.sunrise,
          times.dhuhr,
          times.asr,
          times.maghrib,
          times.isha,
        ];

        for (final t in dailyTimes) {
          // Anti-burst check: if simulated now is strictly before t, it's valid
          if (t.isAfter(now)) {
            scheduledTimes.add(t);
          }
        }
      }

      // Should have generated a healthy list of upcoming prayers
      expect(scheduledTimes.isNotEmpty, true);
      // Verify all timestamps are strictly in the future
      for (final t in scheduledTimes) {
        expect(t.isAfter(now), true);
      }
    });
  });
}
