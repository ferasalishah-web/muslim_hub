import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/database/app_database.dart';
import 'package:muslim_hub/data/database/daos/amal_dao.dart';
import 'package:muslim_hub/data/repositories/amal_repository.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseFactory dbFactory;

  setUpAll(() {
    sqfliteFfiInit();
    dbFactory = databaseFactoryFfi;
  });

  group('AmalRepository Aggregations & Migration Tests', () {
    late AppDatabase db;
    late AmalDao dao;
    late SharedPreferences prefs;
    late AmalRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'amal_record_v2_2026-11-01': jsonEncode({
          'farz': {'Fajr': 'jamaat', 'Dhuhr': 'alone'},
          'rawatib': {'fajrPre': true},
          'nawafil': {},
          'quranAdhkar': {'pagesReadToday': 10},
          'fasting': 'none',
          'gaveSadaqah': true,
          'helpedSomeone': false,
        }),
        'amal_qadha_umri_v2': jsonEncode({
          'fajr': 5,
          'dhuhr': 5,
          'asr': 5,
          'maghrib': 5,
          'isha': 5,
          'witr': 5,
          'totalPrayed': 50,
        }),
      });
      prefs = await SharedPreferences.getInstance();

      db = await AppDatabase.open(
        path: inMemoryDatabasePath,
        factory: dbFactory,
      );
      dao = AmalDao(db.database);
      repo = AmalRepository(dao: dao, prefs: prefs);
    });

    tearDown(() async {
      await db.close();
    });

    test('auto-migrates legacy records from SharedPreferences into SQLite', () async {
      await repo.migrateFromSharedPreferencesIfNeeded();

      final record = await dao.getRecord('2026-11-01');
      expect(record, isNotNull);
      expect(record!.farzPrayers['Fajr'], PrayerLogStatus.jamaat);
      expect(record.quranAdhkar.pagesReadToday, 10);
      expect(record.gaveSadaqah, isTrue);

      final qadha = await dao.getQadhaUmri();
      expect(qadha, isNotNull);
      expect(qadha!.totalPrayed, 50);
      expect(prefs.getBool('KEY_AMAL_SQLITE_MIGRATED_V3'), isTrue);
    });

    test('calculates Weekly Insights with correct prayer totals and rates', () async {
      // Seed a day with prayers
      final record = DailyAmalRecord(
        dateKey: '2026-11-09',
        farzPrayers: {
          'Fajr': PrayerLogStatus.jamaat,
          'Dhuhr': PrayerLogStatus.jamaat,
          'Asr': PrayerLogStatus.alone,
          'Maghrib': PrayerLogStatus.alone,
          'Isha': PrayerLogStatus.qadha,
        },
        rawatib: const SunanRawatibState(fajrPre: true, dhuhrPost: true),
        nawafil: const NawafilState(tahajjudRakats: 4),
        quranAdhkar: const QuranAdhkarState(pagesReadToday: 6),
        fasting: FastingType.sunnahMonThu,
        gaveSadaqah: true,
      );
      await repo.saveDailyRecord(record);

      final weekly = await repo.getWeeklyInsights(DateTime(2026, 11, 9));
      expect(weekly.days.length, 7);
      expect(weekly.totalFarz, 5);
      expect(weekly.jamaatCount, 2);
      expect(weekly.aloneCount, 2);
      expect(weekly.qadhaCount, 1);
      expect(weekly.totalRawatibRakats, 4);
      expect(weekly.totalQuranPages, 6);
      expect(weekly.totalFastingDays, 1);
      expect(weekly.totalSadaqahDays, 1);
      expect(weekly.farzPunctualityRate, closeTo(5 / 35.0, 0.01));
    });

    test('calculates Monthly Insights with heatmap days and habit breakdowns', () async {
      // November includes migrated legacy record 2026-11-01 (Fajr: jamaat, Dhuhr: alone -> 3 missed)
      final novMonthly = await repo.getMonthlyInsights(2026, 11);
      expect(novMonthly.year, 2026);
      expect(novMonthly.month, 11);
      expect(novMonthly.daysInMonth, 30);
      expect(novMonthly.days.length, 30);
      expect(novMonthly.jamaatCount, 1);
      expect(novMonthly.aloneCount, 1);
      expect(novMonthly.missedFarzCount, 3);

      // Clean month (October 2026) with 1 active day (5/5 logged prayers)
      final record = DailyAmalRecord(
        dateKey: '2026-10-27',
        farzPrayers: {
          'Fajr': PrayerLogStatus.jamaat,
          'Dhuhr': PrayerLogStatus.jamaat,
          'Asr': PrayerLogStatus.jamaat,
          'Maghrib': PrayerLogStatus.jamaat,
          'Isha': PrayerLogStatus.alone,
        },
        rawatib: const SunanRawatibState(
          fajrPre: true,
          dhuhrPre: true,
          dhuhrPost: true,
          maghribPost: true,
          ishaPost: true,
        ),
        nawafil: const NawafilState(),
        quranAdhkar: const QuranAdhkarState(pagesReadToday: 3),
        gaveSadaqah: true,
        helpedSomeone: true,
      );
      await repo.saveDailyRecord(record);

      final monthly = await repo.getMonthlyInsights(2026, 10);
      expect(monthly.daysInMonth, 31);
      expect(monthly.days.length, 31);
      expect(monthly.jamaatCount, 4);
      expect(monthly.aloneCount, 1);
      expect(monthly.qadhaCount, 0);
      // Unlogged pre-install & future days must NOT be counted as missed (150/145 bug)
      expect(monthly.missedFarzCount, 0);
      expect(monthly.averageScore, closeTo(record.spiritualScore, 0.01));

      // Adding a partial active day (3 prayed, 2 unlogged) adds only 2 missed prayers
      await repo.saveDailyRecord(
        DailyAmalRecord(
          dateKey: '2026-10-26',
          farzPrayers: {
            'Fajr': PrayerLogStatus.alone,
            'Dhuhr': PrayerLogStatus.qadha,
            'Asr': PrayerLogStatus.jamaat,
          },
          rawatib: const SunanRawatibState(),
          nawafil: const NawafilState(),
          quranAdhkar: const QuranAdhkarState(),
        ),
      );
      final updatedMonthly = await repo.getMonthlyInsights(2026, 10);
      expect(updatedMonthly.missedFarzCount, 2);
      expect(updatedMonthly.qadhaCount, 1);
    });

    test('calculates Yearly Insights with 12 monthly trends and prayer breakdowns', () async {
      await repo.saveDailyRecord(
        DailyAmalRecord(
          dateKey: '2026-11-27',
          farzPrayers: {
            'Fajr': PrayerLogStatus.jamaat,
            'Dhuhr': PrayerLogStatus.alone,
            'Asr': PrayerLogStatus.qadha,
          },
          rawatib: const SunanRawatibState(),
          nawafil: const NawafilState(),
          quranAdhkar: const QuranAdhkarState(),
        ),
      );

      // Totals include migrated 2026-11-01 (1 jamaat, 1 alone, 3 missed)
      // plus 2026-11-27 (1 jamaat, 1 alone, 1 qadha, 2 missed).
      final yearly = await repo.getYearlyInsights(2026);
      expect(yearly.year, 2026);
      expect(yearly.monthlyTrends.length, 12);
      expect(yearly.monthlyTrends[0].monthShort, 'Jan');
      expect(yearly.monthlyTrends[10].monthShort, 'Nov');
      expect(yearly.monthlyTrends[11].monthShort, 'Dec');
      expect(yearly.totalJamaatCount, 2);
      expect(yearly.totalAloneCount, 2);
      expect(yearly.totalDailyQadhaCount, 1);
      expect(yearly.totalMissedFarzCount, 5);
    });
  });
}

