import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';

/// Periodic stream provider that ticks every second for live countdown
final homeLiveTimeProvider = StreamProvider.autoDispose<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  controller.add(DateTime.now());

  final timer = Timer.periodic(const Duration(seconds: 1), (_) {
    if (!controller.isClosed) {
      controller.add(DateTime.now());
    }
  });

  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });

  return controller.stream;
});

/// Prayer snapshot provider that reacts to location and minute/date boundaries
/// without triggering 1-Hz astronomical recalculations.
final homePrayerSnapshotProvider = Provider.autoDispose<PrayerSnapshot?>((ref) {
  final location = ref.watch(userLocationNotifierProvider);
  if (location == null) return null;

  final minuteNow = ref.watch(
    homeLiveTimeProvider.select((asyncNow) {
      final dt = asyncNow.value ?? DateTime.now();
      return DateTime(dt.year, dt.month, dt.day, dt.hour, dt.minute);
    }),
  );
  final todayDate = DateTime(minuteNow.year, minuteNow.month, minuteNow.day);
  final today = ref.watch(prayerTimesProvider(location));
  final yesterday = ref.watch(
    prayerTimesForDateProvider((
      location,
      todayDate.subtract(const Duration(days: 1)),
    )),
  );
  final tomorrow = ref.watch(
    prayerTimesForDateProvider((
      location,
      todayDate.add(const Duration(days: 1)),
    )),
  );

  return PrayerSnapshot.fromPrayerTimes(
    now: minuteNow,
    yesterday: yesterday,
    today: today,
    tomorrow: tomorrow,
  );
});

/// Forbidden prayer windows provider
final homeForbiddenWindowsProvider =
    Provider.autoDispose<List<ForbiddenTimeWindow>>((ref) {
      final snapshot = ref.watch(homePrayerSnapshotProvider);
      if (snapshot == null) return const [];
      return HomeLogics.getForbiddenWindows(snapshot.today);
    });

/// Checks if current time is within any forbidden window
final homeCurrentForbiddenWindowProvider =
    Provider.autoDispose<ForbiddenTimeWindow?>((ref) {
      final windows = ref.watch(homeForbiddenWindowsProvider);
      final minuteNow = ref.watch(
        homeLiveTimeProvider.select((asyncNow) {
          final dt = asyncNow.value ?? DateTime.now();
          return DateTime(dt.year, dt.month, dt.day, dt.hour, dt.minute);
        }),
      );
      for (final window in windows) {
        if (window.isCurrent(minuteNow)) {
          return window;
        }
      }
      return null;
    });
