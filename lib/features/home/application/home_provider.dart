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

/// Prayer snapshot provider that reacts to location and time updates
final homePrayerSnapshotProvider = Provider.autoDispose<PrayerSnapshot?>((ref) {
  final location = ref.watch(userLocationNotifierProvider);
  if (location == null) return null;

  final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
  final today = ref.watch(prayerTimesProvider(location));
  final yesterday = ref.watch(
    prayerTimesForDateProvider((
      location,
      now.subtract(const Duration(days: 1)),
    )),
  );
  final tomorrow = ref.watch(
    prayerTimesForDateProvider((
      location,
      now.add(const Duration(days: 1)),
    )),
  );

  return PrayerSnapshot.fromPrayerTimes(
    now: now,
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
      final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
      for (final window in windows) {
        if (window.isCurrent(now)) {
          return window;
        }
      }
      return null;
    });
