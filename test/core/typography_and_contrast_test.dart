import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/domain/quran_view_settings_model.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/l10n/app_localizations_ur.dart';

double _linearizeChannel(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _relativeLuminance(Color color) {
  final r = _linearizeChannel(color.r);
  final g = _linearizeChannel(color.g);
  final b = _linearizeChannel(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Light & Dark Mode Contrast Audit', () {
    for (final isDark in [false, true]) {
      final modeLabel = isDark ? 'Dark' : 'Light';

      test('HubColors maintain WCAG AA contrast in $modeLabel mode', () {
        final bg = HubColors.background(isDark);
        final surface = HubColors.surface(isDark);
        final elevated = HubColors.surfaceElevated(isDark);

        for (final container in [bg, surface, elevated]) {
          expect(
            _contrastRatio(HubColors.textPrimary(isDark), container),
            greaterThanOrEqualTo(7.0),
            reason: 'Primary text contrast on $modeLabel surface',
          );
          expect(
            _contrastRatio(HubColors.textSecondary(isDark), container),
            greaterThanOrEqualTo(4.5),
            reason: 'Secondary text contrast on $modeLabel surface',
          );
          expect(
            _contrastRatio(HubColors.textMuted(isDark), container),
            greaterThanOrEqualTo(4.0),
            reason: 'Muted caption contrast on $modeLabel surface',
          );
          expect(
            _contrastRatio(HubColors.accentText(isDark), container),
            greaterThanOrEqualTo(4.5),
            reason: 'Adaptive emerald accent text contrast on $modeLabel surface',
          );
        }
      });
    }

    test('SettingsPalette light and dark maintain readable text contrast', () {
      for (final palette in [SettingsPalette.light, SettingsPalette.dark]) {
        expect(
          _contrastRatio(palette.title, palette.background),
          greaterThanOrEqualTo(7.0),
        );
        expect(
          _contrastRatio(palette.title, palette.card),
          greaterThanOrEqualTo(7.0),
        );
        expect(
          _contrastRatio(palette.subtitle, palette.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(palette.subtitle, palette.card),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(palette.accent, palette.card),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(palette.selectedTitle, palette.selectedCard),
          greaterThanOrEqualTo(5.0),
        );
        expect(
          _contrastRatio(palette.selectedSubtitle, palette.selectedCard),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('AppTheme presets equalize EN/UR font sizes & keep readable onSurface', () {
      for (var i = 0; i < AppTheme.availableOptions.length; i++) {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          final enTheme = AppTheme.getTheme(
            i,
            languageCode: 'en',
            brightness: brightness,
          );
          final urTheme = AppTheme.getTheme(
            i,
            languageCode: 'ur',
            brightness: brightness,
          );

          expect(
            _contrastRatio(
              enTheme.colorScheme.onSurface,
              enTheme.colorScheme.surface,
            ),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            urTheme.appBarTheme.titleTextStyle?.fontSize,
            enTheme.appBarTheme.titleTextStyle?.fontSize,
          );
          expect(
            urTheme.listTileTheme.titleTextStyle?.fontSize,
            enTheme.listTileTheme.titleTextStyle?.fontSize,
          );
          expect(
            urTheme.listTileTheme.subtitleTextStyle?.fontSize,
            enTheme.listTileTheme.subtitleTextStyle?.fontSize,
          );
        }
      }
    });
  });

  group('EN / UR Typography Size Parity & Urdu Copy Audit', () {
    testWidgets('HubTypography.adaptive uses exact same fontSize for EN & UR', (
      tester,
    ) async {
      late TextStyle enStyle;
      late TextStyle urStyle;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              enStyle = HubTypography.adaptive(context, fontSize: 15);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ur'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              urStyle = HubTypography.adaptive(context, fontSize: 15);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(urStyle.fontSize, enStyle.fontSize);
      expect(urStyle.fontFamily, HubTypography.urduFontFamily);
      expect(enStyle.fontFamily, HubTypography.englishFontFamily);
      expect(urStyle.height, isNotNull);
      expect(enStyle.height, isNotNull);
      expect(urStyle.height!, greaterThan(enStyle.height!));
    });

    test('AppLocalizationsUr fixes previously reported spelling and spacing typos', () {
      final ur = AppLocalizationsUr();
      expect(ur.calcMethodTurkey, 'ترکی');
      expect(ur.prayerTimesSettings, 'نماز کے اوقات کی ترتیبات');
      expect(ur.ramadanCalendarTitle, 'رمضان کیلنڈر');
      expect(ur.switchToGridView, 'گرڈ ویو پر جائیں');
      expect(ur.hijriCorrection, 'ہجری تاریخ کی درستگی');
      expect(ur.highLatMiddleNight, 'نصف شب (آدھی رات)');
      expect(ur.highLatOneSeventh, 'رات کا ساتواں حصہ (1/7)');
    });

    test('Arabic and Urdu font families stay distinct and legacy keys migrate', () {
      expect(HubTypography.arabicFontFamily, 'DigitalKhattIndoPak');
      expect(HubTypography.urduFontFamily, 'IBM Plex Sans Arabic');
      expect(arabicFontFamily, HubTypography.arabicFontFamily);
      expect(
        QuranViewSettings.defaultSettings.arabicFontFamily,
        'DigitalKhattIndoPak',
      );

      expect(
        HubTypography.resolveArabicFontFamily('IndoPak Nastaleeq'),
        'DigitalKhattIndoPak',
      );
      expect(
        HubTypography.resolveArabicFontFamily('PDMS Saleem Quran'),
        'DigitalKhattIndoPak',
      );
      expect(
        HubTypography.resolveArabicFontFamily('IndoPakNastaleeq'),
        'DigitalKhattIndoPak',
      );
      expect(
        HubTypography.resolveArabicFontFamily(null),
        'DigitalKhattIndoPak',
      );
      expect(HubTypography.resolveArabicFontFamily(''), 'DigitalKhattIndoPak');

      expect(HubTypography.isArabicFontFamily('DigitalKhattIndoPak'), isTrue);
      expect(HubTypography.isArabicFontFamily('IndoPakNastaleeq'), isTrue);
      expect(HubTypography.isArabicFontFamily('PDMS Saleem Quran'), isTrue);
      expect(HubTypography.isArabicFontFamily('IndoPak Nastaleeq'), isTrue);
      expect(HubTypography.isArabicFontFamily('IBM Plex Sans Arabic'), isFalse);
      expect(HubTypography.isArabicFontFamily('Urbanist'), isFalse);

      final migrated = QuranViewSettings.fromMap(const {
        'arabicFontFamily': 'IndoPak Nastaleeq',
      });
      expect(migrated.arabicFontFamily, 'DigitalKhattIndoPak');
    });

    testWidgets(
      'HubTypography.sectionHeading enforces one fixed size, weight, and locale font',
      (tester) async {
        late TextStyle enStyle;
        late TextStyle urStyle;

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                enStyle = HubTypography.sectionHeading(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ur'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                urStyle = HubTypography.sectionHeading(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(enStyle.fontSize, 14.5);
        expect(urStyle.fontSize, 14.5);
        expect(enStyle.fontWeight, FontWeight.w700);
        expect(urStyle.fontWeight, FontWeight.w700);
        expect(enStyle.fontFamily, HubTypography.englishFontFamily);
        expect(urStyle.fontFamily, HubTypography.urduFontFamily);
        expect(enStyle.color, HubColors.textSecondary(false));
        expect(urStyle.color, HubColors.textSecondary(false));
      },
    );
  });
}

