import 'package:adhan/adhan.dart';
import 'package:flutter/widgets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class PrayerSnapshot {
  final Prayer previousPrayer;
  final DateTime previousPrayerTime;
  final Prayer nextPrayer;
  final DateTime nextPrayerTime;
  final Prayer? _activeStripPrayer;
  /// Active slot in the 6-item Home timeline strip, including [Prayer.sunrise]
  /// between sunrise and Dhuhr so the highlighted card never stays stuck on Fajr.
  Prayer get activeStripPrayer => _activeStripPrayer ?? previousPrayer;
  final double progress;
  final DateTime tahajjudStart;
  final PrayerTimes today;

  const PrayerSnapshot({
    required this.previousPrayer,
    required this.previousPrayerTime,
    required this.nextPrayer,
    required this.nextPrayerTime,
    Prayer? activeStripPrayer,
    required this.progress,
    required this.tahajjudStart,
    required this.today,
  }) : _activeStripPrayer = activeStripPrayer;

  static PrayerSnapshot? fromPrayerTimes({
    required DateTime now,
    required PrayerTimes? yesterday,
    required PrayerTimes today,
    required PrayerTimes? tomorrow,
  }) {
    final fardPrayers = <(Prayer, DateTime)>[
      (Prayer.fajr, today.fajr),
      (Prayer.dhuhr, today.dhuhr),
      (Prayer.asr, today.asr),
      (Prayer.maghrib, today.maghrib),
      (Prayer.isha, today.isha),
    ];

    var previous = (
      Prayer.isha,
      yesterday?.isha ?? today.fajr.subtract(const Duration(hours: 8)),
    );
    var next = fardPrayers.first;

    for (final prayer in fardPrayers) {
      if (!prayer.$2.isAfter(now)) {
        previous = prayer;
      } else {
        next = prayer;
        break;
      }
    }

    if (!now.isBefore(today.isha)) {
      previous = (Prayer.isha, today.isha);
      next = (
        Prayer.fajr,
        tomorrow?.fajr ?? today.fajr.add(const Duration(days: 1)),
      );
    }

    // Track all 6 timeline slots including Sunrise so the Home strip advances
    // immediately: Isha -> Fajr -> Sunrise -> Dhuhr -> Asr -> Maghrib -> Isha.
    final stripSlots = <(Prayer, DateTime)>[
      (Prayer.fajr, today.fajr),
      (Prayer.sunrise, today.sunrise),
      (Prayer.dhuhr, today.dhuhr),
      (Prayer.asr, today.asr),
      (Prayer.maghrib, today.maghrib),
      (Prayer.isha, today.isha),
    ];
    var activeStripPrayer = Prayer.isha;
    for (final slot in stripSlots) {
      if (!slot.$2.isAfter(now)) {
        activeStripPrayer = slot.$1;
      } else {
        break;
      }
    }

    final interval = next.$2.difference(previous.$2).inMilliseconds;
    final elapsed = now.difference(previous.$2).inMilliseconds;
    final progress = interval <= 0 ? 0.0 : (elapsed / interval).clamp(0.0, 1.0);

    // Canonical Tahajjud / Last Third of the Night calculation
    final nextFajr = tomorrow?.fajr ?? today.fajr.add(const Duration(days: 1));
    final nightDuration = nextFajr.difference(today.maghrib);
    final tahajjudStart = today.maghrib.add(
      Duration(milliseconds: (nightDuration.inMilliseconds * 2 / 3).round()),
    );

    return PrayerSnapshot(
      today: today,
      previousPrayer: previous.$1,
      previousPrayerTime: previous.$2,
      nextPrayer: next.$1,
      nextPrayerTime: next.$2,
      activeStripPrayer: activeStripPrayer,
      progress: progress,
      tahajjudStart: tahajjudStart,
    );
  }
}

enum ForbiddenWindowKind { sunrise, zenith, sunset }

