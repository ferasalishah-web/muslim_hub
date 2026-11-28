import 'package:flutter/services.dart';

enum PrayerLogStatus {
  none,
  jamaat,
  alone,
  qadha,
}

enum FastingType {
  none,
  sunnahMonThu,
  ayyamAlBeed,
  ramadan,
  qadha,
  voluntary,
}

class SunanRawatibState {
  final bool fajrPre; // 2 rakats
  final bool dhuhrPre; // 4 rakats
  final bool dhuhrPost; // 2 rakats
  final bool maghribPost; // 2 rakats
  final bool ishaPost; // 2 rakats

  const SunanRawatibState({
    this.fajrPre = false,
    this.dhuhrPre = false,
    this.dhuhrPost = false,
    this.maghribPost = false,
    this.ishaPost = false,
  });

  int get completedRakats {
    int count = 0;
    if (fajrPre) count += 2;
    if (dhuhrPre) count += 4;
    if (dhuhrPost) count += 2;
    if (maghribPost) count += 2;
    if (ishaPost) count += 2;
    return count;
  }

  int get completedSets {
    int sets = 0;
    if (fajrPre) sets++;
    if (dhuhrPre) sets++;
    if (dhuhrPost) sets++;
    if (maghribPost) sets++;
    if (ishaPost) sets++;
    return sets;
  }

  SunanRawatibState copyWith({
    bool? fajrPre,
    bool? dhuhrPre,
    bool? dhuhrPost,
    bool? maghribPost,
    bool? ishaPost,
  }) {
    return SunanRawatibState(
      fajrPre: fajrPre ?? this.fajrPre,
      dhuhrPre: dhuhrPre ?? this.dhuhrPre,
      dhuhrPost: dhuhrPost ?? this.dhuhrPost,
      maghribPost: maghribPost ?? this.maghribPost,
      ishaPost: ishaPost ?? this.ishaPost,
    );
  }

  Map<String, dynamic> toJson() => {
        'fajrPre': fajrPre,
        'dhuhrPre': dhuhrPre,
        'dhuhrPost': dhuhrPost,
        'maghribPost': maghribPost,
        'ishaPost': ishaPost,
      };

  factory SunanRawatibState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const SunanRawatibState();
    return SunanRawatibState(
      fajrPre: json['fajrPre'] as bool? ?? false,
      dhuhrPre: json['dhuhrPre'] as bool? ?? false,
      dhuhrPost: json['dhuhrPost'] as bool? ?? false,
      maghribPost: json['maghribPost'] as bool? ?? false,
      ishaPost: json['ishaPost'] as bool? ?? false,
    );
  }
}

class NawafilState {
  final int tahajjudRakats;
  final int ishraqDuhaRakats;
  final int witrRakats;
  final bool tahiyyatulWudu;

  const NawafilState({
    this.tahajjudRakats = 0,
    this.ishraqDuhaRakats = 0,
    this.witrRakats = 0,
    this.tahiyyatulWudu = false,
  });

  bool get hasPerformedNawafil =>
      tahajjudRakats > 0 || ishraqDuhaRakats > 0 || witrRakats > 0 || tahiyyatulWudu;

  NawafilState copyWith({
    int? tahajjudRakats,
    int? ishraqDuhaRakats,
    int? witrRakats,
    bool? tahiyyatulWudu,
  }) {
    return NawafilState(
      tahajjudRakats: tahajjudRakats ?? this.tahajjudRakats,
      ishraqDuhaRakats: ishraqDuhaRakats ?? this.ishraqDuhaRakats,
      witrRakats: witrRakats ?? this.witrRakats,
      tahiyyatulWudu: tahiyyatulWudu ?? this.tahiyyatulWudu,
    );
  }

  Map<String, dynamic> toJson() => {
        'tahajjudRakats': tahajjudRakats,
        'ishraqDuhaRakats': ishraqDuhaRakats,
        'witrRakats': witrRakats,
        'tahiyyatulWudu': tahiyyatulWudu,
      };

