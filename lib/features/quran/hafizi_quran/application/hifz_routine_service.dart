import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';

const String _hifzRoutinePrefsKey = 'hifz_routine_state_v1';

String _dateKeyFor(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Represents one of the 7 classical Manzil divisions (*Fami bi-Shawq*)
/// mapped accurately to pages in the 548-page 16-Line Hafizi Mushaf.
@immutable
class ManzilSection {
  const ManzilSection({
    required this.dayNumber,
    required this.startPage,
    required this.endPage,
    required this.startSurah,
    required this.endSurah,
    required this.labelEn,
    required this.labelUr,
  });

  final int dayNumber;
  final int startPage;
  final int endPage;
  final int startSurah;
  final int endSurah;
  final String labelEn;
  final String labelUr;

  static const List<ManzilSection> classicalSeven = [
    ManzilSection(
      dayNumber: 1,
      startPage: 1,
      endPage: 95,
      startSurah: 1,
      endSurah: 4,
      labelEn: 'Al-Faatiha → An-Nisaa',
      labelUr: 'الفاتحہ تا النساء',
    ),
    ManzilSection(
      dayNumber: 2,
      startPage: 96,
      endPage: 186,
      startSurah: 5,
      endSurah: 9,
      labelEn: 'Al-Maaida → At-Tawba',
      labelUr: 'المائدہ تا التوبہ',
    ),
    ManzilSection(
      dayNumber: 3,
      startPage: 187,
      endPage: 253,
      startSurah: 10,
      endSurah: 16,
      labelEn: 'Yunus → An-Nahl',
      labelUr: 'یونس تا النحل',
    ),
    ManzilSection(
      dayNumber: 4,
      startPage: 254,
      endPage: 329,
      startSurah: 17,
      endSurah: 25,
      labelEn: 'Al-Israa → Al-Furqaan',
      labelUr: 'الاسراء تا الفرقان',
    ),
    ManzilSection(
      dayNumber: 5,
      startPage: 330,
      endPage: 400,
      startSurah: 26,
      endSurah: 36,
      labelEn: 'Ash-Shu\'araa → Yaa-Seen',
      labelUr: 'الشعراء تا یٰس',
    ),
    ManzilSection(
      dayNumber: 6,
      startPage: 401,
      endPage: 465,
      startSurah: 37,
      endSurah: 49,
      labelEn: 'As-Saaffaat → Al-Hujuraat',
      labelUr: 'الصافات تا الحجرات',
    ),
    ManzilSection(
      dayNumber: 7,
      startPage: 466,
      endPage: 548,
      startSurah: 50,
      endSurah: 114,
      labelEn: 'Qaaf → An-Naas',
      labelUr: 'ق تا الناس',
    ),
  ];

  static ManzilSection forDay(int day) {
    final idx = (day - 1).clamp(0, classicalSeven.length - 1);
    return classicalSeven[idx];
  }
}

/// Auto-derived or manually pinned Sabqi (recent Juz revision) window.
@immutable
class SabqiRange {
  const SabqiRange({
    required this.juzNumber,
    required this.startPage,
    required this.endPage,
    required this.isAutoDerived,
  });

  final int juzNumber;
  final int startPage;
  final int endPage;
  final bool isAutoDerived;
}

/// Complete, persisted Hifz routine covering Sabaq, Sabqi, and Manzil.
@immutable
class HifzRoutineState {
  const HifzRoutineState({
    this.sabaqPage,
    this.dailyTargetPages = 1,
    this.sabaqCompletedDateKey,
    this.totalSabaqPagesDone = 0,
    this.sabqiCustomPage,
    this.sabqiCompletedDateKey,
    this.manzilDay = 1,
    this.manzilEnabled = false,
    this.manzilCustomPage,
    this.manzilCompletedDateKey,
  });

  final int? sabaqPage;
  final int dailyTargetPages;
  final String? sabaqCompletedDateKey;
  final int totalSabaqPagesDone;

  final int? sabqiCustomPage;
  final String? sabqiCompletedDateKey;

  final int manzilDay;
  final bool manzilEnabled;
  final int? manzilCustomPage;
  final String? manzilCompletedDateKey;

  bool isSabaqDoneToday([DateTime? now]) =>
      sabaqCompletedDateKey == _dateKeyFor(now ?? DateTime.now());

  bool isSabqiDoneToday([DateTime? now]) =>
      sabqiCompletedDateKey == _dateKeyFor(now ?? DateTime.now());

  bool isManzilDoneToday([DateTime? now]) =>
      manzilCompletedDateKey == _dateKeyFor(now ?? DateTime.now());

  bool get hasSabqi => sabqiCustomPage != null || sabaqPage != null;
  bool get hasManzil => manzilEnabled || manzilCustomPage != null;

  /// Computes today's Sabqi revision window from either a manual pin or
  /// authentic Madrasa logic: current Juz from Juz start up to `sabaqPage - 1`
  /// (or the previous completed Juz when just beginning a new Juz).
  SabqiRange? sabqiRangeFor(HafiziQuranData quran) {
    if (sabqiCustomPage != null) {
      final p = sabqiCustomPage!.clamp(1, quran.pageCount);
      final juz = quran.juzForPage(p);
      final juzEnd = juz == 30 ? quran.pageCount : quran.juzStartPages[juz] - 1;
      return SabqiRange(
        juzNumber: juz,
        startPage: p,
        endPage: juzEnd,
        isAutoDerived: false,
      );
    }

    if (sabaqPage == null) return null;
    final sPage = sabaqPage!.clamp(1, quran.pageCount);
    final currentJuz = quran.juzForPage(sPage);
    final juzStart = quran.juzStartPages[currentJuz - 1];

    if (sPage > juzStart) {
      return SabqiRange(
        juzNumber: currentJuz,
        startPage: juzStart,
        endPage: sPage - 1,
        isAutoDerived: true,
      );
    }

    // At page 1 of Juz 1 there is no prior Sabqi range yet; fall back to page 1.
    if (currentJuz == 1) {
      return const SabqiRange(
        juzNumber: 1,
        startPage: 1,
        endPage: 1,
        isAutoDerived: true,
      );
    }

    // Just started a new Juz -> revise the previous Juz cleanly.
    final prevJuz = currentJuz - 1;
    final prevStart = quran.juzStartPages[prevJuz - 1];
    final prevEnd = quran.juzStartPages[prevJuz] - 1;
    return SabqiRange(
      juzNumber: prevJuz,
      startPage: prevStart,
      endPage: prevEnd,
      isAutoDerived: true,
    );
  }

  /// Active Manzil target page (either custom pinned page or today's classical
  /// 7-Manzil section start page).
  int? manzilTargetPage(HafiziQuranData quran) {
    if (manzilCustomPage != null) {
      return manzilCustomPage!.clamp(1, quran.pageCount);
    }
    if (!manzilEnabled) return null;
    return ManzilSection.forDay(manzilDay).startPage;
  }

  ManzilSection? get activeManzilSection =>
      manzilEnabled ? ManzilSection.forDay(manzilDay) : null;

  HifzRoutineState copyWith({
    int? Function()? sabaqPage,
    int? dailyTargetPages,
    String? Function()? sabaqCompletedDateKey,
    int? totalSabaqPagesDone,
    int? Function()? sabqiCustomPage,
    String? Function()? sabqiCompletedDateKey,
    int? manzilDay,
    bool? manzilEnabled,
    int? Function()? manzilCustomPage,
    String? Function()? manzilCompletedDateKey,
  }) {
    return HifzRoutineState(
      sabaqPage: sabaqPage != null ? sabaqPage() : this.sabaqPage,
      dailyTargetPages: dailyTargetPages ?? this.dailyTargetPages,
      sabaqCompletedDateKey: sabaqCompletedDateKey != null
          ? sabaqCompletedDateKey()
          : this.sabaqCompletedDateKey,
      totalSabaqPagesDone: totalSabaqPagesDone ?? this.totalSabaqPagesDone,
      sabqiCustomPage:
          sabqiCustomPage != null ? sabqiCustomPage() : this.sabqiCustomPage,
      sabqiCompletedDateKey: sabqiCompletedDateKey != null
          ? sabqiCompletedDateKey()
          : this.sabqiCompletedDateKey,
      manzilDay: manzilDay ?? this.manzilDay,
      manzilEnabled: manzilEnabled ?? this.manzilEnabled,
      manzilCustomPage:
          manzilCustomPage != null ? manzilCustomPage() : this.manzilCustomPage,
      manzilCompletedDateKey: manzilCompletedDateKey != null
          ? manzilCompletedDateKey()
          : this.manzilCompletedDateKey,
    );
  }

  Map<String, dynamic> toMap() => {
        'sabaqPage': sabaqPage,
        'dailyTargetPages': dailyTargetPages,
        'sabaqCompletedDateKey': sabaqCompletedDateKey,
        'totalSabaqPagesDone': totalSabaqPagesDone,
        'sabqiCustomPage': sabqiCustomPage,
        'sabqiCompletedDateKey': sabqiCompletedDateKey,
        'manzilDay': manzilDay,
        'manzilEnabled': manzilEnabled,
        'manzilCustomPage': manzilCustomPage,
        'manzilCompletedDateKey': manzilCompletedDateKey,
      };

  factory HifzRoutineState.fromMap(Map<String, dynamic> map) {
    return HifzRoutineState(
      sabaqPage: map['sabaqPage'] as int?,
      dailyTargetPages: ((map['dailyTargetPages'] as int?) ?? 1).clamp(1, 5),
      sabaqCompletedDateKey: map['sabaqCompletedDateKey'] as String?,
      totalSabaqPagesDone: (map['totalSabaqPagesDone'] as int?) ?? 0,
      sabqiCustomPage: map['sabqiCustomPage'] as int?,
      sabqiCompletedDateKey: map['sabqiCompletedDateKey'] as String?,
      manzilDay: ((map['manzilDay'] as int?) ?? 1).clamp(1, 7),
      manzilEnabled: (map['manzilEnabled'] as bool?) ?? false,
      manzilCustomPage: map['manzilCustomPage'] as int?,
      manzilCompletedDateKey: map['manzilCompletedDateKey'] as String?,
    );
  }
}

final hifzRoutineProvider =
    NotifierProvider<HifzRoutineNotifier, HifzRoutineState>(
  HifzRoutineNotifier.new,
);

class HifzRoutineNotifier extends Notifier<HifzRoutineState> {
  @override
  HifzRoutineState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_hifzRoutinePrefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        return HifzRoutineState.fromMap(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    // Hydrate seamlessly from any legacy Sabaq/Sabqi/Manzil bookmarks.
    final bookmarks = ref.read(sixteenLineBookmarksProvider);
    final sabaq = bookmarks
        .where((b) => b.type == HafizBookmarkType.sabaq)
        .firstOrNull;
    final sabqi = bookmarks
        .where((b) => b.type == HafizBookmarkType.sabqi)
        .firstOrNull;
    final manzil = bookmarks
        .where((b) => b.type == HafizBookmarkType.manzil)
        .firstOrNull;

    return HifzRoutineState(
      sabaqPage: sabaq?.page,
      sabqiCustomPage: sabqi?.page,
      manzilCustomPage: manzil?.page,
      manzilEnabled: manzil != null,
    );
  }

  Future<void> setSabaqPage(
    int page, {
    required String surahName,
    required int juzNumber,
  }) async {
    final clamped = page.clamp(1, HafiziQuranData.instance.pageCount);
    state = state.copyWith(sabaqPage: () => clamped);
    await _persist();
    await ref.read(sixteenLineBookmarksProvider.notifier).saveBookmark(
          page: clamped,
          surahName: surahName,
          juzNumber: juzNumber,
          type: HafizBookmarkType.sabaq,
        );
  }

  Future<void> setDailyTargetPages(int pages) async {
    state = state.copyWith(dailyTargetPages: pages.clamp(1, 5));
    await _persist();
  }

  /// Marks today's Sabaq complete and smoothly advances `sabaqPage` forward by
  /// `dailyTargetPages` while syncing the `Sabaq` bookmark.
  Future<void> completeSabaqToday({
    required String Function(int page) surahNameForPage,
    DateTime? now,
  }) async {
    final quran = HafiziQuranData.instance;
    final current = (state.sabaqPage ?? 1).clamp(1, quran.pageCount);
    final nextPage =
        (current + state.dailyTargetPages).clamp(1, quran.pageCount);
    final todayKey = _dateKeyFor(now ?? DateTime.now());
    final alreadyDoneToday = state.sabaqCompletedDateKey == todayKey;

    state = state.copyWith(
      sabaqPage: () => nextPage,
      sabaqCompletedDateKey: () => todayKey,
      totalSabaqPagesDone: alreadyDoneToday
          ? state.totalSabaqPagesDone
          : state.totalSabaqPagesDone + state.dailyTargetPages,
    );
    await _persist();

    await ref.read(sixteenLineBookmarksProvider.notifier).saveBookmark(
          page: nextPage,
          surahName: surahNameForPage(nextPage),
          juzNumber: quran.juzForPage(nextPage),
          type: HafizBookmarkType.sabaq,
        );
  }

  Future<void> setSabqiCustomPage(
    int page, {
    required String surahName,
    required int juzNumber,
  }) async {
    final clamped = page.clamp(1, HafiziQuranData.instance.pageCount);
    state = state.copyWith(sabqiCustomPage: () => clamped);
    await _persist();
    await ref.read(sixteenLineBookmarksProvider.notifier).saveBookmark(
          page: clamped,
          surahName: surahName,
          juzNumber: juzNumber,
          type: HafizBookmarkType.sabqi,
        );
  }

  Future<void> useAutoSabqi() async {
    final previousCustom = state.sabqiCustomPage;
    state = state.copyWith(sabqiCustomPage: () => null);
    await _persist();
    if (previousCustom != null) {
      await _removeCategoryBookmark(HafizBookmarkType.sabqi);
    }
  }

  Future<void> completeSabqiToday({DateTime? now}) async {
    final todayKey = _dateKeyFor(now ?? DateTime.now());
    state = state.copyWith(sabqiCompletedDateKey: () => todayKey);
    await _persist();
  }

  Future<void> setManzilDay(
    int day, {
    required String Function(int page) surahNameForPage,
  }) async {
    final normalized = ((day - 1) % 7 + 7) % 7 + 1;
    final section = ManzilSection.forDay(normalized);
    final quran = HafiziQuranData.instance;
    state = state.copyWith(
      manzilEnabled: true,
      manzilDay: normalized,
      manzilCustomPage: () => null,
    );
    await _persist();
    await ref.read(sixteenLineBookmarksProvider.notifier).saveBookmark(
          page: section.startPage,
          surahName: surahNameForPage(section.startPage),
          juzNumber: quran.juzForPage(section.startPage),
          type: HafizBookmarkType.manzil,
        );
  }

  Future<void> setManzilCustomPage(
    int page, {
    required String surahName,
    required int juzNumber,
  }) async {
    final clamped = page.clamp(1, HafiziQuranData.instance.pageCount);
    state = state.copyWith(
      manzilEnabled: true,
      manzilCustomPage: () => clamped,
    );
    await _persist();
    await ref.read(sixteenLineBookmarksProvider.notifier).saveBookmark(
          page: clamped,
          surahName: surahName,
          juzNumber: juzNumber,
          type: HafizBookmarkType.manzil,
        );
  }

  /// Logs today's Manzil revision and rotates smoothly to the next Manzil day
  /// when running in 7-day Manzil mode.
  Future<void> completeManzilToday({
    required String Function(int page) surahNameForPage,
    DateTime? now,
  }) async {
    final todayKey = _dateKeyFor(now ?? DateTime.now());
    final alreadyDoneToday = state.manzilCompletedDateKey == todayKey;
    final nextDay = state.manzilCustomPage == null && !alreadyDoneToday
        ? (state.manzilDay % 7) + 1
        : state.manzilDay;

    state = state.copyWith(
      manzilEnabled: true,
      manzilDay: nextDay,
      manzilCompletedDateKey: () => todayKey,
    );
    await _persist();

    if (state.manzilCustomPage == null && !alreadyDoneToday) {
      final section = ManzilSection.forDay(nextDay);
      final quran = HafiziQuranData.instance;
      await ref.read(sixteenLineBookmarksProvider.notifier).saveBookmark(
            page: section.startPage,
            surahName: surahNameForPage(section.startPage),
            juzNumber: quran.juzForPage(section.startPage),
            type: HafizBookmarkType.manzil,
          );
    }
  }

  Future<void> clearPillar(HafizBookmarkType type) async {
    switch (type) {
      case HafizBookmarkType.sabaq:
        state = state.copyWith(
          sabaqPage: () => null,
          sabaqCompletedDateKey: () => null,
        );
      case HafizBookmarkType.sabqi:
        state = state.copyWith(
          sabqiCustomPage: () => null,
          sabqiCompletedDateKey: () => null,
        );
      case HafizBookmarkType.manzil:
        state = state.copyWith(
          manzilEnabled: false,
          manzilCustomPage: () => null,
          manzilCompletedDateKey: () => null,
        );
      case HafizBookmarkType.general:
        return;
    }
    await _persist();
    await _removeCategoryBookmark(type);
  }

  Future<void> _removeCategoryBookmark(HafizBookmarkType type) async {
    final existing = ref
        .read(sixteenLineBookmarksProvider)
        .where((b) => b.type == type)
        .toList();
    final notifier = ref.read(sixteenLineBookmarksProvider.notifier);
    for (final b in existing) {
      await notifier.removeBookmark(b.page);
    }
  }

  Future<void> _persist() async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(_hifzRoutinePrefsKey, jsonEncode(state.toMap()));
  }
}