class ForbiddenTimeWindow {
  final ForbiddenWindowKind kind;
  final String title;
  final String subtitle;
  final DateTime start;
  final DateTime end;

  const ForbiddenTimeWindow({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.start,
    required this.end,
  });

  String localizedTitle(bool isUrdu) => switch (kind) {
    ForbiddenWindowKind.sunrise =>
      isUrdu ? 'طلوعِ آفتاب' : 'Sunrise (Tulu)',
    ForbiddenWindowKind.zenith =>
      isUrdu ? 'زوالِ آفتاب' : 'Zenith / Noon (Zawal)',
    ForbiddenWindowKind.sunset =>
      isUrdu ? 'غروبِ آفتاب' : 'Sunset (Ghurub)',
  };

  String localizedSubtitle(bool isUrdu) => switch (kind) {
    ForbiddenWindowKind.sunrise =>
      isUrdu ? 'سورج نکلتے وقت نفل ممنوع' : 'Prohibited during sunrise',
    ForbiddenWindowKind.zenith =>
      isUrdu ? 'دوپہر استواء کے وقت ممنوع' : 'Prohibited at mid-day peak',
    ForbiddenWindowKind.sunset =>
      isUrdu ? 'سورج ڈوبتے وقت نفل ممنوع' : 'Prohibited during setting sun',
  };

  bool isCurrent(DateTime now) => !now.isBefore(start) && now.isBefore(end);
}

abstract final class HomeLogics {
  static String formatCountdown(Duration? difference) {
    if (difference == null || difference.isNegative) {
      return '00:00:00';
    }
    final hours = difference.inHours.toString().padLeft(2, '0');
    final minutes = (difference.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (difference.inSeconds % 60).toString().padLeft(2, '0');
    return '${hours}h ${minutes}m ${seconds}s';
  }

  static String getPrayerDisplayName(Prayer prayer, {bool isFriday = false}) {
    return switch (prayer) {
      Prayer.fajr => 'Fajr',
      Prayer.sunrise => 'Sunrise',
      Prayer.dhuhr => isFriday ? "Jumu'ah" : 'Dhuhr',
      Prayer.asr => 'Asr',
      Prayer.maghrib => 'Maghrib',
      Prayer.isha => 'Isha',
      Prayer.none => 'None',
    };
  }

  static String getLocalizedPrayerName(
    BuildContext context,
    Prayer prayer, {
    bool isFriday = false,
  }) {
    final loc = context.loc;
    return switch (prayer) {
      Prayer.fajr => loc.prayerFajr,
      Prayer.sunrise => loc.prayerSunrise,
      Prayer.dhuhr => isFriday ? loc.prayerJumma : loc.prayerDhuhr,
      Prayer.asr => loc.prayerAsr,
      Prayer.maghrib => loc.prayerMaghrib,
      Prayer.isha => loc.prayerIsha,
      Prayer.none => loc.prayerNone,
    };
  }

  static List<ForbiddenTimeWindow> getForbiddenWindows(PrayerTimes times) {
    return [
      ForbiddenTimeWindow(
        kind: ForbiddenWindowKind.sunrise,
        title: 'Sunrise (Tulu)',
        subtitle: 'Prohibited during sunrise',
        start: times.sunrise,
        end: times.sunrise.add(const Duration(minutes: 15)),
      ),
      ForbiddenTimeWindow(
        kind: ForbiddenWindowKind.zenith,
        title: 'Zenith / Noon (Zawal)',
        subtitle: 'Prohibited at mid-day peak',
        start: times.dhuhr.subtract(const Duration(minutes: 10)),
        end: times.dhuhr,
      ),
      ForbiddenTimeWindow(
        kind: ForbiddenWindowKind.sunset,
        title: 'Sunset (Ghurub)',
        subtitle: 'Prohibited during setting sun',
        start: times.maghrib.subtract(const Duration(minutes: 15)),
        end: times.maghrib,
      ),
    ];
  }
}