  factory NawafilState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const NawafilState();
    return NawafilState(
      tahajjudRakats: json['tahajjudRakats'] as int? ?? 0,
      ishraqDuhaRakats: json['ishraqDuhaRakats'] as int? ?? 0,
      witrRakats: json['witrRakats'] as int? ?? 0,
      tahiyyatulWudu: json['tahiyyatulWudu'] as bool? ?? false,
    );
  }
}

class QuranAdhkarState {
  final int pagesReadToday;
  final bool morningAdhkar;
  final bool eveningAdhkar;
  final bool surahMulk;
  final bool surahKahf;

  const QuranAdhkarState({
    this.pagesReadToday = 0,
    this.morningAdhkar = false,
    this.eveningAdhkar = false,
    this.surahMulk = false,
    this.surahKahf = false,
  });

  QuranAdhkarState copyWith({
    int? pagesReadToday,
    bool? morningAdhkar,
    bool? eveningAdhkar,
    bool? surahMulk,
    bool? surahKahf,
  }) {
    return QuranAdhkarState(
      pagesReadToday: pagesReadToday ?? this.pagesReadToday,
      morningAdhkar: morningAdhkar ?? this.morningAdhkar,
      eveningAdhkar: eveningAdhkar ?? this.eveningAdhkar,
      surahMulk: surahMulk ?? this.surahMulk,
      surahKahf: surahKahf ?? this.surahKahf,
    );
  }

  Map<String, dynamic> toJson() => {
        'pagesReadToday': pagesReadToday,
        'morningAdhkar': morningAdhkar,
        'eveningAdhkar': eveningAdhkar,
        'surahMulk': surahMulk,
        'surahKahf': surahKahf,
      };

  factory QuranAdhkarState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const QuranAdhkarState();
    return QuranAdhkarState(
      pagesReadToday: json['pagesReadToday'] as int? ?? 0,
      morningAdhkar: json['morningAdhkar'] as bool? ?? false,
      eveningAdhkar: json['eveningAdhkar'] as bool? ?? false,
      surahMulk: json['surahMulk'] as bool? ?? false,
      surahKahf: json['surahKahf'] as bool? ?? false,
    );
  }
}

class QadhaUmriState {
  final int fajr;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;
  final int witr;
  final int totalPrayed;

  const QadhaUmriState({
    this.fajr = 0,
    this.dhuhr = 0,
    this.asr = 0,
    this.maghrib = 0,
    this.isha = 0,
    this.witr = 0,
    this.totalPrayed = 0,
  });

  int get totalRemaining => fajr + dhuhr + asr + maghrib + isha + witr;

  QadhaUmriState copyWith({
    int? fajr,
    int? dhuhr,
    int? asr,
    int? maghrib,
    int? isha,
    int? witr,
    int? totalPrayed,
  }) {
    return QadhaUmriState(
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
      witr: witr ?? this.witr,
      totalPrayed: totalPrayed ?? this.totalPrayed,
    );
  }

  Map<String, dynamic> toJson() => {
        'fajr': fajr,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
        'witr': witr,
        'totalPrayed': totalPrayed,
      };

  factory QadhaUmriState.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const QadhaUmriState();
    return QadhaUmriState(
      fajr: json['fajr'] as int? ?? 0,
      dhuhr: json['dhuhr'] as int? ?? 0,
      asr: json['asr'] as int? ?? 0,
      maghrib: json['maghrib'] as int? ?? 0,
      isha: json['isha'] as int? ?? 0,
      witr: json['witr'] as int? ?? 0,
      totalPrayed: json['totalPrayed'] as int? ?? 0,
    );
  }
}

class DailyAmalRecord {
  final String dateKey; // YYYY-MM-DD
  final Map<String, PrayerLogStatus> farzPrayers;
  final SunanRawatibState rawatib;
  final NawafilState nawafil;
  final QuranAdhkarState quranAdhkar;
  final FastingType fasting;
  final bool gaveSadaqah;
  final bool helpedSomeone;

  const DailyAmalRecord({
    required this.dateKey,
    required this.farzPrayers,
    required this.rawatib,
    required this.nawafil,
    required this.quranAdhkar,
    this.fasting = FastingType.none,
    this.gaveSadaqah = false,
    this.helpedSomeone = false,
  });

