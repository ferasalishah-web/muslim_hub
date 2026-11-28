import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/database/app_database.dart';
import 'package:muslim_hub/data/database/daos/amal_dao.dart';
import 'package:muslim_hub/data/database/tables/db_tables.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseFactory dbFactory;

  setUpAll(() {
    sqfliteFfiInit();
    dbFactory = databaseFactoryFfi;
  });

  group('AmalDao SQLite Tests', () {
    late AppDatabase db;
    late AmalDao dao;

    setUp(() async {
      db = await AppDatabase.open(
        path: inMemoryDatabasePath,
        factory: dbFactory,
      );
      dao = AmalDao(db.database);
    });

    tearDown(() async {
      await db.close();
    });

    test('creates daily_amal_records and qadha_umri tables on database open', () async {
      final tables = await db.database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
      );
      final tableNames = tables.map((t) => t['name'] as String).toSet();

      expect(tableNames, contains(DbTables.dailyAmalRecords));
      expect(tableNames, contains(DbTables.qadhaUmri));
    });

    test('upserts and retrieves a DailyAmalRecord faithfully', () async {
      final initial = DailyAmalRecord(
        dateKey: '2026-11-09',
        farzPrayers: {
          'Fajr': PrayerLogStatus.jamaat,
          'Dhuhr': PrayerLogStatus.alone,
          'Asr': PrayerLogStatus.qadha,
          'Maghrib': PrayerLogStatus.none,
          'Isha': PrayerLogStatus.none,
        },
        rawatib: const SunanRawatibState(fajrPre: true, dhuhrPost: true),
        nawafil: const NawafilState(tahajjudRakats: 8, witrRakats: 3),
        quranAdhkar: const QuranAdhkarState(pagesReadToday: 5, morningAdhkar: true),
        fasting: FastingType.sunnahMonThu,
        gaveSadaqah: true,
        helpedSomeone: true,
      );

      await dao.upsertRecord(initial);

      final retrieved = await dao.getRecord('2026-11-09');
      expect(retrieved, isNotNull);
      expect(retrieved!.dateKey, '2026-11-09');
      expect(retrieved.farzPrayers['Fajr'], PrayerLogStatus.jamaat);
      expect(retrieved.farzPrayers['Dhuhr'], PrayerLogStatus.alone);
      expect(retrieved.farzPrayers['Asr'], PrayerLogStatus.qadha);
      expect(retrieved.rawatib.fajrPre, isTrue);
      expect(retrieved.rawatib.dhuhrPost, isTrue);
      expect(retrieved.nawafil.tahajjudRakats, 8);
      expect(retrieved.nawafil.witrRakats, 3);
      expect(retrieved.quranAdhkar.pagesReadToday, 5);
      expect(retrieved.quranAdhkar.morningAdhkar, isTrue);
      expect(retrieved.fasting, FastingType.sunnahMonThu);
      expect(retrieved.gaveSadaqah, isTrue);
      expect(retrieved.helpedSomeone, isTrue);
    });

    test('upserts and retrieves QadhaUmriState with single row invariant', () async {
      const qadha = QadhaUmriState(
        fajr: 10,
        dhuhr: 8,
        asr: 6,
        maghrib: 4,
        isha: 2,
        witr: 1,
        totalPrayed: 35,
      );

      await dao.upsertQadhaUmri(qadha);

      final retrieved = await dao.getQadhaUmri();
      expect(retrieved, isNotNull);
      expect(retrieved!.fajr, 10);
      expect(retrieved.dhuhr, 8);
      expect(retrieved.asr, 6);
      expect(retrieved.maghrib, 4);
      expect(retrieved.isha, 2);
      expect(retrieved.witr, 1);
      expect(retrieved.totalPrayed, 35);
    });

    test('calculates active streaks accurately', () async {
      // 3 consecutive active days
      final d1 = DailyAmalRecord(
        dateKey: '2026-11-07',
        farzPrayers: {'Fajr': PrayerLogStatus.alone},
        rawatib: const SunanRawatibState(),
        nawafil: const NawafilState(),
        quranAdhkar: const QuranAdhkarState(),
      );
      final d2 = DailyAmalRecord(
        dateKey: '2026-11-08',
        farzPrayers: {'Fajr': PrayerLogStatus.jamaat},
        rawatib: const SunanRawatibState(),
        nawafil: const NawafilState(),
        quranAdhkar: const QuranAdhkarState(),
      );
      final d3 = DailyAmalRecord(
        dateKey: '2026-11-09',
        farzPrayers: {'Fajr': PrayerLogStatus.jamaat},
        rawatib: const SunanRawatibState(),
        nawafil: const NawafilState(),
        quranAdhkar: const QuranAdhkarState(),
      );

      await dao.upsertBatch([d1, d2, d3]);

      final streak = await dao.calculateCurrentStreak(
        referenceDate: DateTime(2026, 11, 9),
      );
      expect(streak, 3);

      final bestStreak = await dao.calculateBestStreak();
      expect(bestStreak, 3);
    });
  });
}

