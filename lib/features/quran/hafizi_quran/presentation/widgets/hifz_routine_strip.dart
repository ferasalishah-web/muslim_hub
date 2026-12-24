import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hifz_routine_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Minimalist, interactive Sabaq · Sabqi · Manzil routine strip shown inside
/// the standalone Hafizi Quran screen.
class HifzRoutineStrip extends ConsumerWidget {
  const HifzRoutineStrip({
    super.key,
    required this.quran,
    required this.currentPage,
    required this.palette,
    required this.onOpenPage,
  });

  final HafiziQuranData quran;
  final int currentPage;
  final SettingsPalette palette;
  final ValueChanged<int> onOpenPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final routine = ref.watch(hifzRoutineProvider);

    final sabqiRange = routine.sabqiRangeFor(quran);
    final manzilPage = routine.manzilTargetPage(quran);
    final manzilSection = routine.activeManzilSection;

    final sabaqColor = isDark
        ? const Color(0xFF34D399)
        : const Color(0xFF059669);
    final sabqiColor = isDark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF2563EB);
    final manzilColor = isDark
        ? const Color(0xFFFBBF24)
        : const Color(0xFFD97706);

    final sabaqSummary = routine.sabaqPage != null
        ? context.loc.sixteenLinePageNumber(
            routine.sabaqPage!.toLocalizedNumber(context),
          )
        : (isUrdu ? 'سبق سیٹ کریں' : 'Set lesson');

    final sabqiSummary = sabqiRange != null
        ? (sabqiRange.startPage == sabqiRange.endPage
            ? context.loc.sixteenLinePageNumber(
                sabqiRange.startPage.toLocalizedNumber(context),
              )
            : (isUrdu
                ? 'ورق ${sabqiRange.startPage.toLocalizedNumber(context)}–${sabqiRange.endPage.toLocalizedNumber(context)}'
                : 'pp. ${sabqiRange.startPage}–${sabqiRange.endPage}'))
        : (isUrdu ? 'جاری پارہ' : 'Current Juz');

    final manzilSummary = manzilPage != null
        ? (manzilSection != null && routine.manzilCustomPage == null
            ? (isUrdu
                ? 'دن ${manzilSection.dayNumber.toLocalizedNumber(context)} · ورق ${manzilSection.startPage.toLocalizedNumber(context)}'
                : 'Day ${manzilSection.dayNumber} · p. ${manzilSection.startPage}')
            : context.loc.sixteenLinePageNumber(
                manzilPage.toLocalizedNumber(context),
              ))
        : (isUrdu ? '۷ روزہ دور' : '7-Day Cycle');

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: _PillarCard(
              key: const ValueKey('hifz-pillar-sabaq'),
              title: isUrdu ? 'سبق' : 'Sabaq',
              summary: sabaqSummary,
              isConfigured: routine.sabaqPage != null,
              isDoneToday: routine.isSabaqDoneToday(),
              accentColor: sabaqColor,
              icon: Icons.menu_book_rounded,
              palette: palette,
              isUrdu: isUrdu,
              onTap: () {
                if (routine.sabaqPage != null) {
                  onOpenPage(routine.sabaqPage!);
                } else {
                  HifzRoutineSheet.show(
                    context,
                    initialTab: HafizBookmarkType.sabaq,
                    quran: quran,
                    currentPage: currentPage,
                    onOpenPage: onOpenPage,
                  );
                }
              },
              onManageTap: () => HifzRoutineSheet.show(
                context,
                initialTab: HafizBookmarkType.sabaq,
                quran: quran,
                currentPage: currentPage,
                onOpenPage: onOpenPage,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _PillarCard(
              key: const ValueKey('hifz-pillar-sabqi'),
              title: isUrdu ? 'سبقی' : 'Sabqi',
              summary: sabqiSummary,
              isConfigured: sabqiRange != null,
              isDoneToday: routine.isSabqiDoneToday(),
              accentColor: sabqiColor,
              icon: Icons.history_edu_rounded,
              palette: palette,
              isUrdu: isUrdu,
              onTap: () {
                if (sabqiRange != null) {
                  onOpenPage(sabqiRange.startPage);
                } else {
                  HifzRoutineSheet.show(
                    context,
                    initialTab: HafizBookmarkType.sabqi,
                    quran: quran,
                    currentPage: currentPage,
                    onOpenPage: onOpenPage,
                  );
                }
              },
              onManageTap: () => HifzRoutineSheet.show(
                context,
                initialTab: HafizBookmarkType.sabqi,
                quran: quran,
                currentPage: currentPage,
                onOpenPage: onOpenPage,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _PillarCard(
              key: const ValueKey('hifz-pillar-manzil'),
              title: isUrdu ? 'منزل' : 'Manzil',
              summary: manzilSummary,
              isConfigured: manzilPage != null,
              isDoneToday: routine.isManzilDoneToday(),
              accentColor: manzilColor,
              icon: Icons.workspace_premium_rounded,
              palette: palette,
              isUrdu: isUrdu,
              onTap: () {
                if (manzilPage != null) {
                  onOpenPage(manzilPage);
                } else {
                  HifzRoutineSheet.show(
                    context,
                    initialTab: HafizBookmarkType.manzil,
                    quran: quran,
                    currentPage: currentPage,
                    onOpenPage: onOpenPage,
                  );
                }
              },
              onManageTap: () => HifzRoutineSheet.show(
                context,
                initialTab: HafizBookmarkType.manzil,
                quran: quran,
                currentPage: currentPage,
                onOpenPage: onOpenPage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    super.key,
    required this.title,
    required this.summary,
    required this.isConfigured,
    required this.isDoneToday,
    required this.accentColor,
    required this.icon,
    required this.palette,
    required this.isUrdu,
    required this.onTap,
    required this.onManageTap,
  });

  final String title;
  final String summary;
  final bool isConfigured;
  final bool isDoneToday;
  final Color accentColor;
  final IconData icon;
  final SettingsPalette palette;
  final bool isUrdu;
  final VoidCallback onTap;
  final VoidCallback onManageTap;

  @override
  Widget build(BuildContext context) {
    final font = localizedFontFamily(context);
    return HubTouchFeedback(
      onTap: onTap,
      onLongPress: onManageTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isConfigured
                ? accentColor.withValues(alpha: 0.36)
                : palette.divider,
            width: 0.9,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 13.5,
                  color: isConfigured ? accentColor : palette.subtitle,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: font,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: isUrdu ? 1.45 : 1.2,
                      color: isConfigured ? accentColor : palette.title,
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onManageTap,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      isDoneToday
                          ? Icons.check_circle_rounded
                          : Icons.tune_rounded,
                      size: 13.5,
                      color: isDoneToday
                          ? accentColor
                          : palette.subtitle.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: font,
                fontSize: 11,
                fontWeight: isConfigured ? FontWeight.w600 : FontWeight.w400,
                height: isUrdu ? 1.45 : 1.2,
                color: isConfigured ? palette.title : palette.subtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Humanized interactive bottom sheet for managing Sabaq, Sabqi, and Manzil.
class HifzRoutineSheet extends ConsumerStatefulWidget {
  const HifzRoutineSheet({
    super.key,
    required this.initialTab,
    required this.quran,
    required this.currentPage,
    required this.onOpenPage,
  });

  final HafizBookmarkType initialTab;
  final HafiziQuranData quran;
  final int currentPage;
  final ValueChanged<int> onOpenPage;

  static Future<void> show(
    BuildContext context, {
    required HafizBookmarkType initialTab,
    required HafiziQuranData quran,
    required int currentPage,
    required ValueChanged<int> onOpenPage,
  }) {
    final isUrdu = isUrduLocale(context);
    return HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'حفظ کا روزانہ معمول' : 'Daily Hifz Routine',
      subtitle: isUrdu
          ? 'سبق، سبقی اور منزل کی منظم ترتیب'
          : 'Sabaq, Sabqi & Manzil tracker',
      child: HifzRoutineSheet(
        initialTab: initialTab,
        quran: quran,
        currentPage: currentPage,
        onOpenPage: onOpenPage,
      ),
    );
  }

  @override
  ConsumerState<HifzRoutineSheet> createState() => _HifzRoutineSheetState();
}

class _HifzRoutineSheetState extends ConsumerState<HifzRoutineSheet> {
  late HafizBookmarkType _activeTab = widget.initialTab == HafizBookmarkType.general
      ? HafizBookmarkType.sabaq
      : widget.initialTab;
  late final TextEditingController _pageInput;

  @override
  void initState() {
    super.initState();
    _pageInput = TextEditingController(text: '${widget.currentPage}');
  }

  @override
  void dispose() {
    _pageInput.dispose();
    super.dispose();
  }

  String _surahNameFor(BuildContext context, int page) {
    final isUrdu = isUrduLocale(context);
    final surahs = ref.read(surahInfoProvider);
    final surahNum = widget.quran.surahForPage(page);
    if (isUrdu) return SurahNamesProvider.getUrduName(surahNum);
    if (surahs.isNotEmpty && surahNum <= surahs.length) {
      return surahs[surahNum - 1].englishName;
    }
    return 'Surah $surahNum';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final font = localizedFontFamily(context);
    final routine = ref.watch(hifzRoutineProvider);
    final notifier = ref.read(hifzRoutineProvider.notifier);

    final tabs = [
      (HafizBookmarkType.sabaq, isUrdu ? 'سبق' : 'Sabaq'),
      (HafizBookmarkType.sabqi, isUrdu ? 'سبقی' : 'Sabqi'),
      (HafizBookmarkType.manzil, isUrdu ? 'منزل' : 'Manzil'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Unified Warm Parchment Selector Tabs
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF161513)
                  : const Color(0xFFF3EDE2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: HubColors.borderSubtle(isDark)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: HubTouchFeedback(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _activeTab = tabs[i].$1);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _activeTab == tabs[i].$1
                              ? HubDesignTokens.primaryButtonBg(isDark)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          tabs[i].$2,
                          style: TextStyle(
                            fontFamily: font,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: isUrdu ? 1.4 : 1.2,
                            color: _activeTab == tabs[i].$1
                                ? HubDesignTokens.primaryButtonFg(isDark)
                                : HubColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_activeTab == HafizBookmarkType.sabaq)
            _buildSabaqBody(context, routine, notifier, isDark, isUrdu, font)
          else if (_activeTab == HafizBookmarkType.sabqi)
            _buildSabqiBody(context, routine, notifier, isDark, isUrdu, font)
          else
            _buildManzilBody(context, routine, notifier, isDark, isUrdu, font),
        ],
      ),
    );
  }

  Widget _buildSabaqBody(
    BuildContext context,
    HifzRoutineState routine,
    HifzRoutineNotifier notifier,
    bool isDark,
    bool isUrdu,
    String font,
  ) {
    final activePage = routine.sabaqPage;
    final doneToday = routine.isSabaqDoneToday();
    final surahName = activePage != null ? _surahNameFor(context, activePage) : null;
    final juzNum = activePage != null ? widget.quran.juzForPage(activePage) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoBanner(
          isDark: isDark,
          isUrdu: isUrdu,
          font: font,
          title: activePage != null
              ? '${isUrdu ? 'موجودہ سبق' : 'Current Lesson'}: ${context.loc.sixteenLinePageNumber(activePage.toLocalizedNumber(context))}'
              : (isUrdu ? 'نیا سبق شروع کریں' : 'Set Today\'s New Lesson'),
          description: activePage != null
              ? '$surahName · ${context.loc.juz} ${juzNum!.toLocalizedNumber(context)}'
              : (isUrdu
                  ? 'جو صفحہ آج یاد کرنا ہے اسے منتخب کریں؛ مکمل ہونے پر سبق خود اگلے صفحے پر بڑھ جائے گا۔'
                  : 'Pin the page you are memorizing today. Completing it advances Sabaq automatically.'),
          doneToday: doneToday,
        ),
        const SizedBox(height: 12),
        Text(
          isUrdu ? 'روزانہ سبق کا ہدف (صفحات)' : 'Daily Sabaq Target (Pages)',
          style: TextStyle(
            fontFamily: font,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: HubColors.textSecondary(isDark),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final goal in [1, 2, 3]) ...[
              if (goal > 1) const SizedBox(width: 8),
              Expanded(
                child: HubTouchFeedback(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.setDailyTargetPages(goal);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: routine.dailyTargetPages == goal
                          ? HubDesignTokens.primaryButtonBg(isDark)
                          : (isDark
                                ? const Color(0xFF161513)
                                : const Color(0xFFFFFFFF)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: routine.dailyTargetPages == goal
                            ? HubDesignTokens.primaryButtonBg(isDark)
                            : HubColors.borderSubtle(isDark),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isUrdu
                          ? '${goal.toLocalizedNumber(context)} صفحہ'
                          : '$goal ${goal == 1 ? 'page' : 'pages'}',
                      style: TextStyle(
                        fontFamily: font,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: routine.dailyTargetPages == goal
                            ? HubDesignTokens.primaryButtonFg(isDark)
                            : HubColors.textPrimary(isDark),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _PagePinRow(
          controller: _pageInput,
          currentPage: widget.currentPage,
          maxPages: widget.quran.pageCount,
          isDark: isDark,
          isUrdu: isUrdu,
          font: font,
          onPinPage: (p) async {
            await notifier.setSabaqPage(
              p,
              surahName: _surahNameFor(context, p),
              juzNumber: widget.quran.juzForPage(p),
            );
            if (!context.mounted) return;
            showHubToast(
              context,
              isUrdu ? 'سبق صفحہ $p پر مقرر ہو گیا' : 'Sabaq set to Page $p',
            );
          },
        ),
        const SizedBox(height: 14),
        if (activePage != null) ...[
          Row(
            children: [
              Expanded(
                child: HubSheetSecondaryButton(
                  icon: Icons.open_in_new_rounded,
                  label: isUrdu ? 'مصحف کھولیں' : 'Open Page',
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onOpenPage(activePage);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HubSheetPrimaryButton(
                  icon: Icons.check_rounded,
                  label: doneToday
                      ? (isUrdu
                            ? 'آگے بڑھیں (+${routine.dailyTargetPages})'
                            : 'Advance +${routine.dailyTargetPages}')
                      : (isUrdu ? 'آج کا سبق مکمل' : 'Complete Today'),
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    await notifier.completeSabaqToday(
                      surahNameForPage: (p) => _surahNameFor(context, p),
                    );
                    if (!context.mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'ماشاءاللہ! آج کا سبق مکمل ہو گیا'
                          : 'MashaAllah! Sabaq logged & advanced',
                    );
                  },
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => notifier.clearPillar(HafizBookmarkType.sabaq),
            child: Text(
              isUrdu ? 'سبق صاف کریں' : 'Clear Sabaq',
              style: TextStyle(
                fontFamily: font,
                color: HubColors.textMuted(isDark),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSabqiBody(
    BuildContext context,
    HifzRoutineState routine,
    HifzRoutineNotifier notifier,
    bool isDark,
    bool isUrdu,
    String font,
  ) {
    final range = routine.sabqiRangeFor(widget.quran);
    final doneToday = routine.isSabqiDoneToday();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoBanner(
          isDark: isDark,
          isUrdu: isUrdu,
          font: font,
          title: range != null
              ? '${isUrdu ? 'سبقی دہرائی' : 'Sabqi Revision'}: ${context.loc.juz} ${range.juzNumber.toLocalizedNumber(context)}'
              : (isUrdu ? 'سبقی (حالیہ پارے کی دہرائی)' : 'Sabqi (Recent Juz Revision)'),
          description: range != null
              ? (isUrdu
                  ? '${JuzNamesProvider.getUrduName(range.juzNumber)} · ورق ${range.startPage.toLocalizedNumber(context)} تا ${range.endPage.toLocalizedNumber(context)}${range.isAutoDerived ? ' (خودکار)' : ''}'
                  : '${JuzNamesProvider.getEnglishName(range.juzNumber)} · Pages ${range.startPage}–${range.endPage}${range.isAutoDerived ? ' (Auto from Sabaq)' : ''}')
              : (isUrdu
                  ? 'موجودہ پارے کے یاد کیے گئے صفحات کی دہرائی۔ سبق سیٹ کرنے سے خودکار طے ہو جاتی ہے۔'
                  : 'Revise pages memorized so far in your current Juz. Auto-calculated once Sabaq is set, or pin manually.'),
          doneToday: doneToday,
        ),
        const SizedBox(height: 12),
        if (routine.sabqiCustomPage != null && routine.sabaqPage != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => notifier.useAutoSabqi(),
              icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
              label: Text(
                isUrdu ? 'سبق سے خودکار سبقی بنائیں' : 'Switch to Auto-Sabqi from Sabaq',
                style: TextStyle(fontFamily: font),
              ),
            ),
          ),
        _PagePinRow(
          controller: _pageInput,
          currentPage: widget.currentPage,
          maxPages: widget.quran.pageCount,
          isDark: isDark,
          isUrdu: isUrdu,
          font: font,
          onPinPage: (p) async {
            await notifier.setSabqiCustomPage(
              p,
              surahName: _surahNameFor(context, p),
              juzNumber: widget.quran.juzForPage(p),
            );
            if (!context.mounted) return;
            showHubToast(
              context,
              isUrdu ? 'سبقی صفحہ $p پر مقرر ہو گئی' : 'Sabqi set to Page $p',
            );
          },
        ),
        const SizedBox(height: 14),
        if (range != null) ...[
          Row(
            children: [
              Expanded(
                child: HubSheetSecondaryButton(
                  icon: Icons.open_in_new_rounded,
                  label: isUrdu ? 'دہرائی کھولیں' : 'Revise Now',
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onOpenPage(range.startPage);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HubSheetPrimaryButton(
                  icon: Icons.check_rounded,
                  label: doneToday
                      ? (isUrdu ? 'آج مکمل ✓' : 'Done Today ✓')
                      : (isUrdu ? 'سبقی مکمل' : 'Mark Revised'),
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    await notifier.completeSabqiToday();
                    if (!context.mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'الحمد للہ! آج کی سبقی مکمل ہو گئی'
                          : 'Alhamdulillah! Sabqi revised today',
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildManzilBody(
    BuildContext context,
    HifzRoutineState routine,
    HifzRoutineNotifier notifier,
    bool isDark,
    bool isUrdu,
    String font,
  ) {
    final targetPage = routine.manzilTargetPage(widget.quran);
    final section = routine.activeManzilSection;
    final doneToday = routine.isManzilDoneToday();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoBanner(
          isDark: isDark,
          isUrdu: isUrdu,
          font: font,
          title: section != null && routine.manzilCustomPage == null
              ? (isUrdu
                  ? 'منزل ${section.dayNumber.toLocalizedNumber(context)}: ${section.labelUr}'
                  : 'Manzil ${section.dayNumber}: ${section.labelEn}')
              : (targetPage != null
                  ? '${isUrdu ? 'مقررہ منزل' : 'Pinned Manzil'}: ${context.loc.sixteenLinePageNumber(targetPage.toLocalizedNumber(context))}'
                  : (isUrdu ? '۷ روزہ منزل شروع کریں' : 'Start 7-Day Manzil Cycle')),
          description: section != null && routine.manzilCustomPage == null
              ? (isUrdu
                  ? 'ورق ${section.startPage.toLocalizedNumber(context)} تا ${section.endPage.toLocalizedNumber(context)} — روزانہ ایک منزل کی دہرائی'
                  : 'Pages ${section.startPage}–${section.endPage} · Rotates to the next Manzil when done.')
              : (isUrdu
                  ? 'پرانے حفظ کی پختگی کے لیے ۷ منزلوں کا ہفتہ وار دور منتخب کریں یا کوئی صفحہ پن کریں۔'
                  : 'Keep long-term memorization strong with the classical 7-Manzil cycle or a custom starting page.'),
          doneToday: doneToday,
        ),
        const SizedBox(height: 12),
        Text(
          isUrdu ? 'منزل منتخب کریں (۱ تا ۷)' : 'Select Manzil (Day 1 – 7)',
          style: TextStyle(
            fontFamily: font,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: HubColors.textSecondary(isDark),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in ManzilSection.classicalSeven)
              Builder(
                builder: (context) {
                  final selected = routine.manzilEnabled &&
                      routine.manzilCustomPage == null &&
                      routine.manzilDay == m.dayNumber;
                  return HubTouchFeedback(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.setManzilDay(
                        m.dayNumber,
                        surahNameForPage: (p) => _surahNameFor(context, p),
                      );
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? HubDesignTokens.primaryButtonBg(isDark)
                            : (isDark
                                  ? const Color(0xFF161513)
                                  : const Color(0xFFFFFFFF)),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? HubDesignTokens.primaryButtonBg(isDark)
                              : HubColors.borderSubtle(isDark),
                        ),
                      ),
                      child: Text(
                        isUrdu
                            ? 'منزل ${m.dayNumber.toLocalizedNumber(context)}'
                            : 'Manzil ${m.dayNumber}',
                        style: TextStyle(
                          fontFamily: font,
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected
                              ? HubDesignTokens.primaryButtonFg(isDark)
                              : HubColors.textPrimary(isDark),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        _PagePinRow(
          controller: _pageInput,
          currentPage: widget.currentPage,
          maxPages: widget.quran.pageCount,
          isDark: isDark,
          isUrdu: isUrdu,
          font: font,
          onPinPage: (p) async {
            await notifier.setManzilCustomPage(
              p,
              surahName: _surahNameFor(context, p),
              juzNumber: widget.quran.juzForPage(p),
            );
            if (!context.mounted) return;
            showHubToast(
              context,
              isUrdu ? 'منزل صفحہ $p پر مقرر ہو گئی' : 'Manzil set to Page $p',
            );
          },
        ),
        const SizedBox(height: 14),
        if (targetPage != null) ...[
          Row(
            children: [
              Expanded(
                child: HubSheetSecondaryButton(
                  icon: Icons.open_in_new_rounded,
                  label: isUrdu ? 'منزل کھولیں' : 'Open Manzil',
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onOpenPage(targetPage);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HubSheetPrimaryButton(
                  icon: Icons.check_rounded,
                  label: doneToday
                      ? (isUrdu ? 'آج مکمل ✓' : 'Done Today ✓')
                      : (isUrdu ? 'منزل مکمل' : 'Complete Today'),
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    await notifier.completeManzilToday(
                      surahNameForPage: (p) => _surahNameFor(context, p),
                    );
                    if (!context.mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'ماشاءاللہ! آج کی منزل مکمل ہو گئی'
                          : 'MashaAllah! Manzil logged for today',
                    );
                  },
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => notifier.clearPillar(HafizBookmarkType.manzil),
            child: Text(
              isUrdu ? 'منزل صاف کریں' : 'Clear Manzil',
              style: TextStyle(
                fontFamily: font,
                color: HubColors.textMuted(isDark),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.isDark,
    required this.isUrdu,
    required this.font,
    required this.title,
    required this.description,
    required this.doneToday,
  });

  final bool isDark;
  final bool isUrdu;
  final String font;
  final String title;
  final String description;
  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: HubColors.goldAccent.withValues(alpha: isDark ? 0.24 : 0.20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.5 : 1.25,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ),
              if (doneToday)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: HubColors.sagePrimary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isUrdu ? 'آج مکمل' : 'Done Today',
                    style: TextStyle(
                      fontFamily: font,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: HubColors.accentText(isDark),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontFamily: font,
              fontSize: 12,
              height: isUrdu ? 1.6 : 1.4,
              color: HubColors.textSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _PagePinRow extends StatelessWidget {
  const _PagePinRow({
    required this.controller,
    required this.currentPage,
    required this.maxPages,
    required this.isDark,
    required this.isUrdu,
    required this.font,
    required this.onPinPage,
  });

  final TextEditingController controller;
  final int currentPage;
  final int maxPages;
  final bool isDark;
  final bool isUrdu;
  final String font;
  final ValueChanged<int> onPinPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontFamily: font,
              fontSize: 14,
              color: HubColors.textPrimary(isDark),
            ),
            decoration: InputDecoration(
              isDense: true,
              labelText: isUrdu ? 'صفحہ نمبر (۱ تا ۵۴۸)' : 'Page (1–$maxPages)',
              labelStyle: TextStyle(
                fontFamily: font,
                fontSize: 12,
                color: HubColors.textSecondary(isDark),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: HubColors.surfaceElevated(isDark),
            foregroundColor: HubColors.accentText(isDark),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: HubColors.borderSubtle(isDark)),
            ),
          ),
          onPressed: () {
            final parsed = int.tryParse(controller.text.trim()) ?? currentPage;
            onPinPage(parsed.clamp(1, maxPages));
          },
          child: Text(
            isUrdu ? 'محفوظ' : 'Save Page',
            style: TextStyle(fontFamily: font, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

