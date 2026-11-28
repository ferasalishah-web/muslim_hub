import 'package:flutter/material.dart';

/// Strongly-typed model representing an authentic Dua / Dhikr item from
/// Hisn al-Muslim (Fortress of the Muslim) or the Holy Quran.
class DuaItem {
  final String id;
  final String categoryId;
  final String titleEn;
  final String titleUr;
  final String arabicText;
  final String transliteration;
  final String englishTranslation;
  final String urduTranslation;
  final String? reference;
  final int recommendedCount;
  final String? virtueEn;
  final String? virtueUr;
  final List<String> tags;

  const DuaItem({
    required this.id,
    required this.categoryId,
    required this.titleEn,
    required this.titleUr,
    required this.arabicText,
    required this.transliteration,
    required this.englishTranslation,
    required this.urduTranslation,
    this.reference,
    this.recommendedCount = 1,
    this.virtueEn,
    this.virtueUr,
    this.tags = const [],
  });

  /// Sanitized Arabic text with broken end-of-ayah combining marks replaced by dignified bullets
  String get cleanArabicText =>
      arabicText.replaceAll('\u06DD', ' • ').replaceAll('۝', ' • ');

  factory DuaItem.fromJson(Map<String, dynamic> json) {
    final rawArabic = json['arabicText'] as String? ?? '';
    final sanitizedArabic =
        rawArabic.replaceAll('\u06DD', ' • ').replaceAll('۝', ' • ');
    return DuaItem(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      titleEn: json['titleEn'] as String,
      titleUr: json['titleUr'] as String,
      arabicText: sanitizedArabic,
      transliteration: json['transliteration'] as String? ?? '',
      englishTranslation: json['englishTranslation'] as String? ?? '',
      urduTranslation: json['urduTranslation'] as String? ?? '',
      reference: json['reference'] as String?,
      recommendedCount: (json['recommendedCount'] as num?)?.toInt() ?? 1,
      virtueEn: json['virtueEn'] as String?,
      virtueUr: json['virtueUr'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'titleEn': titleEn,
      'titleUr': titleUr,
      'arabicText': arabicText,
      'transliteration': transliteration,
      'englishTranslation': englishTranslation,
      'urduTranslation': urduTranslation,
      if (reference != null) 'reference': reference,
      'recommendedCount': recommendedCount,
      if (virtueEn != null) 'virtueEn': virtueEn,
      if (virtueUr != null) 'virtueUr': virtueUr,
      'tags': tags,
    };
  }
}

/// Category metadata for categorizing and filtering Duas
class DuaCategory {
  final String id;
  final String nameEn;
  final String nameUr;
  final IconData icon;
  final int count;

  const DuaCategory({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.icon,
    this.count = 0,
  });

  DuaCategory copyWith({
    String? id,
    String? nameEn,
    String? nameUr,
    IconData? icon,
    int? count,
  }) {
    return DuaCategory(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameUr: nameUr ?? this.nameUr,
      icon: icon ?? this.icon,
      count: count ?? this.count,
    );
  }
}

