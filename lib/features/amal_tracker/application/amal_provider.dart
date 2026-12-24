import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/repositories/amal_repository.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:muslim_hub/features/amal_tracker/domain/amal_insights_models.dart';

/// Active timeframe tab in the Amal Tracker.
enum AmalViewPeriod {
  today,
  weekly,
  monthly,
  yearly,
}

/// Active period selector state.
final amalViewPeriodProvider =
    StateProvider<AmalViewPeriod>((ref) => AmalViewPeriod.today);

/// Currently selected date in the Amal Tracker (allows navigating to past days).
final selectedAmalDateProvider =
    StateProvider<DateTime>((ref) => DateTime.now());

/// Selected reference date for Weekly / Monthly / Yearly insight exploration.
final selectedInsightDateProvider =
    StateProvider<DateTime>((ref) => DateTime.now());

/// Formatter helper for persistent storage keys
String _formatDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class CurrentAmalRecordNotifier extends Notifier<DailyAmalRecord> {
  static const String _recordPrefix = 'amal_record_v2_';
  static const MethodChannel _adhanChannel = MethodChannel(
    'com.smartailabs.muslim.hub/adhan_alarms',
  );

  @override
  DailyAmalRecord build() {
    final selectedDate = ref.watch(selectedAmalDateProvider);
    final dateKey = _formatDateKey(selectedDate);
    final prefs = ref.watch(sharedPreferencesProvider);
    return _readRecord(prefs, dateKey);
  }

  DailyAmalRecord _readRecord(dynamic prefs, String dateKey) {
    final rawJson = prefs.getString('$_recordPrefix$dateKey') as String?;
    if (rawJson != null) {
      try {
        final map = jsonDecode(rawJson) as Map<String, dynamic>;
        final farzMap = <String, PrayerLogStatus>{};
        final savedFarz = map['farz'] as Map<String, dynamic>? ?? {};

        for (final name in AmalLogics.prayerNames) {
          final val = savedFarz[name] as String? ?? 'none';
          farzMap[name] = PrayerLogStatus.values.firstWhere(
            (e) => e.name == val,
            orElse: () => PrayerLogStatus.none,
          );
        }

        final fastingStr = map['fasting'] as String? ?? 'none';
        final fastingType = FastingType.values.firstWhere(
          (e) => e.name == fastingStr,
          orElse: () => FastingType.none,
        );

        return DailyAmalRecord(
          dateKey: dateKey,
          farzPrayers: farzMap,
          rawatib: SunanRawatibState.fromJson(
            map['rawatib'] as Map<String, dynamic>?,
          ),
          nawafil: NawafilState.fromJson(
            map['nawafil'] as Map<String, dynamic>?,
          ),
          quranAdhkar: QuranAdhkarState.fromJson(
            map['quranAdhkar'] as Map<String, dynamic>?,
          ),
          fasting: fastingType,
          gaveSadaqah: map['gaveSadaqah'] as bool? ?? false,
          helpedSomeone: map['helpedSomeone'] as bool? ?? false,
        );
      } catch (_) {}
    }

    return DailyAmalRecord.initial(dateKey);
  }

  /// Flushes Flutter's in-memory SharedPreferences cache and reloads today's
  /// record from disk so native Android 1-tap notification logs appear instantly.
  Future<void> syncFromDisk() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.reload();
      final selectedDate = ref.read(selectedAmalDateProvider);
      final dateKey = _formatDateKey(selectedDate);
      final fresh = _readRecord(prefs, dateKey);
      state = fresh;
      ref.invalidate(amalWeeklyInsightsProvider);
      ref.invalidate(amalMonthlyInsightsProvider);
      ref.invalidate(amalYearlyInsightsProvider);
    } catch (_) {}
  }

  void setPrayerStatus(String prayerName, PrayerLogStatus status) {
    AmalLogics.onActionTap();
    final updated = Map<String, PrayerLogStatus>.from(state.farzPrayers);
    updated[prayerName] = status;
    state = state.copyWith(farzPrayers: updated);
    _persist();
    if (!isTestBinding) {
      unawaited(
        _adhanChannel
            .invokeMethod<void>('refreshPrayerNotification')
            .catchError((_) {}),
      );
    }
  }

  void updateRawatib(SunanRawatibState rawatib) {
    AmalLogics.onActionTap();
    state = state.copyWith(rawatib: rawatib);
    _persist();
  }

  void updateNawafil(NawafilState nawafil) {
    AmalLogics.onActionTap();
    state = state.copyWith(nawafil: nawafil);
    _persist();
  }

  void updateQuranAdhkar(QuranAdhkarState quranAdhkar) {
    AmalLogics.onActionTap();
    state = state.copyWith(quranAdhkar: quranAdhkar);
    _persist();
  }

  void setFasting(FastingType fasting) {
    AmalLogics.onActionTap();
    state = state.copyWith(fasting: fasting);
    _persist();
  }

  void toggleSadaqah() {
    AmalLogics.onActionTap();
    state = state.copyWith(gaveSadaqah: !state.gaveSadaqah);
    _persist();
  }

  void toggleHelpedSomeone() {
    AmalLogics.onActionTap();
    state = state.copyWith(helpedSomeone: !state.helpedSomeone);
    _persist();
  }

  void _persist() {
    final repo = ref.read(amalRepositoryProvider);
    repo.saveDailyRecord(state);

    // Invalidate cached insight providers so changes reflect immediately
    ref.invalidate(amalWeeklyInsightsProvider);
    ref.invalidate(amalMonthlyInsightsProvider);
    ref.invalidate(amalYearlyInsightsProvider);
  }
}