  int get completedFarzCount =>
      farzPrayers.values.where((s) => s != PrayerLogStatus.none).length;

  int get jamaatCount =>
      farzPrayers.values.where((s) => s == PrayerLogStatus.jamaat).length;

  bool get hasAnyActivity =>
      completedFarzCount > 0 ||
      rawatib.completedRakats > 0 ||
      nawafil.hasPerformedNawafil ||
      quranAdhkar.pagesReadToday > 0 ||
      quranAdhkar.morningAdhkar ||
      quranAdhkar.eveningAdhkar ||
      quranAdhkar.surahMulk ||
      quranAdhkar.surahKahf ||
      fasting != FastingType.none ||
      gaveSadaqah ||
      helpedSomeone;

  /// Calculates a comprehensive Spiritual Fulfillment Score (0 - 100%)
  int get spiritualScore {
    int score = 0;

    // Farz: 10 points each (max 50)
    for (final status in farzPrayers.values) {
      if (status == PrayerLogStatus.jamaat) {
        score += 10;
      } else if (status == PrayerLogStatus.alone) {
        score += 8;
      } else if (status == PrayerLogStatus.qadha) {
        score += 4;
      }
    }

    // Sunan Rawatib: 15 points (proportional to 12 rakats)
    score += ((rawatib.completedRakats / 12) * 15).round();

    // Nawafil: up to 15 points
    if (nawafil.tahajjudRakats > 0) score += 6;
    if (nawafil.ishraqDuhaRakats > 0) score += 4;
    if (nawafil.witrRakats > 0) score += 3;
    if (nawafil.tahiyyatulWudu) score += 2;

    // Quran & Adhkar: up to 15 points
    if (quranAdhkar.pagesReadToday > 0) score += 5;
    if (quranAdhkar.morningAdhkar) score += 4;
    if (quranAdhkar.eveningAdhkar) score += 4;
    if (quranAdhkar.surahMulk) score += 2;

    // Fasting & Charity: up to 5 points
    if (fasting != FastingType.none) score += 3;
    if (gaveSadaqah || helpedSomeone) score += 2;

    return score.clamp(0, 100);
  }

  factory DailyAmalRecord.initial(String dateKey) {
    return DailyAmalRecord(
      dateKey: dateKey,
      farzPrayers: {
        'Fajr': PrayerLogStatus.none,
        'Dhuhr': PrayerLogStatus.none,
        'Asr': PrayerLogStatus.none,
        'Maghrib': PrayerLogStatus.none,
        'Isha': PrayerLogStatus.none,
      },
      rawatib: const SunanRawatibState(),
      nawafil: const NawafilState(),
      quranAdhkar: const QuranAdhkarState(),
    );
  }

  DailyAmalRecord copyWith({
    String? dateKey,
    Map<String, PrayerLogStatus>? farzPrayers,
    SunanRawatibState? rawatib,
    NawafilState? nawafil,
    QuranAdhkarState? quranAdhkar,
    FastingType? fasting,
    bool? gaveSadaqah,
    bool? helpedSomeone,
  }) {
    return DailyAmalRecord(
      dateKey: dateKey ?? this.dateKey,
      farzPrayers: farzPrayers ?? this.farzPrayers,
      rawatib: rawatib ?? this.rawatib,
      nawafil: nawafil ?? this.nawafil,
      quranAdhkar: quranAdhkar ?? this.quranAdhkar,
      fasting: fasting ?? this.fasting,
      gaveSadaqah: gaveSadaqah ?? this.gaveSadaqah,
      helpedSomeone: helpedSomeone ?? this.helpedSomeone,
    );
  }
}

abstract final class AmalLogics {
  static const List<String> prayerNames = [
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  static const Map<String, String> prayerArabicNames = {
    'Fajr': 'الفجر',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };

  static void onActionTap() {
    HapticFeedback.lightImpact();
  }

  static void onMajorMilestone() {
    HapticFeedback.heavyImpact();
  }
}
