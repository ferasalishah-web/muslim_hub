import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/hub_art_primitives.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:muslim_hub/features/quran/presentation/screens/read_quran_home_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_mushaf_download_card.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';

/// The central Quran navigation sanctuary in Muslim Hub.
///
/// Features:
/// 1. Bespoke "Resume Reading" hero with authentic Islamic Tezhip manuscript artwork
///    ([HubIllustratedHero] with [HubSceneType.surahHeader]).
/// 2. Two primary professional quiet-luxury cards:
///    - **Tarjuma wali Quran**: The Holy Quran with Ayah-by-Ayah translations, Tafseer & Audio.
///    - **16-Line Indo-Pak Mushaf**: Authentic 5K Ultra HD scanned pages for Huffaz with offline caching.
class QuranHubScreen extends ConsumerStatefulWidget {
  const QuranHubScreen({super.key});

  @override
  ConsumerState<QuranHubScreen> createState() => _QuranHubScreenState();
}

class _QuranHubScreenState extends ConsumerState<QuranHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref.read(reciterImageServiceProvider).syncAllRecitersInBackground(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final lastPage = ref.watch(sixteenLineLastPageProvider);
    final quranAsync = ref.watch(sixteenLineQuranProvider);
    final surahs = ref.watch(surahInfoProvider);

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'القرآن الکریم' : 'The Holy Quran',
        subtitle: isUrdu
            ? 'قرآن کریم کی تلاوت، ترجمہ اور مصاحف'
            : 'Read, listen, and reflect on the Qur\'an',
        showBackButton: false,
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: HubSpacing.lg,
            vertical: HubSpacing.sm,
          ),
          children: [
            // 1. Bespoke Resume Reading Hero Card with Imperial Tezhip Artwork
            HubStaggeredEntrance(
              index: 0,
              child: _ResumeReadingHero(
                lastPage: lastPage,
                quran: quranAsync.value,
                surahs: surahs,
                isDark: isDark,
                isUrdu: isUrdu,
              ),
            ),
            const SizedBox(height: HubSpacing.xl),

            // Clean Minimalist Section Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                isUrdu ? 'قرآنی نسخے اور مطالعہ' : 'Quran Editions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: isUrdu ? 1.55 : 1.25,
                  letterSpacing: isUrdu ? 0 : -0.2,
                  color: HubColors.textPrimary(isDark),
                  fontFamily: localizedFontFamily(context),
                ),
              ),
            ),
            const SizedBox(height: HubSpacing.smCompact),

            // 2. Card 1: Tarjuma wali Quran
            HubStaggeredEntrance(
              index: 1,
              child: QuranEditionCard(
                title: isUrdu
                    ? 'القرآن الکریم (ترجمہ و تفسیر)'
                    : 'Holy Quran & Audio',
                subtitle: isUrdu
                    ? 'آیت بہ آیت ترجمہ، تفسیر اور معروف قراء کی تلاوت'
                    : 'Ayah-by-ayah Urdu & English translation with Tafseer',
                badge: isUrdu ? 'ترجمہ و تلاوت' : 'Audio Recitation · Tafseer',
                badgeColor: const Color(0xFF0284C7),
                primaryAccent: const Color(0xFF0284C7),
                icon: FlutterIslamicIcons.quran,
                tags: const [],
                onTap: () {
                  Navigator.of(context).push(
                    HubPageRoute<void>(
                      builder: (ctx) => ReadQuranHomeScreen(
                        onBack: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: HubSpacing.smCompact),

            // 3. Card 2: Hafizi Quran (16-Line Indo-Pak Mushaf)
            HubStaggeredEntrance(
              index: 2,
              child: QuranEditionCard(
                title: HafiziQuranLabels.title(context),
                subtitle: isUrdu
                    ? 'روایتی ۱۶ سطری مصحف — سبق، سبقی اور منزل'
                    : '16-line Indo-Pak Mushaf with Sabaq, Sabqi & Manzil',
                badge: isUrdu ? 'آف لائن مطالعہ · نائٹ موڈ' : 'Offline Pages · Night Mode',
                badgeColor: HubColors.sagePrimary,
                primaryAccent: HubColors.sagePrimary,
                icon: FlutterIslamicIcons.solidQuran2,
                tags: const [],
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.sixteenLineQuranIndex,
                    arguments: {'page': lastPage, 'standalone': true},
                  );
                },
              ),
            ),
            const SizedBox(height: HubSpacing.md),

            // 4. One-Time Lifetime Offline 16-Line Mushaf Download Card
            const HubStaggeredEntrance(
              index: 3,
              child: HafiziMushafDownloadCard(),
            ),
            const SizedBox(height: HubSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

/// Bespoke Resume Tilawat card rendered on top of Muslim Hub's
/// imperial Islamic Tezhip manuscript frontispiece vector illustration.
class _ResumeReadingHero extends StatelessWidget {
  const _ResumeReadingHero({
    required this.lastPage,
    required this.quran,
    required this.surahs,
    required this.isDark,
    required this.isUrdu,
  });

  final int lastPage;
  final HafiziQuranData? quran;
  final List<SurahInfo> surahs;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final surahNumber = quran?.surahForPage(lastPage) ?? 1;
    final juzNumber = quran?.juzForPage(lastPage) ?? 1;

    final surahTitle = isUrdu
        ? SurahNamesProvider.getUrduName(surahNumber)
        : (surahs.isNotEmpty && surahNumber <= surahs.length
            ? surahs[surahNumber - 1].englishName
            : 'Surah $surahNumber');

    final surahArabic = (surahs.isNotEmpty && surahNumber <= surahs.length)
        ? surahs[surahNumber - 1].name
        : '';

    final juzDisplay = juzNumber.toLocalizedNumber(context);
    final pageDisplay = lastPage.toLocalizedNumber(context);
    final progress = (lastPage / 548).clamp(0.01, 1.0);

    return HubTouchFeedback(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.sixteenLineQuran,
          arguments: lastPage,
        );
      },
      borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
      scaleFactor: 0.98,
      child: HubIllustratedHero(
        sceneType: HubSceneType.surahHeader,
        emeraldSignature: true,
        borderRadius: HubSpacing.radiusHero,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Builder(
          builder: (ctx) {
            final hero = HubHeroPalette.of(ctx);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left Zone: Manuscript Typography & Reading Progress
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isUrdu
                            ? 'حفظی قرآن · صفحہ $pageDisplay'
                            : 'HAFIZI QURAN · PAGE $pageDisplay',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: isUrdu ? 0 : 1.0,
                          height: isUrdu ? 1.45 : 1.2,
                          color: hero.gold,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Surah Title
                      Text(
                        surahTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: isUrdu ? 1.45 : 1.15,
                          letterSpacing: isUrdu ? 0 : -0.4,
                          color: hero.primary,
                          fontFamily: localizedFontFamily(context),
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Reading Position Subtitle
                      Text(
                        isUrdu
                            ? 'پارہ $juzDisplay از ۳۰'
                            : 'Juz $juzDisplay of 30',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: isUrdu ? 1.5 : 1.25,
                          color: hero.secondary,
                          fontFamily: localizedFontFamily(context),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Sleek Khatam Progress Track
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SizedBox(
                          height: 3.5,
                          width: 148,
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: hero.primary.withValues(
                              alpha: 0.14,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              hero.gold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Clean Tilawat CTA
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7.5,
                          ),
                          decoration: BoxDecoration(
                            color: hero.ctaBg,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isUrdu ? 'تلاوت جاری رکھیں' : 'Continue Tilawat',
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 12,
                                  height: isUrdu ? 1.45 : 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: hero.ctaText,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Icon(
                                isUrdu
                                    ? Icons.arrow_back_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 14,
                                color: hero.ctaText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Right Zone: Dedicated Architectural Illuminated Mihrab Arch Vignette
                if (surahArabic.isNotEmpty)
                  _MihrabCalligraphyVignette(
                    surahArabic: surahArabic,
                    surahNumber: surahNumber,
                    isDark: isDark,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A dedicated architectural Islamic Mihrab vignette framing the Surah Arabic calligraphy.
class _MihrabCalligraphyVignette extends StatelessWidget {
  final String surahArabic;
  final int surahNumber;
  final bool isDark;

  const _MihrabCalligraphyVignette({
    required this.surahArabic,
    required this.surahNumber,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      height: 116,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Full-Power CustomPainter Illuminated Mihrab Arch
          Positioned.fill(
            child: CustomPaint(
              painter: _MihrabArchPainter(isDark: isDark),
            ),
          ),

          // 2. Beautifully Cradled Sacred Arabic Calligraphy
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                surahArabic,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: arabicFontFamily,
                  fontSize: 22,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFF0B3B2E),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter rendering a mathematical Islamic pointed horseshoe arch with dual borders.
class _MihrabArchPainter extends CustomPainter {
  final bool isDark;
  const _MihrabArchPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final gold = isDark ? const Color(0xFFFDE68A) : const Color(0xFFD97706);
    final primary = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);

    HubArtPrimitives.drawMihrabNiche(
      canvas,
      Rect.fromLTWH(2, 4, size.width - 4, size.height - 8),
      gold: gold,
      primary: primary,
      isDark: isDark,
    );
  }

  @override
  bool shouldRepaint(covariant _MihrabArchPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Minimal, crafted card for primary Qur'an editions without decorative neon bars.
class QuranEditionCard extends StatelessWidget {
  const QuranEditionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.primaryAccent,
    required this.icon,
    required this.tags,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final Color primaryAccent;
  final IconData icon;
  final List<String> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final adaptiveAccent = primaryAccent == HubColors.sagePrimary
        ? HubColors.accentText(isDark)
        : (isDark ? const Color(0xFF38BDF8) : primaryAccent);

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: HubColors.surface(isDark),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: HubColors.borderSubtle(isDark),
            width: 0.9,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: adaptiveAccent.withValues(alpha: isDark ? 0.14 : 0.09),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: adaptiveAccent.withValues(alpha: isDark ? 0.28 : 0.18),
                  width: 0.8,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: adaptiveAccent,
                size: 21,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: isUrdu ? 0 : -0.2,
                      color: HubColors.textPrimary(isDark),
                      fontFamily: fontFamily,
                      height: isUrdu ? 1.45 : 1.25,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: isUrdu ? 1.5 : 1.35,
                      color: HubColors.textSecondary(isDark),
                      fontFamily: fontFamily,
                    ),
                  ),
                  if (badge.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: isUrdu ? 1.4 : 1.2,
                        color: adaptiveAccent,
                        fontFamily: fontFamily,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isUrdu
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              size: 18,
              color: HubColors.textMuted(isDark),
            ),
          ],
        ),
      ),
    );
  }
}