final currentAmalRecordProvider =
    NotifierProvider<CurrentAmalRecordNotifier, DailyAmalRecord>(() {
  return CurrentAmalRecordNotifier();
});

class QadhaUmriNotifier extends Notifier<QadhaUmriState> {
  @override
  QadhaUmriState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString('amal_qadha_umri_v2');
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return QadhaUmriState.fromJson(map);
      } catch (_) {}
    }
    return const QadhaUmriState();
  }

  void decrement(String prayer) {
    AmalLogics.onActionTap();
    switch (prayer) {
      case 'Fajr':
        if (state.fajr > 0) {
          state = state.copyWith(
            fajr: state.fajr - 1,
            totalPrayed: state.totalPrayed + 1,
          );
        }
        break;
      case 'Dhuhr':
        if (state.dhuhr > 0) {
          state = state.copyWith(
            dhuhr: state.dhuhr - 1,
            totalPrayed: state.totalPrayed + 1,
          );
        }
        break;
      case 'Asr':
        if (state.asr > 0) {
          state = state.copyWith(
            asr: state.asr - 1,
            totalPrayed: state.totalPrayed + 1,
          );
        }
        break;
      case 'Maghrib':
        if (state.maghrib > 0) {
          state = state.copyWith(
            maghrib: state.maghrib - 1,
            totalPrayed: state.totalPrayed + 1,
          );
        }
        break;
      case 'Isha':
        if (state.isha > 0) {
          state = state.copyWith(
            isha: state.isha - 1,
            totalPrayed: state.totalPrayed + 1,
          );
        }
        break;
      case 'Witr':
        if (state.witr > 0) {
          state = state.copyWith(
            witr: state.witr - 1,
            totalPrayed: state.totalPrayed + 1,
          );
        }
        break;
    }
    _save();
  }

  void setCustomCount(String prayer, int count) {
    AmalLogics.onActionTap();
    switch (prayer) {
      case 'Fajr':
        state = state.copyWith(fajr: count.clamp(0, 99999));
        break;
      case 'Dhuhr':
        state = state.copyWith(dhuhr: count.clamp(0, 99999));
        break;
      case 'Asr':
        state = state.copyWith(asr: count.clamp(0, 99999));
        break;
      case 'Maghrib':
        state = state.copyWith(maghrib: count.clamp(0, 99999));
        break;
      case 'Isha':
        state = state.copyWith(isha: count.clamp(0, 99999));
        break;
      case 'Witr':
        state = state.copyWith(witr: count.clamp(0, 99999));
        break;
    }
    _save();
  }

  void _save() {
    ref.read(amalRepositoryProvider).saveQadhaUmri(state);
    ref.invalidate(amalYearlyInsightsProvider);
  }
}

final qadhaUmriNotifierProvider =
    NotifierProvider<QadhaUmriNotifier, QadhaUmriState>(() {
  return QadhaUmriNotifier();
});

/// Weekly insights provider for the currently selected week.
final amalWeeklyInsightsProvider =
    FutureProvider.autoDispose<AmalWeeklyInsights>((ref) async {
  final repo = ref.watch(amalRepositoryProvider);
  final refDate = ref.watch(selectedInsightDateProvider);
  return repo.getWeeklyInsights(refDate);
});

/// Monthly insights provider for the currently selected month.
final amalMonthlyInsightsProvider =
    FutureProvider.autoDispose<AmalMonthlyInsights>((ref) async {
  final repo = ref.watch(amalRepositoryProvider);
  final refDate = ref.watch(selectedInsightDateProvider);
  return repo.getMonthlyInsights(refDate.year, refDate.month);
});

/// Yearly insights provider for the currently selected year.
final amalYearlyInsightsProvider =
    FutureProvider.autoDispose<AmalYearlyInsights>((ref) async {
  final repo = ref.watch(amalRepositoryProvider);
  final refDate = ref.watch(selectedInsightDateProvider);
  return repo.getYearlyInsights(refDate.year);
});
