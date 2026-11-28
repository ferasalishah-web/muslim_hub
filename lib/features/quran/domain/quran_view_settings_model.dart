import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

bool isRtlEdition(String editionId) {
  final langCode = editionId.split('.').first.toLowerCase();
  return rtlLanguages.contains(langCode);
}

final Set<String> rtlLanguages = {
  'ar',
  'ur',
  'fa',
  'ps',
  'sd',
  'ug',
  'he',
  'yi',
};

bool isRtlLanguage(String languageCode) {
  return rtlLanguages.contains(languageCode.toLowerCase());
}

enum AyahViewMode {
  defaultMode,
  paperLight,
  paperCream,
  paperDark,
  paperWood,
  paperAged,
  gradientBlue,
  gradientPurple,
  gradientGreen;

  String getDisplayName(BuildContext context) {
    switch (this) {
      case AyahViewMode.defaultMode:
        return context.loc.themeDefault;
      case AyahViewMode.paperLight:
        return context.loc.themePaperLight;
      case AyahViewMode.paperCream:
        return context.loc.themePaperCream;
      case AyahViewMode.paperDark:
        return context.loc.themePaperDark;
      case AyahViewMode.paperWood:
        return context.loc.themePaperWood;
      case AyahViewMode.paperAged:
        return context.loc.themePaperAged;
      case AyahViewMode.gradientBlue:
        return context.loc.themeGradientBlue;
      case AyahViewMode.gradientPurple:
        return context.loc.themeGradientPurple;
      case AyahViewMode.gradientGreen:
        return context.loc.themeGradientGreen;
    }
  }

  bool get isDarkTheme {
    switch (this) {
      case AyahViewMode.paperDark:
      case AyahViewMode.gradientBlue:
      case AyahViewMode.gradientPurple:
      case AyahViewMode.gradientGreen:
        return true;
      default:
        return false;
    }
  }

  Color getArabicTextColor(
    bool isSelected,
    ColorScheme scheme,
    HubTheme theme,
  ) {
    switch (this) {
      case AyahViewMode.defaultMode:
        return scheme.onSecondary;
      case AyahViewMode.paperLight:
      case AyahViewMode.paperCream:
      case AyahViewMode.paperWood:
      case AyahViewMode.paperAged:
        return Colors.black87;
      case AyahViewMode.paperDark:
      case AyahViewMode.gradientBlue:
      case AyahViewMode.gradientPurple:
      case AyahViewMode.gradientGreen:
        return Colors.white;
    }
  }

  Color getTranslationTextColor(
    bool isSelected,
    ColorScheme scheme,
    HubTheme theme,
  ) {
    switch (this) {
      case AyahViewMode.defaultMode:
        return theme.textColor.withValues(alpha: 0.9);
      case AyahViewMode.paperLight:
      case AyahViewMode.paperCream:
      case AyahViewMode.paperWood:
      case AyahViewMode.paperAged:
        return const Color(0xFF333333);
      case AyahViewMode.paperDark:
      case AyahViewMode.gradientBlue:
      case AyahViewMode.gradientPurple:
      case AyahViewMode.gradientGreen:
        return Colors.white.withValues(alpha: 0.9);
    }
  }

  Color getTransliterationTextColor(
    bool isSelected,
    ColorScheme scheme,
    HubTheme theme,
  ) {
    switch (this) {
      case AyahViewMode.defaultMode:
        return scheme.onSurfaceVariant;
      case AyahViewMode.paperLight:
      case AyahViewMode.paperCream:
      case AyahViewMode.paperWood:
      case AyahViewMode.paperAged:
        return const Color(0xFF555555);
      case AyahViewMode.paperDark:
      case AyahViewMode.gradientBlue:
      case AyahViewMode.gradientPurple:
      case AyahViewMode.gradientGreen:
        return Colors.white.withValues(alpha: 0.7);
    }
  }

