import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Warm Parchment live IndoPak Bismillah & translation preview card for
/// `QuranViewSettingsScreen` — zero green leftovers, pure DigitalKhattIndoPak.
class SacredAyahCanvas extends StatelessWidget {
  const SacredAyahCanvas({
    super.key,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.showTranslation,
    required this.previewTranslation,
    required this.translationEditionId,
    required this.onPresetSelected,
  });

  final double arabicFontSize;
  final double translationFontSize;
  final bool showTranslation;
  final String? previewTranslation;
  final String translationEditionId;
  final void Function(double arabicSize, double translationSize)
      onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final uiUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isUrdu =
        uiUrdu || translationEditionId.toLowerCase().startsWith('ur');
    final goldTint = HubDesignTokens.iconForeground(isDark);

    final resolvedTranslation = previewTranslation ??
        (isUrdu
            ? 'اللہ کے نام سے جو رحمان و رحیم ہے'
            : 'In the name of God, The Most Gracious, The Dispenser of Grace.');

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const HubIconBadge(
                icon: HubIcons.quran,
                size: 30,
                iconSize: 15,
                borderRadius: 9,
              ),
              const SizedBox(width: 9),
              Text(
                uiUrdu ? 'سورۃ الفاتحہ · ۱:۱' : 'Al-Faatiha · 1:1',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: goldTint,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: HubDesignTokens.parchmentRecess(isDark),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  uiUrdu ? 'انڈو پاک' : 'IndoPak',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: HubTypography.indopakFontFamily,
                fontFamilyFallback: HubTypography.arabicFontFallback,
                fontSize: arabicFontSize,
                height: 1.85,
                color: HubColors.textPrimary(isDark),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          if (showTranslation) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 0.8,
                    color: HubDesignTokens.parchmentBorder(isDark),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Transform.rotate(
                    angle: 0.785398,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: goldTint,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 0.8,
                    color: HubDesignTokens.parchmentBorder(isDark),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: Text(
                resolvedTranslation,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontSize: translationFontSize,
                  height: isUrdu ? 1.8 : 1.5,
                  color: HubColors.textSecondary(isDark),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
