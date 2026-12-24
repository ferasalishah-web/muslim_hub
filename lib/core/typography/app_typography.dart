import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';

/// Central Typography System for Muslim Hub.
/// Follows strict quiet-luxury guidelines:
/// - Urbanist for English / Latin script
/// - IBM Plex Sans Arabic (SIL OFL 1.1) for minimal, zero-overlap Urdu UI & translations
/// - DigitalKhattIndoPak (SIL OFL 1.1) for Arabic & Quran script
abstract final class HubTypography {
  static const String englishFontFamily = 'Urbanist';
  static const String urduFontFamily = 'IBM Plex Sans Arabic';
  static const String indopakFontFamily = 'DigitalKhattIndoPak';
  static const String arabicFontFamily = indopakFontFamily;
  static const List<String> arabicFontFallback = [urduFontFamily];

  static const Set<String> _legacyArabicFontFamilies = {
    'IndoPak Nastaleeq',
    'IndoPakNastaleeq',
    'PDMSSaleemQuran',
    'PDMS Saleem Quran',
    'UthmanicHafs',
  };

  /// Normalizes any persisted font family values to Muslim Hub's sole
  /// CMAP-verified IndoPak script ([indopakFontFamily] = `DigitalKhattIndoPak`).
  static String resolveArabicFontFamily(String? fontFamily) {
    return indopakFontFamily;
  }

  /// Returns `true` when [fontFamily] resolves to an Arabic Quran script family.
  static bool isArabicFontFamily(String? fontFamily) {
    return fontFamily == indopakFontFamily ||
        _legacyArabicFontFamilies.contains(fontFamily);
  }

  /// Universal adaptive typography builder that keeps typography minimal,
  /// compact, and refined (quiet-luxury aesthetic) across Latin ('Urbanist')
  /// and Urdu (urduFontFamily) with equalized font sizes and zero vertical clipping.
  static TextStyle adaptive(
    BuildContext context, {
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double englishHeight = 1.35,
    double urduHeight = 1.45,
    double letterSpacing = 0.0,
    double urduSizeDelta = 0.0,
  }) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return TextStyle(
      fontFamily: isUrdu ? urduFontFamily : englishFontFamily,
      fontSize: fontSize + (isUrdu ? urduSizeDelta : 0.0),
      fontWeight: fontWeight,
      color: color,
      height: isUrdu ? urduHeight : englishHeight,
      letterSpacing: isUrdu ? 0.0 : letterSpacing,
    );
  }

  // --- Main Navbar Headings (Prominent & Modern) ---
  static TextStyle navTitle(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: HubColors.textPrimary(isDark),
      letterSpacing: -0.6,
      height: 1.2,
    );
  }

  static TextStyle navSubtitle(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: HubColors.textSecondary(isDark),
      letterSpacing: -0.1,
      height: 1.4,
    );
  }

  // --- Hero Card Headings ---
  static TextStyle heroTitle(bool isDark, {double fontSize = 21}) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: HubColors.textPrimary(isDark),
      letterSpacing: -0.4,
      height: 1.25,
    );
  }

  static TextStyle heroSubtitle(bool isDark, {double fontSize = 13.5}) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: HubColors.textSecondary(isDark),
      letterSpacing: -0.1,
      height: 1.45,
    );
  }

  // --- Badges & Micro-Labels ---
  static TextStyle badgeText(
    Color color, {
    double fontSize = 10.5,
    double letterSpacing = 0.8,
  }) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  // --- Sub-page / Detail Screen Headers (Clean & Minimal) ---
  static TextStyle subPageTitle(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: HubColors.textPrimary(isDark),
      letterSpacing: -0.25,
    );
  }

  // --- Card & Section Titles ---
  static TextStyle cardTitle(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: HubColors.textPrimary(isDark),
      letterSpacing: -0.3,
    );
  }

  static TextStyle sectionHeader(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 14.5,
      fontWeight: FontWeight.w700,
      color: HubColors.textSecondary(isDark),
      letterSpacing: -0.1,
      height: 1.3,
    );
  }

  /// Canonical locale-aware section heading style used across the entire app
  /// (screens, card groups, and bottom sheets) via `HubSectionHeader`.
  static TextStyle sectionHeading(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return TextStyle(
      fontFamily: isUrdu ? urduFontFamily : englishFontFamily,
      fontSize: 14.5,
      fontWeight: FontWeight.w700,
      color: HubColors.textSecondary(isDark),
      letterSpacing: isUrdu ? 0.0 : -0.1,
      height: isUrdu ? 1.55 : 1.3,
    );
  }

  // --- Body & Content ---
  static TextStyle body(bool isDark, {double fontSize = 14}) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: HubColors.textPrimary(isDark),
      height: 1.5,
    );
  }

  static TextStyle bodySecondary(bool isDark, {double fontSize = 13}) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: HubColors.textSecondary(isDark),
      height: 1.4,
    );
  }

  static TextStyle caption(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: HubColors.textMuted(isDark),
    );
  }

  // --- Numeric Displays (Timers, Prayer Times, Tasbeeh Counts) ---
  static TextStyle heroTime(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: HubColors.textPrimary(isDark),
      letterSpacing: -1.0,
      height: 1.1,
    );
  }

  static TextStyle tasbeehCounter(bool isDark) {
    return TextStyle(
      fontFamily: englishFontFamily,
      fontSize: 64,
      fontWeight: FontWeight.w800,
      color: HubColors.textPrimary(isDark),
      letterSpacing: -2.0,
      height: 1.0,
    );
  }

  // --- Arabic Script ---
  static TextStyle arabic({
    required bool isDark,
    double fontSize = 24,
    double height = 1.8,
  }) {
    return TextStyle(
      fontFamily: arabicFontFamily,
      fontSize: fontSize,
      height: height,
      color: HubColors.textPrimary(isDark),
    );
  }

  // --- Urdu Script ---
  static TextStyle urdu({
    required bool isDark,
    double fontSize = 17,
    double height = 1.8,
  }) {
    return TextStyle(
      fontFamily: urduFontFamily,
      fontSize: fontSize,
      height: height,
      color: HubColors.textPrimary(isDark),
    );
  }
}
