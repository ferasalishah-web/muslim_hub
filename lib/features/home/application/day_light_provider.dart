import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/core/theme/day_light.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';

/// Debug-only QA override for previewing every lifecycle state of
/// `HomeRamadanCard` directly from the Developer Panel.
enum RamadanPreviewOverride {
  auto,
  upcoming,
  duringRamadan,
  lastTenNights,
}

class RamadanPreviewOverrideNotifier extends Notifier<RamadanPreviewOverride> {
  @override
  RamadanPreviewOverride build() => RamadanPreviewOverride.auto;

  void setOverride(RamadanPreviewOverride value) => state = value;
}

final ramadanPreviewOverrideProvider =
    NotifierProvider<RamadanPreviewOverrideNotifier, RamadanPreviewOverride>(
      RamadanPreviewOverrideNotifier.new,
    );

/// Which window of the day Home should be painting right now.
///
/// Driven by the prayer snapshot's `nextPrayer`, which already recalculates at
/// every prayer boundary — so this costs nothing extra and never ticks at 1 Hz.
/// Brightness is *not* resolved here: widgets read it from `Theme.of(context)`
/// so light/dark/system all behave correctly.
final dayPhaseProvider = Provider.autoDispose<DayPhase>((ref) {
  final snapshot = ref.watch(homePrayerSnapshotProvider);
  if (snapshot == null) return DayLight.phaseFromClock(clock.now());
  return DayLight.phaseForPrayer(snapshot.nextPrayer);
});

/// Palette for the current phase, with [isDark] supplied by the caller.
DayLight watchDayLight(WidgetRef ref, {required bool isDark}) =>
    DayLight.forPhase(ref.watch(dayPhaseProvider), isDark: isDark);

/// True while the Hijri month is Ramadan (respecting the user's ±2 correction).
/// In debug builds, also respects Developer Panel Ramadan preview overrides.
final isRamadanProvider = Provider.autoDispose<bool>((ref) {
  if (!kReleaseMode) {
    final override = ref.watch(ramadanPreviewOverrideProvider);
    switch (override) {
      case RamadanPreviewOverride.duringRamadan:
      case RamadanPreviewOverride.lastTenNights:
        return true;
      case RamadanPreviewOverride.upcoming:
        return false;
      case RamadanPreviewOverride.auto:
        final previews = ref.watch(
          appSettingsNotifierProvider.select((s) => s.eventPreviews),
        );
        if (previews.contains(HomeEvent.ramadan)) return true;
        break;
    }
  }
  final correction = ref.watch(
    appSettingsNotifierProvider.select((s) => s.hijriCorrection),
  );
  final today = ref.watch(currentDayProvider);
  return correctedHijriForGregorian(today, correction).hMonth == 9;
});