  Color getAccentColor(bool isSelected, ColorScheme scheme, HubTheme theme) {
    switch (this) {
      case AyahViewMode.defaultMode:
        return scheme.primary;
      case AyahViewMode.paperLight:
      case AyahViewMode.paperCream:
        return scheme.primary.withValues(alpha: 0.8);
      case AyahViewMode.paperWood:
        return const Color(0xFF5D4037);
      case AyahViewMode.paperAged:
        return const Color(0xFF8D6E63);
      case AyahViewMode.paperDark:
        return const Color(0xFFFFD700);
      case AyahViewMode.gradientBlue:
      case AyahViewMode.gradientPurple:
      case AyahViewMode.gradientGreen:
        return Colors.white;
    }
  }

  Color getIconColor(bool isSelected, ColorScheme scheme, HubTheme theme) {
    if (this == AyahViewMode.defaultMode) {
      return scheme.onSurfaceVariant.withValues(alpha: 0.6);
    }
    return getTranslationTextColor(
      isSelected,
      scheme,
      theme,
    ).withValues(alpha: 0.7);
  }

  BoxDecoration getDecoration(
    bool isSelected,
    ColorScheme scheme,
    HubTheme theme,
  ) {
    switch (this) {
      case AyahViewMode.defaultMode:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(
                  color: scheme.primary.withValues(alpha: 0.3),
                  width: 1,
                )
              : Border.all(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.25),
                ),
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scheme.primary.withValues(alpha: 0.1),
                    scheme.primary.withValues(alpha: 0.2),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.secondary.withValues(alpha: 0.4),
                    scheme.surface.withValues(alpha: 0.1),
                    scheme.secondary.withValues(alpha: 0.2),
                  ],
                ),
        );
      case AyahViewMode.paperLight:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFFFDFBF7),
          border: Border.all(color: const Color(0xFFE0D8C8), width: 1),
          boxShadow: kSubtleBoxShadow,
        );
      case AyahViewMode.paperCream:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFFF3EACD),
          border: Border.all(color: const Color(0xFFD4C5A3), width: 1),
          boxShadow: kSubtleBoxShadow,
        );
      case AyahViewMode.paperDark:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF2C2C2C),
          border: Border.all(color: const Color(0xFF444444), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        );
      case AyahViewMode.paperWood:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFFDEB887),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFDEB887), Color(0xFFD2B48C), Color(0xFFC19A6B)],
            stops: [0.0, 0.5, 1.0],
          ),
          border: Border.all(
            color: const Color(0xFF8B4513).withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        );
      case AyahViewMode.paperAged:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFFEEDC82),
          gradient: const RadialGradient(
            radius: 1.2,
            colors: [Color(0xFFFFF8DC), Color(0xFFEEDC82)],
          ),
          border: Border.all(
            color: const Color(0xFFB8860B).withValues(alpha: 0.4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        );
      case AyahViewMode.gradientBlue:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A2980).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AyahViewMode.gradientPurple:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A00E0).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AyahViewMode.gradientGreen:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF134E5E), Color(0xFF71B280)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF134E5E).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        );
    }
  }
}

class QuranViewSettings {
  final double arabicFontSize;
  final double translationFontSize;
  final double transliterationFontSize;
  final bool showTranslation;
  final bool showTransliteration;
  final String translationEditionId;
  final String transliterationEditionId;
  final String arabicFontFamily;
  final String translationFontFamily;
  final AyahViewMode viewMode;
  final bool continueToNextSurah;
  final bool surahRepeat;
  final bool autoHidePlayerControls;

  const QuranViewSettings({
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.transliterationFontSize,
    this.showTranslation = true,
    this.showTransliteration = false,
    this.translationEditionId = 'en.asad',
    this.transliterationEditionId = 'en.transliteration',
    this.arabicFontFamily = HubTypography.arabicFontFamily,
    this.translationFontFamily = 'Urbanist',
    this.viewMode = AyahViewMode.defaultMode,
    this.continueToNextSurah = false,
    this.surahRepeat = false,
    this.autoHidePlayerControls = false,
  });

