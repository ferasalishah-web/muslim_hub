import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/providers/core_providers.dart';
import 'package:muslim_hub/data/database/daos/amal_dao.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:muslim_hub/features/amal_tracker/domain/amal_insights_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final amalRepositoryProvider = Provider<AmalRepository>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final dao = appDb != null ? AmalDao(appDb.database) : null;
  final repo = AmalRepository(dao: dao, prefs: prefs);
  repo.migrateFromSharedPreferencesIfNeeded();
  return repo;
});

class AmalRepository {
  final AmalDao? _dao;
  final SharedPreferences _prefs;

  static const String _migratedKey = 'KEY_AMAL_SQLITE_MIGRATED_V3';
  static const String _recordPrefix = 'amal_record_v2_';
  static const String _qadhaStorageKey = 'amal_qadha_umri_v2';

  AmalRepository({required AmalDao? dao, required SharedPreferences prefs})
      : _dao = dao,
        _prefs = prefs;

  String formatDateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// One-time safe background migration of legacy SharedPreferences JSON into SQLite.
  Future<void> migrateFromSharedPreferencesIfNeeded() async {
    if (_dao == null) return;
    final isMigrated = _prefs.getBool(_migratedKey) ?? false;
    if (isMigrated) return;

    try {
      final recordsToMigrate = <DailyAmalRecord>[];
      final allKeys = _prefs.getKeys();

      for (final key in allKeys) {
        if (!key.startsWith(_recordPrefix)) continue;
        final rawJson = _prefs.getString(key);
        if (rawJson == null) continue;

        try {
          final dateKey = key.replaceFirst(_recordPrefix, '');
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
          final fasting = FastingType.values.firstWhere(
            (e) => e.name == fastingStr,
            orElse: () => FastingType.none,
          );

          recordsToMigrate.add(
            DailyAmalRecord(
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
              fasting: fasting,
              gaveSadaqah: map['gaveSadaqah'] as bool? ?? false,
              helpedSomeone: map['helpedSomeone'] as bool? ?? false,
            ),
          );
        } catch (_) {}
      }

      if (recordsToMigrate.isNotEmpty) {
        await _dao.upsertBatch(recordsToMigrate);
      }

      // Migrate Qadha Umri
      final rawQadha = _prefs.getString(_qadhaStorageKey);
      if (rawQadha != null) {
        try {
          final qadhaMap = jsonDecode(rawQadha) as Map<String, dynamic>;
          await _dao.upsertQadhaUmri(QadhaUmriState.fromJson(qadhaMap));
        } catch (_) {}
      }

      await _prefs.setBool(_migratedKey, true);
    } catch (e) {
      debugPrint('Amal migration note: $e');
    }
  }

