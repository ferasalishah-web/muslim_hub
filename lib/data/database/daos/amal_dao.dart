import 'package:muslim_hub/data/database/tables/db_tables.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:sqflite/sqflite.dart';

class AmalDao {
  final Database _db;

  AmalDao(this._db);

  static Map<String, dynamic> toRow(DailyAmalRecord record) {
    return {
      'date': record.dateKey,
      'fajr_status': record.farzPrayers['Fajr']?.name ?? 'none',
      'dhuhr_status': record.farzPrayers['Dhuhr']?.name ?? 'none',
      'asr_status': record.farzPrayers['Asr']?.name ?? 'none',
      'maghrib_status': record.farzPrayers['Maghrib']?.name ?? 'none',
      'isha_status': record.farzPrayers['Isha']?.name ?? 'none',
      'completed_farz_count': record.completedFarzCount,
      'jamaat_count': record.jamaatCount,
      'fajr_pre': record.rawatib.fajrPre ? 1 : 0,
      'dhuhr_pre': record.rawatib.dhuhrPre ? 1 : 0,
      'dhuhr_post': record.rawatib.dhuhrPost ? 1 : 0,
      'maghrib_post': record.rawatib.maghribPost ? 1 : 0,
      'isha_post': record.rawatib.ishaPost ? 1 : 0,
      'rawatib_rakats': record.rawatib.completedRakats,
      'tahajjud_rakats': record.nawafil.tahajjudRakats,
      'ishraq_duha_rakats': record.nawafil.ishraqDuhaRakats,
      'witr_rakats': record.nawafil.witrRakats,
      'tahiyyatul_wudu': record.nawafil.tahiyyatulWudu ? 1 : 0,
      'quran_pages': record.quranAdhkar.pagesReadToday,
      'morning_adhkar': record.quranAdhkar.morningAdhkar ? 1 : 0,
      'evening_adhkar': record.quranAdhkar.eveningAdhkar ? 1 : 0,
      'surah_mulk': record.quranAdhkar.surahMulk ? 1 : 0,
      'surah_kahf': record.quranAdhkar.surahKahf ? 1 : 0,
      'fasting_type': record.fasting.name,
      'gave_sadaqah': record.gaveSadaqah ? 1 : 0,
      'helped_someone': record.helpedSomeone ? 1 : 0,
      'spiritual_score': record.spiritualScore,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static DailyAmalRecord fromRow(Map<String, dynamic> row) {
    final dateKey = row['date'] as String;

    final farzMap = <String, PrayerLogStatus>{
      'Fajr': _parsePrayerStatus(row['fajr_status']),
      'Dhuhr': _parsePrayerStatus(row['dhuhr_status']),
      'Asr': _parsePrayerStatus(row['asr_status']),
      'Maghrib': _parsePrayerStatus(row['maghrib_status']),
      'Isha': _parsePrayerStatus(row['isha_status']),
    };

    final rawatib = SunanRawatibState(
      fajrPre: (row['fajr_pre'] as int? ?? 0) == 1,
      dhuhrPre: (row['dhuhr_pre'] as int? ?? 0) == 1,
      dhuhrPost: (row['dhuhr_post'] as int? ?? 0) == 1,
      maghribPost: (row['maghrib_post'] as int? ?? 0) == 1,
      ishaPost: (row['isha_post'] as int? ?? 0) == 1,
    );

    final nawafil = NawafilState(
      tahajjudRakats: row['tahajjud_rakats'] as int? ?? 0,
      ishraqDuhaRakats: row['ishraq_duha_rakats'] as int? ?? 0,
      witrRakats: row['witr_rakats'] as int? ?? 0,
      tahiyyatulWudu: (row['tahiyyatul_wudu'] as int? ?? 0) == 1,
    );

    final quranAdhkar = QuranAdhkarState(
      pagesReadToday: row['quran_pages'] as int? ?? 0,
      morningAdhkar: (row['morning_adhkar'] as int? ?? 0) == 1,
      eveningAdhkar: (row['evening_adhkar'] as int? ?? 0) == 1,
      surahMulk: (row['surah_mulk'] as int? ?? 0) == 1,
      surahKahf: (row['surah_kahf'] as int? ?? 0) == 1,
    );

    final fastingStr = row['fasting_type'] as String? ?? 'none';
    final fasting = FastingType.values.firstWhere(
      (e) => e.name == fastingStr,
      orElse: () => FastingType.none,
    );

    return DailyAmalRecord(
      dateKey: dateKey,
      farzPrayers: farzMap,
      rawatib: rawatib,
      nawafil: nawafil,
      quranAdhkar: quranAdhkar,
      fasting: fasting,
      gaveSadaqah: (row['gave_sadaqah'] as int? ?? 0) == 1,
      helpedSomeone: (row['helped_someone'] as int? ?? 0) == 1,
    );
  }

  static PrayerLogStatus _parsePrayerStatus(dynamic value) {
    if (value is! String) return PrayerLogStatus.none;
    return PrayerLogStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PrayerLogStatus.none,
    );
  }

  Future<void> upsertRecord(DailyAmalRecord record) async {
    await _db.insert(
      DbTables.dailyAmalRecords,
      toRow(record),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertBatch(List<DailyAmalRecord> records) async {
    final batch = _db.batch();
    for (final record in records) {
      batch.insert(
        DbTables.dailyAmalRecords,
        toRow(record),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<DailyAmalRecord?> getRecord(String dateKey) async {
    final rows = await _db.query(
      DbTables.dailyAmalRecords,
      where: 'date = ?',
      whereArgs: [dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return fromRow(rows.first);
  }

  Future<List<DailyAmalRecord>> getRecordsBetween(
    String startDateKey,
    String endDateKey,
  ) async {
    final rows = await _db.query(
      DbTables.dailyAmalRecords,
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDateKey, endDateKey],
      orderBy: 'date ASC',
    );
    return rows.map(fromRow).toList();
  }

  Future<List<DailyAmalRecord>> getRecordsForMonth(
    int year,
    int month,
  ) async {
    final prefix = '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}%';
    final rows = await _db.query(
      DbTables.dailyAmalRecords,
      where: 'date LIKE ?',
      whereArgs: [prefix],
      orderBy: 'date ASC',
    );
    return rows.map(fromRow).toList();
  }

  Future<List<DailyAmalRecord>> getRecordsForYear(int year) async {
    final prefix = '${year.toString().padLeft(4, '0')}-%';
    final rows = await _db.query(
      DbTables.dailyAmalRecords,
      where: 'date LIKE ?',
      whereArgs: [prefix],
      orderBy: 'date ASC',
    );
    return rows.map(fromRow).toList();
  }

  Future<QadhaUmriState?> getQadhaUmri() async {
    final rows = await _db.query(
      DbTables.qadhaUmri,
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return QadhaUmriState(
      fajr: r['fajr'] as int? ?? 0,
      dhuhr: r['dhuhr'] as int? ?? 0,
      asr: r['asr'] as int? ?? 0,
      maghrib: r['maghrib'] as int? ?? 0,
      isha: r['isha'] as int? ?? 0,
      witr: r['witr'] as int? ?? 0,
      totalPrayed: r['total_prayed'] as int? ?? 0,
    );
  }

  Future<void> upsertQadhaUmri(QadhaUmriState state) async {
    await _db.insert(
      DbTables.qadhaUmri,
      {
        'id': 1,
        'fajr': state.fajr,
        'dhuhr': state.dhuhr,
        'asr': state.asr,
        'maghrib': state.maghrib,
        'isha': state.isha,
        'witr': state.witr,
        'total_prayed': state.totalPrayed,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> calculateCurrentStreak({DateTime? referenceDate}) async {
    final ref = referenceDate ?? DateTime.now();
    var streak = 0;
    var checkDate = ref;

    final todayKey = _dateKey(checkDate);
    final todayRecord = await getRecord(todayKey);

    if (todayRecord != null && _isDayActive(todayRecord)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    } else {
      final yesterdayKey = _dateKey(checkDate.subtract(const Duration(days: 1)));
      final yesterdayRecord = await getRecord(yesterdayKey);
      if (yesterdayRecord == null || !_isDayActive(yesterdayRecord)) {
        return 0;
      }
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 2));
    }

    while (true) {
      final key = _dateKey(checkDate);
      final record = await getRecord(key);
      if (record != null && _isDayActive(record)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  Future<int> calculateBestStreak() async {
    final rows = await _db.query(
      DbTables.dailyAmalRecords,
      columns: ['date', 'completed_farz_count', 'spiritual_score'],
      orderBy: 'date ASC',
    );
    if (rows.isEmpty) return 0;

    int maxStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;

    for (final r in rows) {
      final dateStr = r['date'] as String;
      final completed = r['completed_farz_count'] as int? ?? 0;
      final score = r['spiritual_score'] as int? ?? 0;
      final isActive = completed >= 1 || score >= 20;

      if (!isActive) {
        currentStreak = 0;
        lastDate = null;
        continue;
      }

      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;

      if (lastDate == null) {
        currentStreak = 1;
      } else {
        final diff = date.difference(lastDate).inDays;
        if (diff == 1) {
          currentStreak++;
        } else if (diff > 1) {
          currentStreak = 1;
        }
      }
      lastDate = date;
      if (currentStreak > maxStreak) {
        maxStreak = currentStreak;
      }
    }

    return maxStreak;
  }

  static bool _isDayActive(DailyAmalRecord record) {
    return record.completedFarzCount >= 1 || record.spiritualScore >= 20;
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