  QuranViewSettings copyWith({
    double? arabicFontSize,
    double? translationFontSize,
    double? transliterationFontSize,
    bool? showTranslation,
    bool? showTransliteration,
    String? translationEditionId,
    String? transliterationEditionId,
    String? arabicFontFamily,
    String? translationFontFamily,
    AyahViewMode? viewMode,
    bool? continueToNextSurah,
    bool? surahRepeat,
    bool? autoHidePlayerControls,
  }) {
    return QuranViewSettings(
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      translationFontSize: translationFontSize ?? this.translationFontSize,
      transliterationFontSize:
          transliterationFontSize ?? this.transliterationFontSize,
      showTranslation: showTranslation ?? this.showTranslation,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      translationEditionId: translationEditionId ?? this.translationEditionId,
      transliterationEditionId:
          transliterationEditionId ?? this.transliterationEditionId,
      arabicFontFamily: arabicFontFamily ?? this.arabicFontFamily,
      translationFontFamily:
          translationFontFamily ?? this.translationFontFamily,
      viewMode: viewMode ?? this.viewMode,
      continueToNextSurah: continueToNextSurah ?? this.continueToNextSurah,
      surahRepeat: surahRepeat ?? this.surahRepeat,
      autoHidePlayerControls:
          autoHidePlayerControls ?? this.autoHidePlayerControls,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'arabicFontSize': arabicFontSize,
      'translationFontSize': translationFontSize,
      'transliterationFontSize': transliterationFontSize,
      'showTranslation': showTranslation,
      'showTransliteration': showTransliteration,
      'translationEditionId': translationEditionId,
      'transliterationEditionId': transliterationEditionId,
      'arabicFontFamily': arabicFontFamily,
      'translationFontFamily': translationFontFamily,
      'viewMode': viewMode.index,
      'continueToNextSurah': continueToNextSurah,
      'surahRepeat': surahRepeat,
      'autoHidePlayerControls': autoHidePlayerControls,
    };
  }

  static const QuranViewSettings defaultSettings = QuranViewSettings(
    arabicFontSize: 28,
    translationFontSize: 16,
    transliterationFontSize: 14,
    showTranslation: true,
    showTransliteration: false,
    translationEditionId: 'en.asad',
    transliterationEditionId: 'en.transliteration',
    arabicFontFamily: HubTypography.arabicFontFamily,
    translationFontFamily: 'Urbanist',
    viewMode: AyahViewMode.defaultMode,
    continueToNextSurah: false,
    surahRepeat: false,
    autoHidePlayerControls: false,
  );

  factory QuranViewSettings.fromMap(Map<String, dynamic> map) {
    return QuranViewSettings(
      arabicFontSize: (map['arabicFontSize'] as num?)?.toDouble() ??
          defaultSettings.arabicFontSize,
      translationFontSize: (map['translationFontSize'] as num?)?.toDouble() ??
          defaultSettings.translationFontSize,
      transliterationFontSize:
          (map['transliterationFontSize'] as num?)?.toDouble() ??
          defaultSettings.transliterationFontSize,
      showTranslation:
          map['showTranslation'] as bool? ?? defaultSettings.showTranslation,
      showTransliteration: map['showTransliteration'] as bool? ??
          defaultSettings.showTransliteration,
      translationEditionId: map['translationEditionId'] as String? ??
          defaultSettings.translationEditionId,
      transliterationEditionId: map['transliterationEditionId'] as String? ??
          defaultSettings.transliterationEditionId,
      arabicFontFamily: HubTypography.resolveArabicFontFamily(
        map['arabicFontFamily'] as String?,
      ),
      translationFontFamily: map['translationFontFamily'] as String? ??
          defaultSettings.translationFontFamily,
      viewMode: map['viewMode'] != null
          ? AyahViewMode.values[map['viewMode'] as int]
          : defaultSettings.viewMode,
      continueToNextSurah:
          map['continueToNextSurah'] as bool? ??
          defaultSettings.continueToNextSurah,
      surahRepeat: map['surahRepeat'] as bool? ?? defaultSettings.surahRepeat,
      autoHidePlayerControls:
          map['autoHidePlayerControls'] as bool? ??
          defaultSettings.autoHidePlayerControls,
    );
  }
}

