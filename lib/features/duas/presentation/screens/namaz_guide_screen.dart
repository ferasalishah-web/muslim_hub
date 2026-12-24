import 'package:flutter/cupertino.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_editorial_card.dart';
import 'package:muslim_hub/core/components/hub_icon_badge.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/models/worship_guide_models.dart';
import 'package:muslim_hub/data/static_data/namaz_prayers_data.dart';
import 'package:muslim_hub/data/static_data/worship_guides_data.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/worship_step_card.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class NamazGuideScreen extends StatefulWidget {
  const NamazGuideScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  State<NamazGuideScreen> createState() => _NamazGuideScreenState();
}

class _NamazGuideScreenState extends State<NamazGuideScreen> {
  double _arabicFontSize = 30.0;
  bool _showTransliteration = false;
  JanazahDeceasedType _janazahType = JanazahDeceasedType.adult;

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final playerVisible = QuranPlayerVisibility.of(context);
    final bottomPadding = quranPlayerAwareBottomPadding(
      context,
      playerVisible: playerVisible,
    );

    final salahSteps = _buildDailySalahSteps();
    final wuduSteps = _buildWuduSteps();

    return DefaultTabController(
      length: 4,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: HubAppBar(
          title: isUrdu ? 'نماز گائیڈ' : 'Namaz Guide',
          palette: palette,
          showBackButton: true,
          actions: [
            IconButton(
              key: const ValueKey('namaz_guide_display_settings'),
              tooltip: isUrdu ? 'نمائش کی ترتیبات' : 'Reading Display',
              icon: const Icon(PhosphorIcons.textAaBold, size: 20),
              color: HubColors.textPrimary(isDark),
              onPressed: () => WorshipDisplaySettingsSheet.show(
                context,
                initialFontSize: _arabicFontSize,
                initialShowTransliteration: _showTransliteration,
                onFontSizeChanged: (val) =>
                    setState(() => _arabicFontSize = val),
                onTransliterationChanged: (val) =>
                    setState(() => _showTransliteration = val),
              ),
            ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Builder(
                builder: (tabContext) {
                  final controller = DefaultTabController.of(tabContext);
                  return ListenableBuilder(
                    listenable: controller,
                    builder: (_, _) => HubSegmentedTabBar(
                      isScrollable: true,
                      items: [
                        isUrdu ? 'نماز' : 'Daily Salah',
                        isUrdu ? 'نمازِ جنازہ' : 'Funeral (Janazah)',
                        isUrdu ? 'وضو و طہارت' : 'Wudu & Purity',
                        isUrdu ? 'عیدین و خاص' : 'Eid & Special',
                      ],
                      selectedIndex: controller.index,
                      onTabSelected: controller.animateTo,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: TabBarView(
              physics: kHubScrollPhysics,
              children: [
                _DailySalahTab(
                  steps: salahSteps,
                  bottomPadding: bottomPadding,
                  palette: palette,
                  isUrdu: isUrdu,
                  arabicFontSize: _arabicFontSize,
                  showTransliteration: _showTransliteration,
                ),
                _JanazahTab(
                  bottomPadding: bottomPadding,
                  isUrdu: isUrdu,
                  arabicFontSize: _arabicFontSize,
                  showTransliteration: _showTransliteration,
                  janazahType: _janazahType,
                  onJanazahTypeChanged: (val) =>
                      setState(() => _janazahType = val),
                ),
                _WuduAndPurityTab(
                  wuduSteps: wuduSteps,
                  bottomPadding: bottomPadding,
                  isUrdu: isUrdu,
                  arabicFontSize: _arabicFontSize,
                  showTransliteration: _showTransliteration,
                ),
                _SpecialPrayersTab(
                  bottomPadding: bottomPadding,
                  isUrdu: isUrdu,
                  arabicFontSize: _arabicFontSize,
                  showTransliteration: _showTransliteration,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailySalahTab extends StatelessWidget {
  const _DailySalahTab({
    required this.steps,
    required this.bottomPadding,
    required this.palette,
    required this.isUrdu,
    required this.arabicFontSize,
    required this.showTransliteration,
  });

  final List<WorshipGuideStep> steps;
  final double bottomPadding;
  final SettingsPalette palette;
  final bool isUrdu;
  final double arabicFontSize;
  final bool showTransliteration;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const ValueKey('daily_salah_list'),
      physics: kHubScrollPhysics,
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPadding),
      itemCount: steps.length + 2,
      itemBuilder: (context, index) {
        final Widget item;
        if (index == 0) {
          item = Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _WuduTile(palette: palette, isUrdu: isUrdu),
          );
        } else if (index == 1) {
          item = Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RakatBreakdownStrip(isUrdu: isUrdu),
          );
        } else {
          final stepIndex = index - 2;
          item = Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: WorshipStepCard(
              key: ValueKey('namaz_guide_step_${stepIndex + 1}'),
              step: steps[stepIndex],
              number: stepIndex + 1,
              isUrdu: isUrdu,
              arabicFontSize: arabicFontSize,
              showTransliteration: showTransliteration,
            ),
          );
        }
        return index < 6
            ? HubStaggeredEntrance(index: index, child: item)
            : item;
      },
    );
  }
}

class _JanazahTab extends StatelessWidget {
  const _JanazahTab({
    required this.bottomPadding,
    required this.isUrdu,
    required this.arabicFontSize,
    required this.showTransliteration,
    required this.janazahType,
    required this.onJanazahTypeChanged,
  });

  final double bottomPadding;
  final bool isUrdu;
  final double arabicFontSize;
  final bool showTransliteration;
  final JanazahDeceasedType janazahType;
  final ValueChanged<JanazahDeceasedType> onJanazahTypeChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      key: const ValueKey('janazah_list'),
      physics: kHubScrollPhysics,
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPadding),
      itemCount: kJanazahSteps.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HubCard(
              padding: const EdgeInsets.all(14),
              borderRadius: HubSpacing.radiusLg,
              backgroundColor: HubColors.sagePrimary.withValues(alpha: 0.10),
              borderColor: HubColors.sagePrimary.withValues(alpha: 0.25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const HubBadge(
                        label: 'Fard Kifayah · 4 Takbeers',
                        type: HubBadgeType.success,
                      ),
                      const SizedBox(width: 8),
                      HubBadge(
                        label: isUrdu ? 'بغیر رکوع و سجدہ' : 'Standing Only',
                        type: HubBadgeType.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isUrdu
                        ? 'نمازِ جنازہ پوری طرح کھڑے ہو کر ادا کی جاتی ہے، اس میں رکوع اور سجدہ نہیں ہوتا۔'
                        : 'Salat al-Janazah is performed entirely standing behind the Imam with 4 Takbeers — there is no Ruku or Sujood.',
                    style: TextStyle(
                      color: HubColors.textSecondary(isDark),
                      fontFamily: isUrdu
                          ? urduFontFamily
                          : 'Urbanist',
                      fontSize: 13.5,
                      height: isUrdu ? 1.6 : 1.4,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final stepIndex = index - 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: WorshipStepCard(
            key: ValueKey('janazah_step_${stepIndex + 1}'),
            step: kJanazahSteps[stepIndex],
            number: stepIndex + 1,
            isUrdu: isUrdu,
            arabicFontSize: arabicFontSize,
            showTransliteration: showTransliteration,
            janazahType: janazahType,
            onJanazahTypeChanged: onJanazahTypeChanged,
          ),
        );
      },
    );
  }
}

class _WuduAndPurityTab extends StatelessWidget {
  const _WuduAndPurityTab({
    required this.wuduSteps,
    required this.bottomPadding,
    required this.isUrdu,
    required this.arabicFontSize,
    required this.showTransliteration,
  });

  final List<WorshipGuideStep> wuduSteps;
  final double bottomPadding;
  final bool isUrdu;
  final double arabicFontSize;
  final bool showTransliteration;

  @override
  Widget build(BuildContext context) {
    final allSteps = [...wuduSteps, ...kPurityEssentialSteps];
    return ListView.builder(
      key: const ValueKey('wudu_purity_list'),
      physics: kHubScrollPhysics,
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPadding),
      itemCount: allSteps.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WorshipStepCard(
          key: ValueKey('purity_step_${index + 1}'),
          step: allSteps[index],
          number: index + 1,
          isUrdu: isUrdu,
          arabicFontSize: arabicFontSize,
          showTransliteration: showTransliteration,
        ),
      ),
    );
  }
}

class _SpecialPrayersTab extends StatelessWidget {
  const _SpecialPrayersTab({
    required this.bottomPadding,
    required this.isUrdu,
    required this.arabicFontSize,
    required this.showTransliteration,
  });

  final double bottomPadding;
  final bool isUrdu;
  final double arabicFontSize;
  final bool showTransliteration;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const ValueKey('special_prayers_list'),
      physics: kHubScrollPhysics,
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPadding),
      itemCount: kSpecialPrayerSteps.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: WorshipStepCard(
            key: ValueKey('special_prayer_step_${index + 1}'),
            step: kSpecialPrayerSteps[index],
            number: index + 1,
            isUrdu: isUrdu,
            arabicFontSize: arabicFontSize,
            showTransliteration: showTransliteration,
          ),
        );
      },
    );
  }
}

