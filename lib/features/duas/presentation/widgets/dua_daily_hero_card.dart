import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';

/// Editorial Warm Parchment hero card spotlighting the Daily Supplication.
class DuaDailyHeroCard extends StatelessWidget {
  const DuaDailyHeroCard({
    super.key,
    required this.dua,
    required this.isDark,
    required this.isUrdu,
  });

  final DuaItem dua;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final primaryTitle = isUrdu && dua.titleUr.isNotEmpty
        ? dua.titleUr
        : dua.titleEn;
    final translationPreview = isUrdu && dua.urduTranslation.isNotEmpty
        ? dua.urduTranslation
        : dua.englishTranslation;
    final goldIcon = HubColors.goldIcon(isDark);
    final buttonBg = HubDesignTokens.primaryButtonBg(isDark);
    final buttonFg = HubDesignTokens.primaryButtonFg(isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubEditorialCard(
        tone: HubEditorialTone.parchment,
        borderRadius: HubSpacing.radiusHero,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        onTap: () {
          Navigator.of(context).push(
            HubPageRoute<void>(
              transition: HubRouteTransition.sharedAxis,
              builder: (_) => DuaDetailScreen(dua: dua),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Illuminated Antique Gold Eyebrow Pill
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.goldSurface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(HubIcons.duas, size: 13, color: goldIcon),
                      const SizedBox(width: 5),
                      Text(
                        isUrdu ? 'آج کی دعا' : 'Daily Supplication',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                          color: goldIcon,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Localized Primary Title
            Text(
              primaryTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                color: HubColors.textPrimary(isDark),
                fontSize: isUrdu ? 18.5 : 17.5,
                fontWeight: FontWeight.w800,
                height: isUrdu ? 1.45 : 1.25,
                letterSpacing: isUrdu ? 0 : -0.2,
              ),
            ),

            const SizedBox(height: 12),

            // Warm Obsidian / Ivory IndoPak Arabic Calligraphy
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: HubColors.surface(isDark).withValues(
                  alpha: isDark ? 0.65 : 0.72,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: HubDesignTokens.parchmentBorder(isDark),
                  width: 0.9,
                ),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  dua.cleanArabicText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: HubTypography.arabicFontFamily,
                    fontFamilyFallback: HubTypography.arabicFontFallback,
                    fontSize: 21,
                    height: 1.85,
                    color: isDark
                        ? const Color(0xFFF7F3EA)
                        : HubColors.lightTextPrimary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Translation Preview + Adaptive Warm Obsidian / Gold Read Pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    translationPreview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: isUrdu ? 13 : 12.5,
                      height: isUrdu ? 1.55 : 1.38,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: buttonBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isUrdu ? 'پڑھیے' : 'Read Dua',
                        style: TextStyle(
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: buttonFg,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        isUrdu
                            ? PhosphorIcons.arrowLeftBold
                            : PhosphorIcons.arrowRightBold,
                        size: 13.5,
                        color: buttonFg,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