  Future<DailyAmalRecord> getDailyRecord(DateTime date) async {
    final dateKey = formatDateKey(date);

    // 1. Try SQLite
    if (_dao != null) {
      try {
        final record = await _dao.getRecord(dateKey);
        if (record != null) return record;
      } catch (_) {}
    }

    // 2. Fallback to SharedPreferences
    final rawJson = _prefs.getString('$_recordPrefix$dateKey');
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
        final fasting = FastingType.values.firstWhere(
          (e) => e.name == fastingStr,
          orElse: () => FastingType.none,
        );

        final parsed = DailyAmalRecord(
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
          fasting: fasting,
          gaveSadaqah: map['gaveSadaqah'] as bool? ?? false,
          helpedSomeone: map['helpedSomeone'] as bool? ?? false,
        );

        // Sync to SQLite
        if (_dao != null) {
          await _dao.upsertRecord(parsed);
        }
        return parsed;
      } catch (_) {}
    }

    return DailyAmalRecord.initial(dateKey);
  }

  Future<void> saveDailyRecord(DailyAmalRecord record) async {
    // 1. Save to SQLite
    if (_dao != null) {
      try {
        await _dao.upsertRecord(record);
      } catch (_) {}
    }

    // 2. Persist in SharedPreferences for seamless offline backup
    final farzSerialized = record.farzPrayers.map((k, v) => MapEntry(k, v.name));
    final payload = {
      'farz': farzSerialized,
      'rawatib': record.rawatib.toJson(),
      'nawafil': record.nawafil.toJson(),
      'quranAdhkar': record.quranAdhkar.toJson(),
      'fasting': record.fasting.name,
      'gaveSadaqah': record.gaveSadaqah,
      'helpedSomeone': record.helpedSomeone,
    };
    await _prefs.setString('$_recordPrefix${record.dateKey}', jsonEncode(payload));
  }

  Future<AmalWeeklyInsights> getWeeklyInsights(DateTime dateInWeek) async {
    // Find Monday of the current week
    final weekday = dateInWeek.weekday; // 1 = Monday, 7 = Sunday
    final weekStart = DateTime(
      dateInWeek.year,
      dateInWeek.month,
      dateInWeek.day - (weekday - 1),
    );
    final weekEnd = weekStart.add(const Duration(days: 6));

    final startKey = formatDateKey(weekStart);
    final endKey = formatDateKey(weekEnd);

    final existingRecords = _dao != null
        ? await _dao.getRecordsBetween(startKey, endKey)
        : <DailyAmalRecord>[];

    final recordMap = {for (final r in existingRecords) r.dateKey: r};

    // Construct full 7 days sequence
    final days = <DailyAmalRecord>[];
    var totalFarz = 0;
    var jamaatCount = 0;
    var aloneCount = 0;
    var qadhaCount = 0;
    var missedFarzCount = 0;
    var totalRawatib = 0;
    var totalQuranPages = 0;
    var totalFastingDays = 0;
    var totalSadaqahDays = 0;
    var scoreSum = 0;

    for (var i = 0; i < 7; i++) {
      final currentDay = weekStart.add(Duration(days: i));
      final key = formatDateKey(currentDay);
      final record = recordMap[key] ?? await getDailyRecord(currentDay);
      days.add(record);

      totalFarz += record.completedFarzCount;
      jamaatCount += record.jamaatCount;
      aloneCount += record.farzPrayers.values
          .where((s) => s == PrayerLogStatus.alone)
          .length;
      qadhaCount += record.farzPrayers.values
          .where((s) => s == PrayerLogStatus.qadha)
          .length;
      if (record.hasAnyActivity) {
        missedFarzCount += (5 - record.completedFarzCount).clamp(0, 5);
      }
      totalRawatib += record.rawatib.completedRakats;
      totalQuranPages += record.quranAdhkar.pagesReadToday;
      if (record.fasting != FastingType.none) totalFastingDays++;
      if (record.gaveSadaqah || record.helpedSomeone) totalSadaqahDays++;
      scoreSum += record.spiritualScore;
    }

    final currentStreak = _dao != null ? await _dao.calculateCurrentStreak() : 0;
    final bestStreak = _dao != null ? await _dao.calculateBestStreak() : currentStreak;

    return AmalWeeklyInsights(
      weekStart: weekStart,
      weekEnd: weekEnd,
      days: days,
      totalFarz: totalFarz,
      jamaatCount: jamaatCount,
      aloneCount: aloneCount,
      qadhaCount: qadhaCount,
      missedFarzCount: missedFarzCount,
      totalRawatibRakats: totalRawatib,
      totalQuranPages: totalQuranPages,
      totalFastingDays: totalFastingDays,
      totalSadaqahDays: totalSadaqahDays,
      averageScore: (scoreSum / 7).round(),
      currentStreak: currentStreak,
      bestStreak: bestStreak > currentStreak ? bestStreak : currentStreak,
    );
  }

  Future<AmalMonthlyInsights> getMonthlyInsights(int year, int month) async {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final existingRecords = _dao != null
        ? await _dao.getRecordsForMonth(year, month)
        : <DailyAmalRecord>[];

    final recordMap = {for (final r in existingRecords) r.dateKey: r};

    final days = <DailyAmalRecord>[];
    var totalFarz = 0;
    var jamaatCount = 0;
    var aloneCount = 0;
    var qadhaCount = 0;
    var missedFarz = 0;
    var totalRawatib = 0;
    var totalQuranPages = 0;
    var totalFastingDays = 0;
    var totalSadaqahDays = 0;
    var scoreSum = 0;
    var bestDayScore = 0;
    var activeDaysCount = 0;

    for (var d = 1; d <= daysInMonth; d++) {
      final currentDay = DateTime(year, month, d);
      final key = formatDateKey(currentDay);
      final record = recordMap[key] ?? await getDailyRecord(currentDay);
      days.add(record);

      final score = record.spiritualScore;
      scoreSum += score;
      if (score > bestDayScore) bestDayScore = score;
      if (score >= 20 || record.completedFarzCount >= 1) activeDaysCount++;

      totalFarz += record.completedFarzCount;
      jamaatCount += record.jamaatCount;
      aloneCount += record.farzPrayers.values
          .where((s) => s == PrayerLogStatus.alone)
          .length;
      qadhaCount += record.farzPrayers.values
          .where((s) => s == PrayerLogStatus.qadha)
          .length;
      if (record.hasAnyActivity) {
        missedFarz += (5 - record.completedFarzCount).clamp(0, 5);
      }
      totalRawatib += record.rawatib.completedRakats;
      totalQuranPages += record.quranAdhkar.pagesReadToday;
      if (record.fasting != FastingType.none) totalFastingDays++;
      if (record.gaveSadaqah || record.helpedSomeone) totalSadaqahDays++;
    }

    // Calculate previous month diff
    final prevMonthDate = DateTime(year, month - 1, 1);
    final prevMonthRecords = _dao != null
        ? await _dao.getRecordsForMonth(prevMonthDate.year, prevMonthDate.month)
        : <DailyAmalRecord>[];

    double monthOverMonthDiff = 0.0;
    if (prevMonthRecords.isNotEmpty) {
      final prevScoreSum = prevMonthRecords.fold<int>(0, (sum, r) => sum + r.spiritualScore);
      final prevAvg = prevScoreSum / prevMonthRecords.length;
      final currAvg = activeDaysCount > 0 ? scoreSum / activeDaysCount : 0.0;
      monthOverMonthDiff = currAvg - prevAvg;
    }

    final monthName = DateFormat('MMMM yyyy').format(DateTime(year, month));

    return AmalMonthlyInsights(
      year: year,
      month: month,
      monthName: monthName,
      days: days,
      totalFarz: totalFarz,
      jamaatCount: jamaatCount,
      aloneCount: aloneCount,
      qadhaCount: qadhaCount,
      missedFarzCount: missedFarz,
      totalRawatibRakats: totalRawatib,
      totalQuranPages: totalQuranPages,
      totalFastingDays: totalFastingDays,
      totalSadaqahDays: totalSadaqahDays,
      averageScore: activeDaysCount > 0 ? (scoreSum / activeDaysCount).round() : 0,
      bestDayScore: bestDayScore,
      activeDaysCount: activeDaysCount,
      monthOverMonthDiff: monthOverMonthDiff,
    );
  }

  Future<AmalYearlyInsights> getYearlyInsights(int year) async {
    await migrateFromSharedPreferencesIfNeeded();
    final yearlyRecords = _dao != null
        ? await _dao.getRecordsForYear(year)
        : <DailyAmalRecord>[];

    final monthlyTrends = <MonthlyScoreAggregate>[];
    var totalYearlyScoreSum = 0;
    var totalDaysRecorded = 0;
    var totalFarz = 0;
    var totalJamaat = 0;
    var totalAlone = 0;
    var totalDailyQadha = 0;
    var totalMissed = 0;
    var totalRawatib = 0;
    var totalQuranPages = 0;
    var totalFastingDays = 0;
    var totalSadaqahDays = 0;

    String bestMonthName = 'Ramadan';
    int bestMonthScore = -1;

    for (var m = 1; m <= 12; m++) {
      final monthPrefix = '${year.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-';
      final monthRecs = yearlyRecords.where((r) => r.dateKey.startsWith(monthPrefix)).toList();
      final monthNameShort = DateFormat('MMM').format(DateTime(year, m));

      var mScoreSum = 0;
      var mFarz = 0;
      var mQuran = 0;
      var mRawatib = 0;

      for (final r in monthRecs) {
        mScoreSum += r.spiritualScore;
        mFarz += r.completedFarzCount;
        mQuran += r.quranAdhkar.pagesReadToday;
        mRawatib += r.rawatib.completedRakats;
        totalJamaat += r.jamaatCount;
        totalAlone += r.farzPrayers.values
            .where((s) => s == PrayerLogStatus.alone)
            .length;
        totalDailyQadha += r.farzPrayers.values
            .where((s) => s == PrayerLogStatus.qadha)
            .length;
        if (r.hasAnyActivity) {
          totalMissed += (5 - r.completedFarzCount).clamp(0, 5);
        }
        if (r.fasting != FastingType.none) totalFastingDays++;
        if (r.gaveSadaqah || r.helpedSomeone) totalSadaqahDays++;
      }

      final mAvg = monthRecs.isNotEmpty ? (mScoreSum / monthRecs.length).round() : 0;
      monthlyTrends.add(
        MonthlyScoreAggregate(
          month: m,
          monthShort: monthNameShort,
          averageScore: mAvg,
          farzPrayed: mFarz,
          quranPages: mQuran,
          rawatibRakats: mRawatib,
        ),
      );

      totalYearlyScoreSum += mScoreSum;
      totalDaysRecorded += monthRecs.length;
      totalFarz += mFarz;
      totalQuranPages += mQuran;
      totalRawatib += mRawatib;

      if (mAvg > bestMonthScore && monthRecs.isNotEmpty) {
        bestMonthScore = mAvg;
        bestMonthName = DateFormat('MMMM').format(DateTime(year, m));
      }
    }

    final yearlyAvg = totalDaysRecorded > 0 ? (totalYearlyScoreSum / totalDaysRecorded).round() : 0;
    final longestStreak = _dao != null ? await _dao.calculateBestStreak() : 0;
    final qadhaState = await getQadhaUmri();

    return AmalYearlyInsights(
      year: year,
      monthlyTrends: monthlyTrends,
      yearlyAverageScore: yearlyAvg,
      totalFarz: totalFarz,
      totalJamaatCount: totalJamaat,
      totalAloneCount: totalAlone,
      totalDailyQadhaCount: totalDailyQadha,
      totalMissedFarzCount: totalMissed,
      totalRawatibRakats: totalRawatib,
      totalQuranPagesRead: totalQuranPages,
      totalQadhaUmriPrayedThisYear: qadhaState.totalPrayed,
      longestStreakDays: longestStreak,
      mostConsistentMonth: bestMonthName,
      totalFastingDays: totalFastingDays,
      totalSadaqahDays: totalSadaqahDays,
    );
  }

  Future<QadhaUmriState> getQadhaUmri() async {
    if (_dao != null) {
      try {
        final state = await _dao.getQadhaUmri();
        if (state != null) return state;
      } catch (_) {}
    }

    final raw = _prefs.getString(_qadhaStorageKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final parsed = QadhaUmriState.fromJson(map);
        if (_dao != null) {
          await _dao.upsertQadhaUmri(parsed);
        }
        return parsed;
      } catch (_) {}
    }

    return const QadhaUmriState();
  }

  Future<void> saveQadhaUmri(QadhaUmriState state) async {
    if (_dao != null) {
      try {
        await _dao.upsertQadhaUmri(state);
      } catch (_) {}
    }
    await _prefs.setString(_qadhaStorageKey, jsonEncode(state.toJson()));
  }
}
