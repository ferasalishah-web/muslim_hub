import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_mushaf_download_card.dart';
import 'package:muslim_hub/features/quran/presentation/screens/read_quran_home_screen.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_daily_surahs_strip.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_resume_banner_card.dart';

/// Clean Editorial Quran Hub built strictly on Muslim Hub's current design
/// system (HubAppBar with professional subtitle, Deep Emerald & Warm Gold
/// Manuscript Resume card, Pearl-White Editions bento, Slim Offline strip,
/// and Daily Surahs quick-access).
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

  void _openReadQuranHome() {
    Navigator.of(context).push(
      HubPageRoute<void>(
        builder: (ctx) => ReadQuranHomeScreen(
          onBack: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
  }

  void _openHafiziIndex(int lastPage) {
    Navigator.of(context).pushNamed(
      AppRoutes.sixteenLineQuranIndex,
      arguments: {'page': lastPage, 'standalone': true},
    );
  }

  void _openSurahInMushaf(int surahNumber) {
    final page = HafiziQuranData.instance.surahStart(surahNumber).page;
    Navigator.of(context).pushNamed(
      AppRoutes.sixteenLineQuran,
      arguments: page,
    );
  }

  void _openListenQuranHome(List<SurahInfo> surahs) {
    final surahModels = surahs
        .map(
          (info) => Surah(
            surahNumber: info.number,
            name: info.name,
            englishName: info.englishName,
            englishNameTranslation: info.englishNameTranslation,
            revelationType: info.revelationType,
            ayahs: const [],
          ),
        )
        .toList(growable: false);
    Navigator.of(context).pushNamed(
      AppRoutes.listenQuranHome,
      arguments: ListenQuranArgs(surahModels),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final lastPage = ref.watch(sixteenLineLastPageProvider);
    final quranAsync = ref.watch(sixteenLineQuranProvider);
    final surahs = ref.watch(surahInfoProvider);
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((s) => s.isVisible),
    );

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'القرآن الکریم' : 'Holy Quran',
        subtitle: isUrdu
            ? 'تلاوت، ترجمہ اور ۱۶ سطری حافظی مصحف'
            : 'Read, listen, and reflect on the Quran',
        showBackButton: false,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              physics: kHubScrollPhysics,
              padding: EdgeInsets.fromLTRB(
                0,
                HubSpacing.sm,
                0,
                navigationScreenPlayerAwareBottomPadding(
                      playerVisible: playerVisible,
                    ) +
                    HubSpacing.xl,
              ),
              children: [
                // 1. Bespoke Manuscript Resume Tilawat Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ResumeTilawatCard(
                    lastPage: lastPage,
                    quran: quranAsync.value,
                    surahs: surahs,
                    isDark: isDark,
                    isUrdu: isUrdu,
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.sixteenLineQuran,
                        arguments: lastPage,
                      );
                    },
                  ),
                ),

                const SizedBox(height: HubSpacing.sectionGap),

                // 2. Quran Editions (Side-by-Side Pearl-White Bento)
                HubSectionHeader(
                  title: isUrdu ? 'قرآنی نسخے' : 'Editions',
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                const SizedBox(height: HubSpacing.sectionHeaderGap),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: QuranEditionCard(
                          title: isUrdu ? 'قرآن ریڈر' : 'Quran Reader',
                          subtitle: isUrdu
                              ? 'ترجمہ، تفسیر و تلاوت'
                              : 'Translation & Audio',
                          icon: HubIcons.quran,
                          onTap: _openReadQuranHome,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuranEditionCard(
                          title: isUrdu ? 'حافظی قرآن' : 'Hafizi Mushaf',
                          subtitle: isUrdu
                              ? '۱۶ سطری انڈو پاک مصحف'
                              : '16-Line Indo-Pak',
                          icon: HubIcons.mushaf,
                          onTap: () => _openHafiziIndex(lastPage),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 2b. Listen Quran Audio Library Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: HubCard(
                    onTap: () => _openListenQuranHome(surahs),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const HubIconBadge(
                          icon: PhosphorIcons.headphones,
                          size: 42,
                          iconSize: 20,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isUrdu ? 'تلاوتِ قرآن سنیں' : 'Listen Quran',
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: HubColors.textPrimary(isDark),
                                  height: isUrdu ? 1.45 : 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isUrdu
                                    ? '۱۱۴ سورتیں · مشہور قراء کی آواز میں آڈیو تلاوت'
                                    : '114 Surahs · 56+ Global Reciters',
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 12.5,
                                  color: HubColors.textSecondary(isDark),
                                  height: isUrdu ? 1.45 : 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isUrdu
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          size: 20,
                          color: HubColors.textMuted(isDark),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: HubSpacing.sectionGap),

                // 3. Daily Surahs Quick-Access Strip (promoted above download strip)
                QuranDailySurahsStrip(
                  onSelectSurah: _openSurahInMushaf,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),

                const SizedBox(height: HubSpacing.md),

                // 4. Slim Offline Mushaf Strip (auto-hides once complete)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: HafiziMushafDownloadCard(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bespoke Deep Emerald & Warm Gold Manuscript Resume card with delicate
/// geometric arch filigree, clean Title Case metadata, open normalized Arabic
/// Surah calligraphy, and Khatam completion progress.
class _ResumeTilawatCard extends StatelessWidget {
  const _ResumeTilawatCard({
    required this.lastPage,
    required this.quran,
    required this.surahs,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  final int lastPage;
  final HafiziQuranData? quran;
  final List<SurahInfo> surahs;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final surahNumber = quran?.surahForPage(lastPage) ?? 1;
    final juzNumber = quran?.juzForPage(lastPage) ?? 1;

    final surahTitle = isUrdu
        ? SurahNamesProvider.getUrduName(surahNumber)
        : (surahs.isNotEmpty && surahNumber <= surahs.length
            ? surahs[surahNumber - 1].englishName
            : 'Surah $surahNumber');

    final rawArabic = (surahs.isNotEmpty && surahNumber <= surahs.length)
        ? surahs[surahNumber - 1].name
        : '';

    final juzDisplay = juzNumber.toLocalizedNumber(context);
    final pageDisplay = lastPage.toLocalizedNumber(context);
    final progress = (lastPage / 548).clamp(0.01, 1.0);
    final percentDisplay = (progress * 100).round().toLocalizedNumber(context);

    return QuranResumeBannerCard(
      eyebrow: isUrdu
          ? 'حافظی قرآن · صفحہ $pageDisplay'
          : 'Hafizi Quran · Page $pageDisplay',
      title: surahTitle,
      subtitle: isUrdu
          ? 'پارہ $juzDisplay از ۳۰ · $percentDisplay%'
          : 'Juz $juzDisplay of 30 · $percentDisplay%',
      arabicTitle: rawArabic,
      progress: progress,
      onTap: onTap,
    );
  }
}

/// Crafted Pearl-White side-by-side edition card following Muslim Hub's exact
/// Emerald & Warm Gold design system (zero off-brand blue).
class QuranEditionCard extends StatelessWidget {
  const QuranEditionCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.tag,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String? tag;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final emerald = HubColors.accentText(isDark);

    return HubTouchFeedback(
      onTap: () {
        if (!isTestBinding) HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 15, 13, 14),
        decoration: BoxDecoration(
          color: HubColors.surface(isDark),
          borderRadius: BorderRadius.circular(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HubIconBadge(icon: icon),
                Icon(
                  HubIcons.chevron(context),
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: isUrdu ? 0 : -0.2,
                color: HubColors.textPrimary(isDark),
                height: isUrdu ? 1.45 : 1.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: HubColors.textSecondary(isDark),
                height: isUrdu ? 1.45 : 1.25,
              ),
            ),
            if (tag != null && tag!.isNotEmpty) ...[
              const SizedBox(height: 9),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: emerald.withValues(alpha: isDark ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tag!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: emerald,
                    height: isUrdu ? 1.35 : 1.15,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
