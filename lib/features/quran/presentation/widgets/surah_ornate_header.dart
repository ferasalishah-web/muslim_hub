import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Ornate Real-Mushaf Surah Header Cartouche.
/// Refactored to the minimal, light, humanized Muslim Hub visual architecture.
class SurahOrnateHeader extends StatelessWidget {
  const SurahOrnateHeader({
    super.key,
    required this.info,
    required this.onPlay,
    this.isPlaying = false,
  });

  final SurahInfo info;
  final VoidCallback onPlay;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isMakki = info.revelationType.toLowerCase().contains('meccan');
    final isAtTawba = info.number == 9;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- Main Muslim Hub Illustrated Surah Frame ---
          HubIllustratedHero(
            sceneType: HubSceneType.surahHeader,
            emeraldSignature: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            borderRadius: HubSpacing.radiusHero,
            child: Builder(
              builder: (ctx) {
                final hero = HubHeroPalette.of(ctx);
                return SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Surah Number & Revelation Medallion
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: hero.badgeBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hero.badgeBorder,
                            width: 0.9,
                          ),
                        ),
                        child: Text(
                          isUrdu
                              ? 'سورۃ ${info.number} • ${isMakki ? "مکی" : "مدنی"}'
                              : 'SURAH ${info.number} • ${isMakki ? "MAKKI" : "MADANI"}',
                          style: TextStyle(
                            color: hero.gold,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            height: isUrdu ? 1.5 : 1.2,
                            letterSpacing: isUrdu ? 0 : 1.2,
                            fontFamily: isUrdu
                                ? 'Noto Nastaliq Urdu'
                                : 'Urbanist',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Grand Majestic Arabic Surah Title
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          info.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: hero.arabic,
                            fontFamily: arabicFontFamily,
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            height: 1.65,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),

                      // Supporting Subtitle
                      Text(
                        isUrdu
                            ? '${SurahNamesProvider.getUrduName(info.number)} • ${SurahNamesProvider.getUrduMeaning(info.number)} (${info.numberOfAyahs} آیات)'
                            : '${info.englishName} • ${info.englishNameTranslation} (${info.numberOfAyahs} Ayahs)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: hero.secondary,
                          fontFamily:
                              isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                          fontSize: 13.5,
                          height: isUrdu ? 1.6 : 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Play / Recite Surah Tactile Action Pill
                      HubTouchFeedback(
                        onTap: onPlay,
                        borderRadius:
                            BorderRadius.circular(HubSpacing.radiusPill),
                        scaleFactor: 0.98,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: hero.ctaBg,
                            borderRadius:
                                BorderRadius.circular(HubSpacing.radiusPill),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: hero.isDark ? 0.20 : 0.10,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PhosphorIcon(
                                isPlaying
                                    ? PhosphorIcons.pauseFill
                                    : PhosphorIcons.playFill,
                                color: hero.ctaText,
                                size: 15,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isPlaying
                                    ? (isUrdu ? 'تلاوت روکیں' : 'Pause Surah')
                                    : (isUrdu ? 'سورة سنیں' : 'Recite Surah'),
                                style: TextStyle(
                                  color: hero.ctaText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: isUrdu
                                      ? 'Noto Nastaliq Urdu'
                                      : 'Urbanist',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // --- Calligraphic Bismillah Cartouche ---
          // Skip for At-Tawba (9) and Al-Faatiha (1 where Bismillah is Ayah 1)
          if (!isAtTawba && info.number != 1) ...[
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF141A18)
                      : const Color(0xFFF7FAF8),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? HubColors.goldAccent.withValues(alpha: 0.35)
                        : const Color(0xFFD97706).withValues(alpha: 0.25),
                    width: 1,
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: arabicFontFamily,
                      fontSize: 22,
                      height: 1.8,
                      color: isDark
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFF064E3B),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
