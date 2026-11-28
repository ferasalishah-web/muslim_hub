import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';

export 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_screen.dart'
    show sixteenLineLastPageProvider, HafiziLastPageNotifier;

const String _bookmarksKey = 'sixteen_line_quran_hafiz_bookmarks';

/// Category of Quranic memorization bookmark.
enum HafizBookmarkType {
  sabaq, // Daily new lesson (سبق)
  sabqi, // Recent revision (سبقی)
  manzil, // Major revision (منزل)
  general, // General bookmark (نشانی)
}

extension HafizBookmarkTypeExt on HafizBookmarkType {
  String getUrduTitle() => switch (this) {
        HafizBookmarkType.sabaq => 'سبق',
        HafizBookmarkType.sabqi => 'سبقی',
        HafizBookmarkType.manzil => 'منزل',
        HafizBookmarkType.general => 'عام نشانی',
      };

  String getEnglishTitle() => switch (this) {
        HafizBookmarkType.sabaq => 'Sabaq (New Lesson)',
        HafizBookmarkType.sabqi => 'Sabqi (Recent Review)',
        HafizBookmarkType.manzil => 'Manzil (Major Revision)',
        HafizBookmarkType.general => 'General Bookmark',
      };

  Color get color => switch (this) {
        HafizBookmarkType.sabaq => const Color(0xFF10B981),
        HafizBookmarkType.sabqi => const Color(0xFF3B82F6),
        HafizBookmarkType.manzil => const Color(0xFFF59E0B),
        HafizBookmarkType.general => const Color(0xFF8B5CF6),
      };
}

@immutable
class HafizBookmark {
  final int page;
  final String surahName;
  final int juzNumber;
  final HafizBookmarkType type;
  final DateTime timestamp;

  const HafizBookmark({
    required this.page,
    required this.surahName,
    required this.juzNumber,
    required this.type,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'page': page,
        'surahName': surahName,
        'juzNumber': juzNumber,
        'type': type.name,
        'timestamp': timestamp.toIso8601String(),
      };

  factory HafizBookmark.fromMap(Map<String, dynamic> map) => HafizBookmark(
        page: map['page'] as int,
        surahName: map['surahName'] as String? ?? '',
        juzNumber: map['juzNumber'] as int? ?? 1,
        type: HafizBookmarkType.values.firstWhere(
          (t) => t.name == map['type'],
          orElse: () => HafizBookmarkType.general,
        ),
        timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}

final sixteenLineBookmarksProvider =
    NotifierProvider<HafiziBookmarksNotifier, List<HafizBookmark>>(
  HafiziBookmarksNotifier.new,
);

class HafiziBookmarksNotifier extends Notifier<List<HafizBookmark>> {
  @override
  List<HafizBookmark> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getStringList(_bookmarksKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return raw
          .map((s) => HafizBookmark.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveBookmark({
    required int page,
    required String surahName,
    required int juzNumber,
    required HafizBookmarkType type,
  }) async {
    final updated = List<HafizBookmark>.from(state);
    // Replace existing of same type if sabaq/sabqi/manzil, or add general
    if (type != HafizBookmarkType.general) {
      updated.removeWhere((b) => b.type == type);
    } else {
      updated.removeWhere((b) => b.page == page);
    }

    updated.insert(
      0,
      HafizBookmark(
        page: page,
        surahName: surahName,
        juzNumber: juzNumber,
        type: type,
        timestamp: DateTime.now(),
      ),
    );

    state = updated;
    await _persist(updated);
  }

  Future<void> removeBookmark(int page) async {
    final updated = List<HafizBookmark>.from(state)..removeWhere((b) => b.page == page);
    state = updated;
    await _persist(updated);
  }

  bool isPageBookmarked(int page) {
    return state.any((b) => b.page == page);
  }

  HafizBookmark? getBookmarkForPage(int page) {
    return state.where((b) => b.page == page).firstOrNull;
  }

  Future<void> _persist(List<HafizBookmark> list) async {
    final raw = list.map((b) => jsonEncode(b.toMap())).toList();
    await ref.read(sharedPreferencesProvider).setStringList(_bookmarksKey, raw);
  }
}
