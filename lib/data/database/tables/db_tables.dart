class DbTables {
  DbTables._();

  static const String quranTextCacheEntries = 'quran_text_cache_entries';
  static const String dailyAmalRecords = 'daily_amal_records';
  static const String qadhaUmri = 'qadha_umri';

  static const String createQuranTextCacheEntries = '''
    CREATE TABLE $quranTextCacheEntries (
      edition_id TEXT NOT NULL,
      fetch_type TEXT NOT NULL,
      fetch_number INTEGER NOT NULL,
      ayah_number INTEGER NOT NULL,
      ayah_text TEXT NOT NULL,
      PRIMARY KEY (edition_id, ayah_number)
    )
  ''';

  static const String createQuranTextCacheLookupIndex = '''
    CREATE INDEX idx_quran_text_cache_lookup
    ON $quranTextCacheEntries (edition_id, fetch_type, fetch_number)
  ''';

  static const String createDailyAmalRecords = '''
    CREATE TABLE $dailyAmalRecords (
      date TEXT PRIMARY KEY,
      fajr_status TEXT NOT NULL DEFAULT 'none',
      dhuhr_status TEXT NOT NULL DEFAULT 'none',
      asr_status TEXT NOT NULL DEFAULT 'none',
      maghrib_status TEXT NOT NULL DEFAULT 'none',
      isha_status TEXT NOT NULL DEFAULT 'none',
      completed_farz_count INTEGER NOT NULL DEFAULT 0,
      jamaat_count INTEGER NOT NULL DEFAULT 0,
      fajr_pre INTEGER NOT NULL DEFAULT 0,
      dhuhr_pre INTEGER NOT NULL DEFAULT 0,
      dhuhr_post INTEGER NOT NULL DEFAULT 0,
      maghrib_post INTEGER NOT NULL DEFAULT 0,
      isha_post INTEGER NOT NULL DEFAULT 0,
      rawatib_rakats INTEGER NOT NULL DEFAULT 0,
      tahajjud_rakats INTEGER NOT NULL DEFAULT 0,
      ishraq_duha_rakats INTEGER NOT NULL DEFAULT 0,
      witr_rakats INTEGER NOT NULL DEFAULT 0,
      tahiyyatul_wudu INTEGER NOT NULL DEFAULT 0,
      quran_pages INTEGER NOT NULL DEFAULT 0,
      morning_adhkar INTEGER NOT NULL DEFAULT 0,
      evening_adhkar INTEGER NOT NULL DEFAULT 0,
      surah_mulk INTEGER NOT NULL DEFAULT 0,
      surah_kahf INTEGER NOT NULL DEFAULT 0,
      fasting_type TEXT NOT NULL DEFAULT 'none',
      gave_sadaqah INTEGER NOT NULL DEFAULT 0,
      helped_someone INTEGER NOT NULL DEFAULT 0,
      spiritual_score INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL
    )
  ''';

  static const String createAmalDateIndex = '''
    CREATE INDEX idx_daily_amal_date ON $dailyAmalRecords (date)
  ''';

  static const String createQadhaUmri = '''
    CREATE TABLE $qadhaUmri (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      fajr INTEGER NOT NULL DEFAULT 0,
      dhuhr INTEGER NOT NULL DEFAULT 0,
      asr INTEGER NOT NULL DEFAULT 0,
      maghrib INTEGER NOT NULL DEFAULT 0,
      isha INTEGER NOT NULL DEFAULT 0,
      witr INTEGER NOT NULL DEFAULT 0,
      total_prayed INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL
    )
  ''';

  static const List<String> allCreateStatements = [
    createQuranTextCacheEntries,
    createQuranTextCacheLookupIndex,
    createDailyAmalRecords,
    createAmalDateIndex,
    createQadhaUmri,
  ];
}
