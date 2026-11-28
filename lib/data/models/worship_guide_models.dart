import 'package:muslim_hub/core/components/hub_badge.dart';

/// A single step inside any worship guide (Salah, Janazah, Wudu, Eid, Istikhara).
class WorshipGuideStep {
  const WorshipGuideStep({
    required this.id,
    required this.titleEn,
    required this.titleUr,
    required this.translationEn,
    required this.translationUr,
    this.arabicText,
    this.transliteration,
    this.badgeEn,
    this.badgeUr,
    this.badgeType = HubBadgeType.neutral,
    this.noteEn,
    this.noteUr,
    this.repeatCount = 1,
    this.hasJanazahVariants = false,
  });

  final String id;
  final String titleEn;
  final String titleUr;
  final String translationEn;
  final String translationUr;
  final String? arabicText;
  final String? transliteration;
  final String? badgeEn;
  final String? badgeUr;
  final HubBadgeType badgeType;
  final String? noteEn;
  final String? noteUr;
  final int repeatCount;
  final bool hasJanazahVariants;
}

/// Variant selector for the 3rd Takbeer Dua in Salat al-Janazah.
enum JanazahDeceasedType {
  adult,
  boy,
  girl,
}

class JanazahDuaVariant {
  const JanazahDuaVariant({
    required this.type,
    required this.labelEn,
    required this.labelUr,
    required this.arabicText,
    required this.transliteration,
    required this.translationEn,
    required this.translationUr,
  });

  final JanazahDeceasedType type;
  final String labelEn;
  final String labelUr;
  final String arabicText;
  final String transliteration;
  final String translationEn;
  final String translationUr;
}

/// Compact Rak'at breakdown for the 5 daily prayers.
class PrayerRakatSummary {
  const PrayerRakatSummary({
    required this.nameEn,
    required this.nameUr,
    required this.breakdownEn,
    required this.breakdownUr,
    required this.totalRakats,
  });

  final String nameEn;
  final String nameUr;
  final String breakdownEn;
  final String breakdownUr;
  final int totalRakats;
}