class _RakatBreakdownStrip extends StatelessWidget {
  const _RakatBreakdownStrip({required this.isUrdu});

  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 68,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: kHubScrollPhysics,
        itemCount: kDailyRakatSummaries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = kDailyRakatSummaries[index];
          return HubCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            borderRadius: HubSpacing.radiusMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isUrdu ? item.nameUr : item.nameEn,
                  style: TextStyle(
                    color: HubColors.accentText(isDark),
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 12.5,
                    height: isUrdu ? 1.5 : 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isUrdu ? item.breakdownUr : item.breakdownEn,
                  style: TextStyle(
                    color: HubColors.textSecondary(isDark),
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 11.5,
                    height: isUrdu ? 1.5 : 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WuduTile extends StatelessWidget {
  const _WuduTile({required this.palette, required this.isUrdu});
  final SettingsPalette palette;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fontFamily = isUrdu ? urduFontFamily : 'Urbanist';

    return HubEditorialCard(
      key: const ValueKey('wudu_guide_tile'),
      tone: HubEditorialTone.parchment,
      borderRadius: HubSpacing.radiusCard,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.wuduProcedure),
      child: Row(
        children: [
          const HubIconBadge(
            icon: PhosphorIcons.drop,
            size: 40,
            iconSize: 19,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isUrdu ? 'وضو کا طریقہ' : 'Wudu Guide',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: HubColors.textPrimary(isDark),
                    fontFamily: fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.45 : 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isUrdu
                      ? 'نماز سے پہلے وضو کے مرحلہ وار طریقے'
                      : 'Step-by-step ablution before prayer',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: HubColors.textSecondary(isDark),
                    fontFamily: fontFamily,
                    fontSize: 12.5,
                    height: isUrdu ? 1.4 : 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            isUrdu
                ? CupertinoIcons.chevron_back
                : CupertinoIcons.chevron_forward,
            color: HubColors.textMuted(isDark),
            size: 16,
          ),
        ],
      ),
    );
  }
}

List<WorshipGuideStep> _buildWuduSteps() {
  return kWuduSteps
      .map(
        (step) => WorshipGuideStep(
          id: 'wudu_${step.step}',
          titleEn: step.titleEn,
          titleUr: step.titleUr,
          arabicText: step.arabicText,
          translationEn: step.descriptionEn,
          translationUr: step.descriptionUr,
        ),
      )
      .toList(growable: false);
}

List<WorshipGuideStep> _buildDailySalahSteps() {
  if (kNamazPrayers.isEmpty) return const [];
  final components = {
    for (final component in kNamazPrayers.first.components)
      component.id: component,
  };
  WorshipGuideStep step(
    String id,
    String englishTitle,
    String urduTitle,
    String englishTranslation, {
    String? badgeEn,
    String? badgeUr,
    HubBadgeType badgeType = HubBadgeType.neutral,
  }) {
    final comp = components[id]!;
    return WorshipGuideStep(
      id: id,
      titleEn: englishTitle,
      titleUr: urduTitle,
      arabicText: comp.arabicText,
      transliteration: comp.transliteration,
      translationEn: englishTranslation,
      translationUr: comp.urduTranslation ?? '',
      repeatCount: comp.repeatCount ?? 1,
      badgeEn: badgeEn,
      badgeUr: badgeUr,
      badgeType: badgeType,
    );
  }

  return [
    step(
      'takbeer',
      'Takbeer',
      'تکبیر',
      'Allah is the Greatest.',
      badgeEn: 'Qiyam · Standing',
      badgeUr: 'قیام',
      badgeType: HubBadgeType.success,
    ),
    step(
      'thana',
      'Sana',
      'ثناء',
      'Glory and praise are Yours, O Allah. Blessed is Your name, exalted is Your majesty, and there is no deity besides You.',
    ),
    step(
      'tauz',
      "Ta'awwuz",
      'تعوذ',
      'I seek refuge in Allah from Satan, the rejected.',
    ),
    step(
      'tasmiah',
      'Tasmiah',
      'تسمیہ',
      'In the name of Allah, the Most Compassionate, the Most Merciful.',
    ),
    step(
      'fatiha',
      'Al-Fatiha',
      'الفاتحہ',
      'All praise belongs to Allah, Lord of all worlds, the Most Compassionate, the Most Merciful, Master of the Day of Judgment. You alone we worship and You alone we ask for help. Guide us to the straight path, the path of those You have blessed, not those who earned anger nor those who went astray.',
    ),
    step('ameen', 'Aameen', 'آمین', 'O Allah, accept this prayer.'),
    step(
      'surah_ikhlas',
      'Al-Ikhlas',
      'الاخلاص',
      'Say: He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born, and none is comparable to Him.',
    ),
    step(
      'ruku',
      'Ruku',
      'رکوع',
      'Glory be to my Lord, the Magnificent.',
      badgeEn: 'Ruku · Bowing',
      badgeUr: 'رکوع',
      badgeType: HubBadgeType.warning,
    ),
    step(
      'qiyam_ruku',
      'Standing From Ruku',
      'رکوع سے قیام',
      'Allah hears the one who praises Him.',
    ),
    step(
      'response_qiyam',
      'Response',
      'جواب',
      'Our Lord, all praise belongs to You.',
    ),
    step(
      'sajdah_1',
      'First Sajdah',
      'پہلا سجدہ',
      'Glory be to my Lord, the Most High.',
      badgeEn: 'Sujood · Prostration',
      badgeUr: 'سجدہ',
      badgeType: HubBadgeType.success,
    ),
    step('jalsa_1', 'Jalsa', 'جلسہ', 'Allah is the Greatest.'),
    step(
      'sajdah_2',
      'Second Sajdah',
      'دوسرا سجدہ',
      'Glory be to my Lord, the Most High.',
    ),
    step(
      'second_rakat',
      'Second Raka - Standing',
      'دوسری رکعت کے لیے قیام',
      'Allah is the Greatest.',
      badgeEn: "Rak'at 2 · Qiyam",
      badgeUr: 'دوسری رکعت',
      badgeType: HubBadgeType.neutral,
    ),
    step(
      'fatiha_2',
      'Al-Fatiha',
      'الفاتحہ',
      'All praise belongs to Allah, Lord of all worlds, the Most Compassionate, the Most Merciful, Master of the Day of Judgment. You alone we worship and You alone we ask for help. Guide us to the straight path, the path of those You have blessed, not those who earned anger nor those who went astray.',
    ),
    step(
      'surah_ikhlas',
      'Al-Ikhlas',
      'الاخلاص',
      'Say: He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born, and none is comparable to Him.',
    ),
    step('ruku_2', 'Ruku', 'رکوع', 'Glory be to my Lord, the Magnificent.'),
    step(
      'qiyam_ruku_2',
      'Standing From Ruku',
      'رکوع سے قیام',
      'Allah hears the one who praises Him.',
    ),
    step(
      'response_qiyam_2',
      'Response',
      'جواب',
      'Our Lord, all praise belongs to You.',
    ),
    step(
      'sajdah_1_2',
      'First Sajdah',
      'پہلا سجدہ',
      'Glory be to my Lord, the Most High.',
    ),
    step('jalsa_2', 'Jalsa', 'جلسہ', 'Allah is the Greatest.'),
    step(
      'sajdah_2_2',
      'Second Sajdah',
      'دوسرا سجدہ',
      'Glory be to my Lord, the Most High.',
    ),
    step(
      'tashahhud',
      'Tashahhud',
      'تشہد',
      'All greetings, prayers, and pure words belong to Allah. Peace, mercy, and blessings of Allah be upon you, O Prophet. Peace be upon us and upon the righteous servants of Allah. I testify that there is no deity but Allah, and Muhammad ﷺ is His servant and messenger.',
      badgeEn: "Qa'dah · Sitting",
      badgeUr: 'قعدہ',
      badgeType: HubBadgeType.warning,
    ),
    step(
      'darood',
      'Darood Sharif',
      'درود شریف',
      'O Allah, send mercy and blessings upon Muhammad ﷺ and the family of Muhammad ﷺ as You sent mercy and blessings upon Ibrahim and the family of Ibrahim. Surely You are Praiseworthy and Glorious.',
    ),
    step(
      'dua',
      'Dua',
      'دعا',
      'O Allah, I seek refuge in You from the punishment of Hell, the punishment of the grave, the trials of life and death, and the evil trial of the Dajjal.',
    ),
    step(
      'salam_right',
      'Salam - Turn Right',
      'سلام - دائیں جانب',
      'Peace and the mercy of Allah be upon you.',
      badgeEn: 'Completion',
      badgeUr: 'اختتام',
      badgeType: HubBadgeType.success,
    ),
    step(
      'salam_left',
      'Salam - Turn Left',
      'سلام - بائیں جانب',
      'Peace and the mercy of Allah be upon you.',
    ),
  ];
}
