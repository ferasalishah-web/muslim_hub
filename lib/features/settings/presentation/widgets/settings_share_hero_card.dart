import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:share_plus/share_plus.dart';

/// A minimal, light, humanized Sadaqah Jariyah share card designed for Muslim Hub.
/// Replaces generic AI gradients with quiet-luxury vector illustration and crisp typography.
class SettingsShareHeroCard extends ConsumerWidget {
  const SettingsShareHeroCard({super.key});

  Future<void> _shareApp(WidgetRef ref) async {
    ref.read(analyticsServiceProvider).logSettingsShareAppTapped();
    await SharePlus.instance.share(
      ShareParams(
        uri: playStoreUri,
        subject: 'Muslim Hub - Your Daily Spiritual Sanctuary',
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return HubTouchFeedback(
      onTap: () => _shareApp(ref),
      borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
      scaleFactor: 0.98,
      child: HubIllustratedHero(
        sceneType: HubSceneType.sadaqahJariyah,
        emeraldSignature: true,
        padding: const EdgeInsets.all(HubSpacing.md),
        borderRadius: HubSpacing.radiusHero,
        child: Builder(
          builder: (ctx) {
            final hero = HubHeroPalette.of(ctx);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Row: SADAQAH JARIYAH badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: hero.badgeBg,
                        borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                        border: Border.all(
                          color: hero.badgeBorder,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: hero.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isUrdu ? 'صدقہ جاریہ' : 'SADAQAH JARIYAH',
                            style: TextStyle(
                              color: hero.gold,
                              fontFamily: localizedFontFamily(context),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              height: isUrdu ? 1.5 : 1.2,
                              letterSpacing: isUrdu ? 0 : 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Sacred Arabic Hadith
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    '«مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ»',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: hero.arabic,
                      fontFamily: arabicFontFamily,
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                      height: 1.7,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Translation
                Text(
                  isUrdu
                      ? 'جس نے کسی نیکی کی رہنمائی کی، اسے نیکی کرنے والے کے برابر اجر ملے گا۔'
                      : '“Whoever guides someone to goodness will have a reward like the one who did it.”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: hero.secondary,
                    fontFamily: localizedFontFamily(context),
                    fontSize: 13,
                    height: isUrdu ? 1.65 : 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 10),

                // Reference chip
                Text(
                  isUrdu ? '— صحیح مسلم: 1893' : '— Sahih Muslim: 1893',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: hero.gold,
                    fontFamily: localizedFontFamily(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.55 : 1.25,
                    letterSpacing: isUrdu ? 0 : 0.4,
                  ),
                ),

                const SizedBox(height: 16),

                // Share Button
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 46),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: hero.ctaBg,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: hero.isDark ? 0.20 : 0.10,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.share_rounded,
                          color: hero.ctaText,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            isUrdu ? 'مسلم ہب شیئر کریں' : 'Share Muslim Hub',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: hero.ctaText,
                              fontFamily: localizedFontFamily(context),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: isUrdu ? 1.55 : 1.25,
                              letterSpacing: isUrdu ? 0 : 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isUrdu
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          color: hero.ctaText,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
