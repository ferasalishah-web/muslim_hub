import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Full-page Eid al-Fitr / Eid al-Adha Sanctuary sub-page with canonical
/// [HubSegmentedTabBar] (`Celebration` & `Eid Salah Guide`), zero text cutouts,
/// and smooth animated transitions — built strictly on Muslim Hub's Warm
/// Obsidian Ink, Illuminated Antique Gold & Warm Alabaster Parchment design.
class EidCelebrationScreen extends StatefulWidget {
  const EidCelebrationScreen({super.key, required this.kind});

  final EidKind kind;

  @override
  State<EidCelebrationScreen> createState() => _EidCelebrationScreenState();
}

class _EidCelebrationScreenState extends State<EidCelebrationScreen> {
  static const String _takbeeratArabic =
      'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، لَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ وَلِلَّهِ الْحَمْدُ';

  static const String _taqabbalArabic = 'تَقَبَّلَ اللّٰهُ مِنَّا وَمِنْكُمْ';

  late final PageController _pageController = PageController();
  int _selectedTab = 0;
  final Set<int> _completedSunnahs = <int>{};
  bool _takbeeratCopied = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedTab) return;
    if (!isTestBinding) HapticFeedback.selectionClick();
    setState(() => _selectedTab = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleSunnah(int index) {
    if (!isTestBinding) HapticFeedback.selectionClick();
    setState(() {
      if (_completedSunnahs.contains(index)) {
        _completedSunnahs.remove(index);
      } else {
        _completedSunnahs.add(index);
      }
    });
  }

  Future<void> _copyTakbeerat(bool isUrdu) async {
    if (!isTestBinding) HapticFeedback.lightImpact();
    await Clipboard.setData(const ClipboardData(text: _takbeeratArabic));
    if (!mounted) return;
    setState(() => _takbeeratCopied = true);
    showHubToast(
      context,
      isUrdu ? 'تکبیرات کاپی ہو گئیں' : 'Takbeerat copied to clipboard',
    );
  }

  Future<void> _shareGreeting(bool isUrdu, bool isFitr) async {
    if (!isTestBinding) HapticFeedback.lightImpact();
    final text = isUrdu
        ? (isFitr
              ? 'عید الفطر مبارک! 🌙✨\nتَقَبَّلَ اللّٰهُ مِنَّا وَمِنْكُمْ\nاللہ تعالیٰ آپ کے روزے اور عبادات قبول فرمائے۔\n— Muslim Hub'
              : 'عید الاضحیٰ مبارک! 🌙✨\nتَقَبَّلَ اللّٰهُ مِنَّا وَمِنْكُمْ\nاللہ تعالیٰ آپ کی قربانی اور عبادات قبول فرمائے۔\n— Muslim Hub')
        : (isFitr
              ? 'Eid al-Fitr Mubarak! 🌙✨\nTaqabbal Allahu minna wa minkum — May Allah accept your fasting, prayers, and good deeds.\n— Shared via Muslim Hub'
              : 'Eid al-Adha Mubarak! 🌙✨\nTaqabbal Allahu minna wa minkum — May Allah accept your sacrifice, prayers, and devotion.\n— Shared via Muslim Hub');
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final isFitr = widget.kind == EidKind.fitr;
    final fontFamily = localizedFontFamily(context);
    final gold = HubColors.goldIcon(isDark);

    final pageTitle = isFitr
        ? (isUrdu ? 'عید الفطر' : 'Eid al-Fitr')
        : (isUrdu ? 'عید الاضحیٰ' : 'Eid al-Adha');

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: pageTitle,
        showBackButton: true,
        actions: [
          IconButton(
            tooltip: isUrdu ? 'عید مبارکباد شیئر کریں' : 'Share Eid Greeting',
            onPressed: () => _shareGreeting(isUrdu, isFitr),
            icon: Icon(
              CupertinoIcons.share,
              size: 20,
              color: HubColors.textPrimary(isDark),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: HubSegmentedTabBar(
              items: [
                isUrdu ? 'تکبیرات و سنتیں' : 'Celebration',
                isUrdu ? 'نمازِ عید گائیڈ' : 'Eid Salah Guide',
              ],
              selectedIndex: _selectedTab,
              onTabSelected: _selectTab,
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: PageView(
          controller: _pageController,
          physics: kHubScrollPhysics,
          onPageChanged: (index) {
            if (index != _selectedTab) {
              if (!isTestBinding) HapticFeedback.selectionClick();
              setState(() => _selectedTab = index);
            }
          },
          children: [
            _buildCelebrationTab(
              context: context,
              isDark: isDark,
              isUrdu: isUrdu,
              isFitr: isFitr,
              fontFamily: fontFamily,
              gold: gold,
            ),
            _EidSalahGuideTab(
              isDark: isDark,
              isUrdu: isUrdu,
              isFitr: isFitr,
              fontFamily: fontFamily,
              gold: gold,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCelebrationTab({
    required BuildContext context,
    required bool isDark,
    required bool isUrdu,
    required bool isFitr,
    required String fontFamily,
    required Color gold,
  }) {
    final hijriLabel = isFitr
        ? (isUrdu ? 'یکم تا ۳ شوال' : '1 – 3 Shawwal')
        : (isUrdu ? '۱۰ تا ۱۳ ذوالحجہ' : '10 – 13 Dhul-Hijjah');
    final mubarakHeading = isFitr
        ? (isUrdu ? 'عید الفطر مبارک' : 'Eid al-Fitr Mubarak')
        : (isUrdu ? 'عید الاضحیٰ مبارک' : 'Eid al-Adha Mubarak');
    final heroNote = isFitr
        ? (isUrdu
              ? 'اللہ تعالیٰ آپ کے روزے، تلاوت اور تمام نیک اعمال قبول فرمائے اور گھر کو برکتوں سے بھر دے۔'
              : 'May Allah accept your fasting, night prayers, and charity, and fill your home with peace and barakah.')
        : (isUrdu
              ? 'اللہ تعالیٰ آپ کی قربانی اور عبادات قبول فرمائے اور آپ کو حضرت ابراہیمؑ جیسا اخلاص عطا فرمائے۔'
              : 'May Allah accept your Qurbani and devotion, and grant you the sincerity and gratitude of Ibrahim (AS).');

    final sunnahs = isFitr
        ? <({IconData icon, String title, String subtitle})>[
            (
              icon: PhosphorIcons.drop,
              title: isUrdu ? 'غسل اور بہترین لباس' : 'Ghusl & Best Attire',
              subtitle: isUrdu
                  ? 'عید کی صبح غسل کریں، عمدہ لباس پہنیں اور خوشبو لگائیں'
                  : 'Take a ritual bath, wear your finest clothes, and apply itr',
            ),
            (
              icon: PhosphorIcons.sparkle,
              title: isUrdu
                  ? 'نماز سے پہلے طاق کھجوریں'
                  : 'Odd Number of Dates Before Salah',
              subtitle: isUrdu
                  ? 'عیدگاہ جانے سے پہلے ۱، ۳ یا ۵ کھجوریں کھانا سنت ہے'
                  : 'Break the morning with 1, 3, or 5 dates before Eid prayer',
            ),
            (
              icon: PhosphorIcons.handHeart,
              title: isUrdu ? 'صدقۂ فطر کی ادائیگی' : 'Give Zakat al-Fitr',
              subtitle: isUrdu
                  ? 'نمازِ عید سے پہلے فطرانہ ادا کریں تاکہ ہر گھر عید منا سکے'
                  : 'Complete Fitrana before Eid Salah so every family rejoices',
            ),
          ]
        : <({IconData icon, String title, String subtitle})>[
            (
              icon: PhosphorIcons.drop,
              title: isUrdu ? 'غسل اور بہترین لباس' : 'Ghusl & Best Attire',
              subtitle: isUrdu
                  ? 'عید کی صبح غسل کریں، صاف لباس پہنیں اور خوشبو لگائیں'
                  : 'Take a ritual bath, dress cleanly, and apply fragrance',
            ),
            (
              icon: PhosphorIcons.moonStars,
              title: isUrdu
                  ? 'نمازِ عید کے بعد ناشتہ'
                  : 'Eat After Eid Prayer',
              subtitle: isUrdu
                  ? 'عید الاضحیٰ کے دن نماز اور قربانی کے بعد کھانا مسنون ہے'
                  : 'Delay eating until returning from Eid Salah and Qurbani',
            ),
            (
              icon: PhosphorIcons.speakerHigh,
              title: isUrdu ? 'تکبیرِ تشریق' : 'Recite Takbeer Tashreeq',
              subtitle: isUrdu
                  ? '۹ ذوالحجہ فجر سے ۱۳ ذوالحجہ عصر تک ہر فرض نماز کے بعد پڑھیں'
                  : 'Recite once aloud after every Fard prayer until 13th Dhul-Hijjah Asr',
            ),
          ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          key: const PageStorageKey('eid_celebration_tab'),
          physics: kHubScrollPhysics,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          children: [
            // 1. Editorial Eid Greeting Hero Card
            HubEditorialCard(
              tone: HubEditorialTone.parchment,
              art: HubEditorialArt.lantern,
              borderRadius: HubSpacing.radiusHero,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: HubColors.goldSurface(isDark),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: HubColors.goldBorder(isDark),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      hijriLabel,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      _taqabbalArabic,
                      style: TextStyle(
                        fontFamily: HubTypography.arabicFontFamily,
                        fontFamilyFallback: HubTypography.arabicFontFallback,
                        fontSize: 22,
                        height: 1.6,
                        color: gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    mubarakHeading,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: isUrdu ? 0 : -0.4,
                      height: isUrdu ? 1.4 : 1.18,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    heroNote,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 13.5,
                      height: isUrdu ? 1.55 : 1.42,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HubSpacing.sectionGap),

            // 2. Takbeerat al-Eid Section
            HubSectionHeader(
              title: isUrdu ? 'تکبیراتِ عید' : 'Takbeerat al-Eid',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              trailing: HubTouchFeedback(
                onTap: () => _copyTakbeerat(isUrdu),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.goldSurface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _takbeeratCopied
                            ? Icons.check_rounded
                            : PhosphorIcons.copy,
                        size: 13,
                        color: gold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _takbeeratCopied
                            ? (isUrdu ? 'کاپی ہو گیا' : 'Copied')
                            : (isUrdu ? 'کاپی کریں' : 'Copy'),
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: HubSpacing.sectionHeaderGap),
            HubCard(
              onTap: () => _copyTakbeerat(isUrdu),
              borderRadius: HubSpacing.radiusHero,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      _takbeeratArabic,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: HubTypography.arabicFontFamily,
                        fontFamilyFallback: HubTypography.arabicFontFallback,
                        fontSize: 23,
                        height: 1.9,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(
                    height: 1,
                    thickness: 0.8,
                    color: HubColors.borderSubtle(isDark),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isUrdu
                        ? 'اللہ سب سے بڑا ہے، اللہ سب سے بڑا ہے، اللہ کے سوا کوئی معبود نہیں، اللہ سب سے بڑا ہے، اللہ سب سے بڑا ہے اور تمام تعریفیں اللہ ہی کے لیے ہیں۔'
                        : 'Allah is the Greatest, Allah is the Greatest. There is no deity worthy of worship except Allah. Allah is the Greatest, Allah is the Greatest, and all praise belongs to Allah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 12.5,
                      height: isUrdu ? 1.55 : 1.45,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HubSpacing.sectionGap),

            // 3. Interactive Eid Morning Sunnahs Checklist (Zero Text Cutouts)
            HubSectionHeader(
              title: isUrdu ? 'عید کی مسنون سنتیں' : 'Eid Morning Sunnahs',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              badgeLabel: '${_completedSunnahs.length}/${sunnahs.length}',
              badgeType: _completedSunnahs.length == sunnahs.length
                  ? HubBadgeType.success
                  : HubBadgeType.neutral,
            ),
            const SizedBox(height: HubSpacing.sectionHeaderGap),
            for (var i = 0; i < sunnahs.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _EidSunnahTile(
                key: ValueKey('eid_sunnah_$i'),
                icon: sunnahs[i].icon,
                title: sunnahs[i].title,
                subtitle: sunnahs[i].subtitle,
                isSelected: _completedSunnahs.contains(i),
                isDark: isDark,
                isUrdu: isUrdu,
                fontFamily: fontFamily,
                onTap: () => _toggleSunnah(i),
              ),
            ],

            const SizedBox(height: HubSpacing.sectionGap),

            // 4. Primary Action: Smoothly Glides to Tab 2 (Eid Salah Guide)
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: () => _selectTab(1),
                icon: const Icon(PhosphorIcons.bookOpen, size: 18),
                label: Text(
                  isUrdu ? 'نمازِ عید کا طریقہ دیکھیں' : 'Open Eid Salah Guide',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: HubDesignTokens.primaryButtonBg(isDark),
                  foregroundColor: HubDesignTokens.primaryButtonFg(isDark),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _shareGreeting(isUrdu, isFitr),
                icon: Icon(
                  CupertinoIcons.share,
                  size: 17,
                  color: HubColors.textPrimary(isDark),
                ),
                label: Text(
                  isUrdu ? 'عید مبارکباد شیئر کریں' : 'Share Eid Mubarak',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: HubColors.border(isDark),
                    width: 1.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-wrapping Eid Sunnah checklist card — zero truncation on any screen width.
class _EidSunnahTile extends StatelessWidget {
  const _EidSunnahTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.isDark,
    required this.isUrdu,
    required this.fontFamily,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final bool isDark;
  final bool isUrdu;
  final String fontFamily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gold = HubColors.goldIcon(isDark);
    final checkFg = isDark ? HubColors.offBlack : HubColors.offWhite;

    return HubCard(
      onTap: onTap,
      borderRadius: 16,
      backgroundColor: isSelected
          ? (isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4))
          : null,
      borderColor: isSelected ? HubColors.goldBorder(isDark) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HubIconBadge(
            icon: icon,
            size: 38,
            iconSize: 18,
            borderRadius: 11,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.45 : 1.25,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 12.5,
                    height: isUrdu ? 1.5 : 1.38,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? gold : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? gold
                      : HubColors.textMuted(isDark).withValues(alpha: 0.35),
                  width: 1.3,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded, size: 14, color: checkFg)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab 2: Animated Step-by-Step Eid Salah Guide for both Eid al-Fitr & Eid al-Adha.
class _EidSalahGuideTab extends StatelessWidget {
  const _EidSalahGuideTab({
    required this.isDark,
    required this.isUrdu,
    required this.isFitr,
    required this.fontFamily,
    required this.gold,
  });

  final bool isDark;
  final bool isUrdu;
  final bool isFitr;
  final String fontFamily;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final steps = <({
      String stepBadge,
      String title,
      String? arabic,
      String body,
    })>[
      (
        stepBadge: isUrdu ? 'قدم ۱ · نیت' : 'Step 1 · Niyyah',
        title: isFitr
            ? (isUrdu ? 'نمازِ عید الفطر کی نیت' : 'Intention for Eid al-Fitr')
            : (isUrdu ? 'نمازِ عید الاضحیٰ کی نیت' : 'Intention for Eid al-Adha'),
        arabic: 'نَوَيْتُ أَنْ أُصَلِّيَ رَكْعَتَيْ صَلَاةِ الْعِيدِ',
        body: isFitr
            ? (isUrdu
                  ? 'دل میں ۲ رکعت واجب نمازِ عید الفطر مع ۶ زائد تکبیروں کے امام کے پیچھے پڑھنے کی نیت کریں۔ اذان اور اقامت نہیں ہوتی۔'
                  : 'Make the intention in your heart to pray 2 Rak\'at of Eid al-Fitr Salah with 6 extra Takbeers behind the Imam. There is no Adhan or Iqamah.')
            : (isUrdu
                  ? 'دل میں ۲ رکعت واجب نمازِ عید الاضحیٰ مع ۶ زائد تکبیروں کے امام کے پیچھے پڑھنے کی نیت کریں۔ اذان اور اقامت نہیں ہوتی۔'
                  : 'Make the intention in your heart to pray 2 Rak\'at of Eid al-Adha Salah with 6 extra Takbeers behind the Imam. There is no Adhan or Iqamah.'),
      ),
      (
        stepBadge: isUrdu ? 'قدم ۲ · پہلی رکعت' : "Step 2 · Rak'at 1",
        title: isUrdu
            ? 'ثناء کے بعد ۳ زائد تکبیریں'
            : '3 Extra Takbeers After Sana',
        arabic: 'اللّٰهُ أَكْبَرُ',
        body: isUrdu
            ? 'تکبیرِ تحریمہ کے بعد ہاتھ باندھ کر ثناء پڑھیں۔ پھر امام کے ساتھ ۳ زائد تکبیریں کہیں: پہلی دو تکبیروں پر کانوں تک ہاتھ اٹھا کر چھوڑ دیں، اور تیسری تکبیر پر ہاتھ باندھ لیں۔ پھر امام سورۃ الفاتحہ اور سورت پڑھیں گے، اور رکوع و سجدہ مکمل کریں۔'
            : 'After Takbeer-e-Tahreema, fold your hands and recite Sana. Then say 3 extra Takbeers with the Imam: raise hands to ears and leave them at your sides on the 1st & 2nd, and fold them on the 3rd. The Imam then recites Al-Fatiha & a Surah, followed by Ruku and Sujood.',
      ),
      (
        stepBadge: isUrdu ? 'قدم ۳ · دوسری رکعت' : "Step 3 · Rak'at 2",
        title: isUrdu
            ? 'قراءت کے بعد ۳ زائد تکبیریں'
            : '3 Extra Takbeers Before Ruku',
        arabic: 'اللّٰهُ أَكْبَرُ',
        body: isUrdu
            ? 'دوسری رکعت میں امام پہلے سورۃ الفاتحہ اور سورت پڑھیں گے۔ قراءت کے بعد رکوع سے پہلے ۳ زائد تکبیریں کہیں اور تینوں بار کانوں تک ہاتھ اٹھا کر چھوڑ دیں۔ پھر چوتھی تکبیر (بغیر ہاتھ اٹھائے) کہہ کر رکوع میں جائیں اور تشہد و سلام کے ساتھ نماز مکمل کریں۔'
            : 'In the 2nd Rak\'at, the Imam recites Al-Fatiha and a Surah first. Before Ruku, say 3 extra Takbeers raising hands to ears and dropping them each time. On the 4th Takbeer (without raising hands), bow into Ruku and complete Sujood, Tashahhud, and Salam.',
      ),
      (
        stepBadge: isUrdu ? 'قدم ۴ · خطبہ اور دعا' : 'Step 4 · Khutbah & Dua',
        title: isUrdu
            ? 'خطبۂ عید خاموشی سے سنیں'
            : 'Listen to the Eid Khutbah',
        arabic: 'تَقَبَّلَ اللّٰهُ مِنَّا وَمِنْكُمْ',
        body: isFitr
            ? (isUrdu
                  ? 'نماز کے بعد خاموشی اور توجہ سے خطبۂ عید سنیں، دعا میں شریک ہوں، اور عیدگاہ سے واپسی پر راستہ تبدیل کر کے گھر آئیں۔'
                  : 'Remain seated to listen quietly to the Eid Khutbah, join the concluding Dua, greet fellow Muslims warmly, and take a different route home as practiced by the Prophet ﷺ.')
            : (isUrdu
                  ? 'نماز کے بعد خطبۂ عید سنیں، دعا کریں، پھر قربانی ادا کریں اور ۱۳ ذوالحجہ عصر تک ہر فرض نماز کے بعد تکبیرِ تشریق جاری رکھیں۔'
                  : 'Listen attentively to the Eid Khutbah, make Dua, proceed with Qurbani if applicable, and continue reciting Takbeer Tashreeq after every Fard prayer until Asr on 13th Dhul-Hijjah.'),
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          key: const PageStorageKey('eid_salah_guide_tab'),
          physics: kHubScrollPhysics,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          children: [
            // Overview Summary Banner
            HubEditorialCard(
              tone: HubEditorialTone.parchment,
              borderRadius: HubSpacing.radiusHero,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const HubIconBadge(
                    icon: PhosphorIcons.mosque,
                    size: 42,
                    iconSize: 20,
                    borderRadius: 12,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu
                              ? '۲ رکعت واجب · ۶ زائد تکبیریں'
                              : "2 Rak'at Wajib · 6 Extra Takbeers",
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isUrdu
                              ? 'باجماعت نماز · بغیر اذان اور بغیر اقامت'
                              : 'Prayed in congregation · No Adhan or Iqamah',
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 12.5,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HubSpacing.sectionGap),

            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _AnimatedGuideStepCard(
                index: i,
                stepBadge: steps[i].stepBadge,
                title: steps[i].title,
                arabic: steps[i].arabic,
                body: steps[i].body,
                isDark: isDark,
                isUrdu: isUrdu,
                fontFamily: fontFamily,
                gold: gold,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimatedGuideStepCard extends StatelessWidget {
  const _AnimatedGuideStepCard({
    required this.index,
    required this.stepBadge,
    required this.title,
    required this.arabic,
    required this.body,
    required this.isDark,
    required this.isUrdu,
    required this.fontFamily,
    required this.gold,
  });

  final int index;
  final String stepBadge;
  final String title;
  final String? arabic;
  final String body;
  final bool isDark;
  final bool isUrdu;
  final String fontFamily;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final durationMs = isTestBinding ? 0 : (260 + (index * 70));
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: isTestBinding ? 1.0 : 0.0, end: 1.0),
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 14),
          child: child,
        ),
      ),
      child: HubCard(
        borderRadius: HubSpacing.radiusHero,
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.goldSurface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    stepBadge,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: isUrdu ? 1.45 : 1.25,
                color: HubColors.textPrimary(isDark),
              ),
            ),
            if (arabic != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: HubColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: HubColors.borderSubtle(isDark),
                    width: 0.8,
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    arabic!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: HubTypography.arabicFontFamily,
                      fontFamilyFallback: HubTypography.arabicFontFallback,
                      fontSize: 22,
                      height: 1.7,
                      color: gold,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              body,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 13.5,
                height: isUrdu ? 1.6 : 1.5,
                color: HubColors.textSecondary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
