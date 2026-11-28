import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_reader_app_bar_title.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hifz_routine_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_display_sheet.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_scanned_page.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

const _lastPageKey = 'sixteen_line_quran_last_page';
const _brightnessKey = 'sixteen_line_quran_brightness';

/// The page the reader was last on, so the next visit opens there.
final sixteenLineLastPageProvider =
    NotifierProvider<HafiziLastPageNotifier, int>(
  HafiziLastPageNotifier.new,
);

class HafiziLastPageNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(sharedPreferencesProvider).getInt(_lastPageKey) ?? 1;

  void save(int page) {
    if (page == state) return;
    state = page;
    ref.read(sharedPreferencesProvider).setInt(_lastPageKey, page);
  }
}

/// Reads the IndoPak 16 line mushaf page by page with 3D book page-turn
/// physics, in-reader brightness dimming, Hifz revision veil, and floating dock.
class HafiziQuranScreen extends ConsumerStatefulWidget {
  const HafiziQuranScreen({
    super.key,
    this.initialPage,
    this.initialLine,
  });

  final int? initialPage;
  final int? initialLine;

  @override
  ConsumerState<HafiziQuranScreen> createState() =>
      _HafiziQuranScreenState();
}

class _HafiziQuranScreenState
    extends ConsumerState<HafiziQuranScreen> {
  late int _page = widget.initialPage ?? ref.read(sixteenLineLastPageProvider);
  late double _brightness = (ref
              .read(sharedPreferencesProvider)
              .getDouble(_brightnessKey) ??
          1.0)
      .clamp(0.35, 1.0);

  bool _controlsVisible = true;
  bool _showBrightnessBar = false;
  bool _hifzVeilEnabled = false;
  double _hifzVeilTopFraction = 0.25;

  /// Bumped on every jump so the page view is rebuilt at the new page.
  int _jumps = 0;

  AudioPlayer? _flipPlayer;
  bool _flipSoundReady = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initFlipSound());
  }

  Future<void> _initFlipSound() async {
    try {
      final player = AudioPlayer();
      await player.setAudioSource(
        AudioSource.asset(
          'assets/sounds/page-flip-02.wav',
          tag: const MediaItem(
            id: 'mushaf-page-flip',
            title: 'Page Turn',
          ),
        ),
      );
      await player.setVolume(0.9);
      if (!mounted) {
        await player.dispose();
        return;
      }
      _flipPlayer = player;
      _flipSoundReady = true;
    } catch (e) {
      debugPrint('[PageFlipAudio] init skipped: $e');
    }
  }

  Future<void> _playFlipSound() async {
    if (!ref.read(hafiziFlipSoundProvider)) return;
    if (!_flipSoundReady || _flipPlayer == null) return;
    try {
      await _flipPlayer!.pause();
      await _flipPlayer!.seek(Duration.zero);
      unawaited(_flipPlayer!.play().catchError((_) {}));
    } catch (e) {
      debugPrint('[PageFlipAudio] play error: $e');
    }
  }

  @override
  void dispose() {
    final player = _flipPlayer;
    _flipPlayer = null;
    if (player != null) {
      unawaited(player.dispose().catchError((_) {}));
    }
    super.dispose();
  }

  void _onPageChanged(int page) {
    if (page == _page) return;
    HapticFeedback.selectionClick();
    setState(() => _page = page);
    ref.read(sixteenLineLastPageProvider.notifier).save(page);
  }

  void _setBrightness(double value) {
    final clamped = value.clamp(0.35, 1.0);
    setState(() => _brightness = clamped);
    ref.read(sharedPreferencesProvider).setDouble(_brightnessKey, clamped);
  }

  void _jumpToPage(int target, int maxPages) {
    final safe = target.clamp(1, maxPages);
    setState(() {
      _page = safe;
      _jumps++;
    });
    ref.read(sixteenLineLastPageProvider.notifier).save(safe);
  }

  Future<void> _openIndex() async {
    final position = await Navigator.of(context).pushNamed<HafiziPagePosition>(
      AppRoutes.sixteenLineQuranIndex,
      arguments: _page,
    );
    if (!mounted || position == null) return;
    _jumpToPage(position.page, 548);
  }

  Future<void> _openDisplaySheet(HafiziPageColors colors) async {
    HapticFeedback.selectionClick();
    await HafiziDisplaySheet.show(
      context,
      colors: colors,
      onOpenIndex: _openIndex,
    );
  }

  String _surahDisplayNameForPage(int page, bool isUrdu) {
    final quran = ref.read(sixteenLineQuranProvider).asData?.value;
    final surahs = ref.read(surahInfoProvider);
    final surahNum = quran?.surahForPage(page) ?? 1;
    if (isUrdu) return SurahNamesProvider.getUrduName(surahNum);
    if (surahs.isNotEmpty && surahNum <= surahs.length) {
      return surahs[surahNum - 1].englishName;
    }
    return 'Surah $surahNum';
  }

  Future<void> _toggleBookmark(bool isUrdu) async {
    HapticFeedback.lightImpact();
    final notifier = ref.read(sixteenLineBookmarksProvider.notifier);
    final bookmarks = ref.read(sixteenLineBookmarksProvider);
    final existing = bookmarks.where((b) => b.page == _page).toList();
    final quran = ref.read(sixteenLineQuranProvider).asData?.value;
    final juzNum = quran?.juzForPage(_page) ?? 1;
    final surahName = _surahDisplayNameForPage(_page, isUrdu);
    final routine = ref.read(hifzRoutineProvider);
    final routineNotifier = ref.read(hifzRoutineProvider.notifier);
    final printedPage = (_page + 1).toLocalizedNumber(context);

    await HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'صفحہ $printedPage · $surahName' : 'Page $printedPage · $surahName',
      subtitle: isUrdu
          ? 'نشانی یا حفظ کا مقام منتخب کریں'
          : 'Bookmark or pin to Sabaq, Sabqi & Manzil',
      child: Builder(
        builder: (ctx) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final isGeneralBookmarked =
              existing.any((b) => b.type == HafizBookmarkType.general);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (routine.sabaqPage == _page)
                  ListTile(
                    leading: Icon(
                      Icons.check_circle_rounded,
                      color: HubColors.accentText(isDark),
                    ),
                    title: Text(
                      isUrdu
                          ? 'آج کا سبق مکمل نشان زد کریں'
                          : 'Mark Today\'s Sabaq Complete',
                    ),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await routineNotifier.completeSabaqToday(
                        surahNameForPage: (p) =>
                            _surahDisplayNameForPage(p, isUrdu),
                      );
                      if (!mounted) return;
                      showHubToast(
                        context,
                        isUrdu
                            ? 'ماشاءاللہ! آج کا سبق مکمل ہو گیا'
                            : 'MashaAllah! Sabaq logged & advanced',
                      );
                    },
                  ),
                ListTile(
                  leading: Icon(
                    isGeneralBookmarked
                        ? PhosphorIcons.bookmarkSimpleFill
                        : PhosphorIcons.bookmarkSimple,
                    color: HubColors.accentText(isDark),
                  ),
                  title: Text(
                    isGeneralBookmarked
                        ? (isUrdu ? 'عام نشانی ہٹائیں' : 'Remove General Bookmark')
                        : (isUrdu ? 'صفحہ بطور نشانی محفوظ کریں' : 'Save Page Bookmark'),
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    if (isGeneralBookmarked) {
                      await notifier.removeBookmark(_page);
                      if (!mounted) return;
                      showHubToast(
                        context,
                        isUrdu ? 'نشانی ہٹا دی گئی' : 'Bookmark removed',
                        type: HubToastType.info,
                      );
                    } else {
                      await notifier.saveBookmark(
                        page: _page,
                        surahName: surahName,
                        juzNumber: juzNum,
                        type: HafizBookmarkType.general,
                      );
                      if (!mounted) return;
                      showHubToast(
                        context,
                        isUrdu
                            ? 'صفحہ $printedPage محفوظ ہو گیا'
                            : 'Page $printedPage bookmarked',
                      );
                    }
                  },
                ),
                const Divider(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.menu_book_rounded,
                    color: Color(0xFF10B981),
                  ),
                  title: Text(
                    isUrdu ? 'اس صفحے کو سبق مقرر کریں' : 'Set as Sabaq (New Lesson)',
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await routineNotifier.setSabaqPage(
                      _page,
                      surahName: surahName,
                      juzNumber: juzNum,
                    );
                    if (!mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'سبق صفحہ $printedPage پر مقرر ہو گیا'
                          : 'Sabaq set to Page $printedPage',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.history_edu_rounded,
                    color: Color(0xFF3B82F6),
                  ),
                  title: Text(
                    isUrdu ? 'اس صفحے کو سبقی مقرر کریں' : 'Set as Sabqi (Recent Review)',
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await routineNotifier.setSabqiCustomPage(
                      _page,
                      surahName: surahName,
                      juzNumber: juzNum,
                    );
                    if (!mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'سبقی صفحہ $printedPage پر مقرر ہو گئی'
                          : 'Sabqi set to Page $printedPage',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Color(0xFFF59E0B),
                  ),
                  title: Text(
                    isUrdu ? 'اس صفحے کو منزل مقرر کریں' : 'Set as Manzil (Major Revision)',
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await routineNotifier.setManzilCustomPage(
                      _page,
                      surahName: surahName,
                      juzNumber: juzNum,
                    );
                    if (!mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'منزل صفحہ $printedPage پر مقرر ہو گئی'
                          : 'Manzil set to Page $printedPage',
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showQuickJumpSheet(int maxPages, bool isUrdu) {
    final maxPrinted = maxPages + 1;
    var tempPrinted = (_page + 1).toDouble();
    HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'صفحہ منتخب کریں' : 'Jump to Page',
      subtitle: isUrdu
          ? '۲ سے $maxPrinted تک'
          : 'Slide to any page (2 – $maxPrinted)',
      child: StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${tempPrinted.round().toLocalizedNumber(ctx)} / ${maxPrinted.toLocalizedNumber(ctx)}',
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Slider(
                  value: tempPrinted.clamp(2, maxPrinted.toDouble()),
                  min: 2,
                  max: maxPrinted.toDouble(),
                  activeColor: HubColors.sagePrimary,
                  onChanged: (v) => setSheetState(() => tempPrinted = v),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: HubColors.sagePrimary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _jumpToPage(tempPrinted.round() - 1, maxPages);
                    },
                    child: Text(isUrdu ? 'صفحہ کھولیں' : 'Go to Page'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(hafiziThemeProvider);
    final colors = HafiziPageColors.forTheme(activeTheme);
    final quranAsync = ref.watch(sixteenLineQuranProvider);
    final quran = quranAsync.asData?.value;
    final surahs = ref.read(surahInfoProvider);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isBookmarked = ref
        .watch(sixteenLineBookmarksProvider)
        .any((b) => b.page == _page);

    var title = HafiziQuranLabels.title(context);
    Widget? titleWidget;
    if (quran != null) {
      final surah = quran.surahForPage(_page);
      title = isUrdu
          ? SurahNamesProvider.getUrduName(surah)
          : (surahs.isNotEmpty && surah <= surahs.length
              ? surahs[surah - 1].englishName
              : 'Surah $surah');
      final juz = quran.juzForPage(_page).toLocalizedNumber(context);
      final printedPage = (_page + 1).toLocalizedNumber(context);
      titleWidget = QuranReaderAppBarTitle(
        title: title,
        subtitle:
            '${context.loc.juz} $juz · ${context.loc.sixteenLinePageNumber(printedPage)}',
        palette: colors.toSettingsPalette(),
        onTap: _openIndex,
      );
    }

    final totalPages = quran?.pageCount ?? 548;
    final progress = (_page / totalPages).clamp(0.0, 1.0);

    final topAppBar = HubAppBar(
      title: title,
      titleWidget: titleWidget,
      palette: colors.toSettingsPalette(),
      showBackButton: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 2.5,
          backgroundColor: colors.accent.withValues(alpha: 0.14),
          valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
        ),
      ),
    );

    final needsStepBack =
        _showBrightnessBar || _hifzVeilEnabled || !_controlsVisible;

    return PopScope(
      canPop: !needsStepBack,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() {
          if (_showBrightnessBar) {
            _showBrightnessBar = false;
          } else if (_hifzVeilEnabled) {
            _hifzVeilEnabled = false;
          } else if (!_controlsVisible) {
            _controlsVisible = true;
          }
        });
      },
      child: Scaffold(
      backgroundColor: colors.background,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Main 3D Page-Turn Reader (always centered in SafeArea — zero jump on tap)
          SafeArea(
            child: switch (quranAsync) {
              AsyncData(:final value) => _SwipeReader(
                  key: ValueKey('sixteen-line-swipe-$_jumps'),
                  quran: value,
                  colors: colors,
                  initialPage: _page,
                  onPageChanged: _onPageChanged,
                  onFlipSound: () => unawaited(_playFlipSound()),
                  onSingleTap: () {
                    setState(() {
                      _controlsVisible = !_controlsVisible;
                      if (!_controlsVisible) _showBrightnessBar = false;
                    });
                  },
                ),
              AsyncError() => Center(
                  child: Text(
                    context.loc.legalRetry,
                    style: TextStyle(color: colors.text),
                  ),
                ),
              _ => CenterLoadingView(color: colors.accent),
            },
          ),

          // 2. Huffaz Revision Veil (draggable curtain)
          if (_hifzVeilEnabled)
            Positioned.fill(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (ctx, box) {
                    final topY = (box.maxHeight * _hifzVeilTopFraction)
                        .clamp(40.0, box.maxHeight - 80.0);
                    return Stack(
                      children: [
                        Positioned(
                          top: topY,
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onVerticalDragUpdate: (d) {
                              setState(() {
                                _hifzVeilTopFraction =
                                    ((topY + d.delta.dy) / box.maxHeight)
                                        .clamp(0.08, 0.85);
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.background.withValues(alpha: 0.94),
                                border: const Border(
                                  top: BorderSide(
                                    color: HubColors.goldAccent,
                                    width: 2.0,
                                  ),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    width: 44,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: HubColors.goldAccent,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isUrdu
                                        ? 'حفظ پریکٹس — نیچے کھینچیں'
                                        : 'Hifz Veil · Drag down to reveal',
                                    style: TextStyle(
                                      fontFamily: 'Urbanist',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

          // 3. Hardware-free In-Reader Brightness Dimmer Overlay
          if (_brightness < 0.99)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(
                    alpha: ((1.0 - _brightness) * 0.72).clamp(0.0, 0.55),
                  ),
                ),
              ),
            ),

          // 4. Animated Top App Bar Overlay (slides smoothly without shifting Mushaf page)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top +
                topAppBar.preferredSize.height,
            child: IgnorePointer(
              ignoring: !_controlsVisible,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                offset: _controlsVisible ? Offset.zero : const Offset(0, -1),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: _controlsVisible ? 1.0 : 0.0,
                  child: topAppBar,
                ),
              ),
            ),
          ),

          // 5. Minimalist Theme-Adaptive Single Floating Dock Overlay
          Positioned(
            left: 28,
            right: 28,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: IgnorePointer(
                ignoring: !_controlsVisible,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  offset:
                      _controlsVisible ? Offset.zero : const Offset(0, 1.5),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _controlsVisible ? 1.0 : 0.0,
                    child: _ReaderFloatingDock(
                      colors: colors,
                      currentPage: _page + 1,
                      totalPages: totalPages + 1,
                      isBookmarked: isBookmarked,
                      isBrightnessOpen: _showBrightnessBar,
                      brightness: _brightness,
                      isHifzActive: _hifzVeilEnabled,
                      isUrdu: isUrdu,
                      onBookmarkTap: () => _toggleBookmark(isUrdu),
                      onBrightnessTap: () => setState(
                        () => _showBrightnessBar = !_showBrightnessBar,
                      ),
                      onBrightnessChanged: _setBrightness,
                      onPageJumpTap: () =>
                          _showQuickJumpSheet(totalPages, isUrdu),
                      onThemeCycleTap: () => _openDisplaySheet(colors),
                      onHifzVeilTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _hifzVeilEnabled = !_hifzVeilEnabled);
                      },
                    ),
                  ),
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

class _ReaderFloatingDock extends StatelessWidget {
  const _ReaderFloatingDock({
    required this.colors,
    required this.currentPage,
    required this.totalPages,
    required this.isBookmarked,
    required this.isBrightnessOpen,
    required this.brightness,
    required this.isHifzActive,
    required this.isUrdu,
    required this.onBookmarkTap,
    required this.onBrightnessTap,
    required this.onBrightnessChanged,
    required this.onPageJumpTap,
    required this.onThemeCycleTap,
    required this.onHifzVeilTap,
  });

  final HafiziPageColors colors;
  final int currentPage;
  final int totalPages;
  final bool isBookmarked;
  final bool isBrightnessOpen;
  final double brightness;
  final bool isHifzActive;
  final bool isUrdu;
  final VoidCallback onBookmarkTap;
  final VoidCallback onBrightnessTap;
  final ValueChanged<double> onBrightnessChanged;
  final VoidCallback onPageJumpTap;
  final VoidCallback onThemeCycleTap;
  final VoidCallback onHifzVeilTap;

  @override
  Widget build(BuildContext context) {
    final isDarkBg = colors.background.computeLuminance() < 0.5;
    final pillBg = isDarkBg
        ? const Color(0xEB151D1A)
        : const Color(0xF5FFFFFF);
    final border = colors.text.withValues(alpha: isDarkBg ? 0.14 : 0.09);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(HubSpacing.radiusPill),
        border: Border.all(color: border, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkBg ? 0.35 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: isBrightnessOpen
          ? Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: PhosphorIcon(
                    PhosphorIcons.sunDim,
                    size: 18,
                    color: colors.text.withValues(alpha: 0.7),
                  ),
                  onPressed: () => onBrightnessChanged(brightness - 0.1),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 6.5),
                    ),
                    child: Slider(
                      value: brightness,
                      min: 0.35,
                      max: 1.0,
                      activeColor: colors.accent,
                      inactiveColor: colors.text.withValues(alpha: 0.14),
                      onChanged: onBrightnessChanged,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: PhosphorIcon(
                    PhosphorIcons.sunFill,
                    size: 18,
                    color: colors.accent,
                  ),
                  onPressed: () => onBrightnessChanged(brightness + 0.1),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: colors.accent,
                  ),
                  onPressed: onBrightnessTap,
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _DockIconButton(
                  icon: isBookmarked
                      ? PhosphorIcons.bookmarkSimpleFill
                      : PhosphorIcons.bookmarkSimple,
                  isActive: isBookmarked,
                  colors: colors,
                  tooltip: isUrdu ? 'نشانی' : 'Bookmark',
                  onTap: onBookmarkTap,
                ),
                _DockIconButton(
                  icon: PhosphorIcons.sunDimBold,
                  isActive: false,
                  colors: colors,
                  tooltip: isUrdu ? 'روشنی' : 'Brightness',
                  onTap: onBrightnessTap,
                ),
                HubTouchFeedback(
                  onTap: onPageJumpTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${currentPage.toLocalizedNumber(context)} / ${totalPages.toLocalizedNumber(context)}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                _DockIconButton(
                  key: const ValueKey('sixteen-line-display-settings-action'),
                  icon: PhosphorIcons.paletteBold,
                  isActive: false,
                  colors: colors,
                  tooltip: isUrdu ? 'تھیمز اور آواز' : 'Themes & Sound',
                  onTap: onThemeCycleTap,
                ),
                _DockIconButton(
                  icon: isHifzActive
                      ? PhosphorIcons.eyeSlashFill
                      : PhosphorIcons.eye,
                  isActive: isHifzActive,
                  colors: colors,
                  tooltip: isUrdu ? 'حفظ موڈ' : 'Hifz Veil',
                  onTap: onHifzVeilTap,
                ),
              ],
            ),
    );
  }
}

class _DockIconButton extends StatelessWidget {
  const _DockIconButton({
    super.key,
    required this.icon,
    required this.isActive,
    required this.colors,
    required this.tooltip,
    required this.onTap,
  });

  final PhosphorIconData icon;
  final bool isActive;
  final HafiziPageColors colors;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: PhosphorIcon(
        icon,
        size: 19,
        color: isActive
            ? colors.accent
            : colors.text.withValues(alpha: 0.72),
      ),
    );
  }
}

/// One page at a time with interactive physical page-curl (curved corner lift,
/// translucent mirrored paper back, cylindrical shading, and synced flip sound).
class _SwipeReader extends StatefulWidget {
  const _SwipeReader({
    super.key,
    required this.quran,
    required this.colors,
    required this.initialPage,
    required this.onPageChanged,
    required this.onFlipSound,
    required this.onSingleTap,
  });

  final HafiziQuranData quran;
  final HafiziPageColors colors;
  final int initialPage;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onFlipSound;
  final VoidCallback onSingleTap;

  @override
  State<_SwipeReader> createState() => _SwipeReaderState();
}

class _SwipeReaderState extends State<_SwipeReader> {
  static const _maxZoom = 3.0;

  late final _controller = PageController(initialPage: widget.initialPage - 1);
  late int _index = widget.initialPage - 1;
  double _lastScrollPage = 0;
  bool _soundPlayedForTurn = false;
  bool _isReversing = false;
  double _touchFractionY = 0.78;

  final _pages = <int, Widget>{};
  final _zoom = ValueNotifier(_Zoom.none);
  final _pointers = <int, Offset>{};
  Size _viewport = Size.zero;

  _Zoom _pinchStartZoom = _Zoom.none;
  double _pinchStartSpan = 0;
  Offset _pinchStartFocal = Offset.zero;
  bool _pinched = false;

  bool get _canTurn => _pointers.length < 2 && !_zoom.value.isZoomed;

  @override
  void initState() {
    super.initState();
    _lastScrollPage = _index.toDouble();
    _controller.addListener(_onScrollTick);
  }

  void _onScrollTick() {
    if (!_controller.hasClients || !_controller.position.haveDimensions) return;
    final page = _controller.page ?? _index.toDouble();
    final base = page.floor();
    final t = page - base;
    if (t < 0.03 || t > 0.97) {
      _soundPlayedForTurn = false;
      _isReversing = false;
      _lastScrollPage = page;
      return;
    }
    if ((page - _lastScrollPage).abs() > 0.002) {
      _isReversing = page < _lastScrollPage;
    }
    if (!_soundPlayedForTurn) {
      final movingForward = page > _lastScrollPage && t >= 0.12;
      final movingBackward = page < _lastScrollPage && t <= 0.88;
      if (movingForward || movingBackward) {
        _soundPlayedForTurn = true;
        widget.onFlipSound();
      }
    }
    _lastScrollPage = page;
  }

  @override
  void didUpdateWidget(_SwipeReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quran != widget.quran ||
        oldWidget.colors != widget.colors) {
      _pages.clear();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScrollTick);
    _controller.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    final couldTurn = _canTurn;
    change();
    if (couldTurn != _canTurn) setState(() {});
  }

  void _startPinch() {
    final points = _pointers.values.take(2).toList();
    _pinchStartZoom = _zoom.value;
    _pinchStartSpan = (points[0] - points[1]).distance;
    _pinchStartFocal = (points[0] + points[1]) / 2;
    _pinched = true;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_viewport.height > 0) {
      _touchFractionY = (event.localPosition.dy / _viewport.height).clamp(0.0, 1.0);
    }
    _update(() {
      _pointers[event.pointer] = event.localPosition;
      if (_pointers.length == 2) _startPinch();
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    final previous = _pointers[event.pointer];
    if (previous == null) return;
    _pointers[event.pointer] = event.localPosition;
    if (_pointers.length >= 2) {
      final points = _pointers.values.take(2).toList();
      final span = (points[0] - points[1]).distance;
      final focal = (points[0] + points[1]) / 2;
      if (_pinchStartSpan <= 0) return;
      final start = _pinchStartZoom;
      final scale = (start.scale * span / _pinchStartSpan).clamp(1.0, _maxZoom);
      final spot = (_pinchStartFocal - start.offset) / start.scale;
      _setZoom(_Zoom(scale, focal - spot * scale));
    } else if (_zoom.value.isZoomed) {
      final zoom = _zoom.value;
      _setZoom(_Zoom(zoom.scale, zoom.offset + event.delta));
    }
  }

  void _onPointerUp(PointerEvent event) {
    _update(() {
      _pointers.remove(event.pointer);
      if (_pointers.length == 2) _startPinch();
      if (_pointers.length < 2 && _zoom.value.scale < 1.08) {
        _zoom.value = _Zoom.none;
      }
    });
    if (_pointers.isEmpty && _pinched) {
      _pinched = false;
      _settle();
    }
  }

  void _setZoom(_Zoom zoom) {
    final minX = _viewport.width * (1 - zoom.scale);
    final minY = _viewport.height * (1 - zoom.scale);
    final wasZoomed = _zoom.value.isZoomed;
    _zoom.value = _Zoom(
      zoom.scale,
      Offset(zoom.offset.dx.clamp(minX, 0), zoom.offset.dy.clamp(minY, 0)),
    );
    if (wasZoomed != _zoom.value.isZoomed) setState(() {});
  }

  void _settle() {
    if (!_controller.hasClients || !_canTurn) return;
    final page = _controller.page;
    if (page == null || page == page.roundToDouble()) return;
    _controller.animateToPage(
      page.round(),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _page(int index) {
    final page = _pages[index] ??= HafiziScannedPage(
      pageNumber: index + 2,
      colors: widget.colors,
    );
    return ValueListenableBuilder<_Zoom>(
      valueListenable: _zoom,
      child: page,
      builder: (context, zoom, child) {
        if (index != _index || !zoom.isZoomed) return child!;
        return ClipRect(
          child: Transform(
            key: const ValueKey('sixteen-line-zoom'),
            transform: Matrix4.identity()
              ..translateByDouble(zoom.offset.dx, zoom.offset.dy, 0, 1)
              ..scaleByDouble(zoom.scale, zoom.scale, 1, 1),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appDirection = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewport = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSingleTap,
          child: Listener(
            onPointerDown: _onPointerDown,
            onPointerMove: _onPointerMove,
            onPointerUp: _onPointerUp,
            onPointerCancel: _onPointerUp,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Real-time Z-ordered Physical Page Curl Engine
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final current = _controller.hasClients &&
                            _controller.position.haveDimensions
                        ? (_controller.page ?? _index.toDouble())
                        : _index.toDouble();
                    final baseIdx =
                        current.floor().clamp(0, widget.quran.pageCount - 1);
                    final nextIdx =
                        (baseIdx + 1).clamp(0, widget.quran.pageCount - 1);
                    final t = (current - baseIdx).clamp(0.0, 1.0);

                    final baseChild = Directionality(
                      textDirection: appDirection,
                      child: RepaintBoundary(child: _page(baseIdx)),
                    );

                    if (t < 0.001 || baseIdx == nextIdx) {
                      return baseChild;
                    }

                    final nextChild = Directionality(
                      textDirection: appDirection,
                      child: RepaintBoundary(child: _page(nextIdx)),
                    );

                    return LayoutBuilder(
                      builder: (context, box) {
                        final w = box.maxWidth;
                        final h = box.maxHeight;

                        // Determine active direction:
                        // Forward (L->R in RTL): baseChild peels left-to-right over nextChild.
                        // Reverse (R->L in RTL): nextChild peels right-to-left over baseChild.
                        final fromRight = _isReversing;
                        final u = fromRight ? (1.0 - t) : t;
                        final underPage = fromRight ? baseChild : nextChild;
                        final topPage = fromRight ? nextChild : baseChild;

                        // Peel from top corner if touched near top, bottom corner if near bottom
                        final fromTop = _touchFractionY < 0.38;
                        final arc = math.sin(u * math.pi);
                        final tiltScale = (_touchFractionY - 0.5).abs() * 2.0;
                        final liftAmount = arc * (w * (0.14 + 0.14 * tiltScale));

                        final anchorY = fromTop ? 0.0 : h;
                        final py = fromTop ? liftAmount : (h - liftAmount);

                        final double px;
                        if (fromRight) {
                          px = (w - u * 2.0 * w).clamp(-w, w - 1.0);
                        } else {
                          px = (u * 2.0 * w).clamp(1.0, 2.0 * w);
                        }
                        final anchorX = fromRight ? w : 0.0;

                        final mx = (anchorX + px) * 0.5;
                        final my = (anchorY + py) * 0.5;
                        final dx = px - anchorX;
                        final dy = py - anchorY;
                        final phi = math.atan2(dy, dx);

                        final topFoldX = mx + (my * dy) / dx;
                        final botFoldX = mx - ((h - my) * dy) / dx;

                        final reflectMatrix = Matrix4.identity()
                          ..translateByDouble(mx, my, 0, 1)
                          ..rotateZ(phi)
                          ..scaleByDouble(-1.0, 1.0, 1.0, 1.0)
                          ..rotateZ(-phi)
                          ..translateByDouble(-mx, -my, 0, 1);

                        // Pure rotation matrix (no horizontal mirror!) so Arabic
                        // script on the turning flap stays crisp & non-mirrored
                        // just like the AnyFlip video.
                        final flapRotateMatrix = Matrix4.identity()
                          ..translateByDouble(mx, my, 0, 1)
                          ..rotateZ(2.0 * phi)
                          ..translateByDouble(-mx, -my, 0, 1);

                        final edgeX = fromRight ? w : 0.0;
                        final flapTopOuter = MatrixUtils.transformPoint(
                          reflectMatrix,
                          Offset(edgeX, 0),
                        );
                        final flapBotOuter = MatrixUtils.transformPoint(
                          reflectMatrix,
                          Offset(edgeX, h),
                        );

                        final isDarkPaper =
                            widget.colors.background.computeLuminance() < 0.5;

                        return ClipRect(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // 1. Underlying destination page sits flat
                              underPage,
                              // 2. Remaining flat portion of turning page
                              ClipPath(
                                clipper: _FoldSideClipper(
                                  topX: topFoldX,
                                  botX: botFoldX,
                                  keepRight: !fromRight,
                                ),
                                child: topPage,
                              ),
                              // 3. Soft cast shadows onto both sides
                              IgnorePointer(
                                child: CustomPaint(
                                  painter: _AnyFlipShadowPainter(
                                    topFoldX: topFoldX,
                                    botFoldX: botFoldX,
                                    flapTopOuter: flapTopOuter,
                                    flapBotOuter: flapBotOuter,
                                    fromRight: fromRight,
                                    arc: arc,
                                  ),
                                ),
                              ),
                              // 4. Crisp non-mirrored rotated paper flap (like AnyFlip)
                              ClipPath(
                                clipper: _FlapPolygonClipper(
                                  topFoldX: topFoldX,
                                  botFoldX: botFoldX,
                                  flapTopOuter: flapTopOuter,
                                  flapBotOuter: flapBotOuter,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ColoredBox(color: widget.colors.background),
                                    Transform(
                                      transform: flapRotateMatrix,
                                      child: topPage,
                                    ),
                                    // Cylindrical paper highlight & crease gradient
                                    IgnorePointer(
                                      child: CustomPaint(
                                        painter: _FlapSheenPainter(
                                          topFoldX: topFoldX,
                                          botFoldX: botFoldX,
                                          fromRight: fromRight,
                                          isDarkPaper: isDarkPaper,
                                          arc: arc,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                // 2. Transparent RTL PageView drives native swipe physics & fling
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _controller,
                    physics:
                        _canTurn ? null : const NeverScrollableScrollPhysics(),
                    itemCount: widget.quran.pageCount,
                    onPageChanged: (index) {
                      _index = index;
                      if (!_soundPlayedForTurn) {
                        _soundPlayedForTurn = true;
                        widget.onFlipSound();
                      }
                      widget.onPageChanged(index + 1);
                    },
                    itemBuilder: (_, _) => const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

@immutable
class _Zoom {
  const _Zoom(this.scale, this.offset);

  static const none = _Zoom(1, Offset.zero);

  final double scale;
  final Offset offset;

  bool get isZoomed => scale > 1.0;
}

class _FoldSideClipper extends CustomClipper<Path> {
  const _FoldSideClipper({
    required this.topX,
    required this.botX,
    required this.keepRight,
  });

  final double topX;
  final double botX;
  final bool keepRight;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    if (keepRight) {
      return Path()
        ..moveTo(topX, 0)
        ..lineTo(w * 2, 0)
        ..lineTo(w * 2, h)
        ..lineTo(botX, h)
        ..close();
    }
    return Path()
      ..moveTo(-w, -h * 0.5)
      ..lineTo(topX, 0)
      ..lineTo(botX, h)
      ..lineTo(-w, h * 1.5)
      ..close();
  }

  @override
  bool shouldReclip(_FoldSideClipper oldClipper) =>
      oldClipper.topX != topX ||
      oldClipper.botX != botX ||
      oldClipper.keepRight != keepRight;
}

class _FlapPolygonClipper extends CustomClipper<Path> {
  const _FlapPolygonClipper({
    required this.topFoldX,
    required this.botFoldX,
    required this.flapTopOuter,
    required this.flapBotOuter,
  });

  final double topFoldX;
  final double botFoldX;
  final Offset flapTopOuter;
  final Offset flapBotOuter;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(topFoldX, 0)
      ..lineTo(flapTopOuter.dx, flapTopOuter.dy)
      ..lineTo(flapBotOuter.dx, flapBotOuter.dy)
      ..lineTo(botFoldX, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_FlapPolygonClipper oldClipper) =>
      oldClipper.topFoldX != topFoldX ||
      oldClipper.botFoldX != botFoldX ||
      oldClipper.flapTopOuter != flapTopOuter ||
      oldClipper.flapBotOuter != flapBotOuter;
}

class _FlapSheenPainter extends CustomPainter {
  const _FlapSheenPainter({
    required this.topFoldX,
    required this.botFoldX,
    required this.fromRight,
    required this.isDarkPaper,
    required this.arc,
  });

  final double topFoldX;
  final double botFoldX;
  final bool fromRight;
  final bool isDarkPaper;
  final double arc;

  @override
  void paint(Canvas canvas, Size size) {
    if (arc <= 0.01) return;
    final sheenW = 54.0 * arc;
    final dir = fromRight ? -1.0 : 1.0;
    final path = Path()
      ..moveTo(topFoldX, 0)
      ..lineTo(topFoldX + dir * sheenW, 0)
      ..lineTo(botFoldX + dir * sheenW, size.height)
      ..lineTo(botFoldX, size.height)
      ..close();
    final paint = Paint()
      ..shader = LinearGradient(
        begin: fromRight ? Alignment.centerRight : Alignment.centerLeft,
        end: fromRight ? Alignment.centerLeft : Alignment.centerRight,
        stops: const [0.0, 0.28, 0.72, 1.0],
        colors: [
          Colors.black.withValues(alpha: 0.20 * arc),
          Colors.white.withValues(alpha: (isDarkPaper ? 0.16 : 0.72) * arc),
          Colors.white.withValues(alpha: (isDarkPaper ? 0.05 : 0.24) * arc),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTRB(
          math.min(topFoldX, botFoldX) - (fromRight ? sheenW : 1),
          0,
          math.max(topFoldX, botFoldX) + (fromRight ? 1 : sheenW),
          size.height,
        ),
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FlapSheenPainter oldDelegate) =>
      oldDelegate.topFoldX != topFoldX ||
      oldDelegate.botFoldX != botFoldX ||
      oldDelegate.fromRight != fromRight ||
      oldDelegate.arc != arc;
}

class _AnyFlipShadowPainter extends CustomPainter {
  const _AnyFlipShadowPainter({
    required this.topFoldX,
    required this.botFoldX,
    required this.flapTopOuter,
    required this.flapBotOuter,
    required this.fromRight,
    required this.arc,
  });

  final double topFoldX;
  final double botFoldX;
  final Offset flapTopOuter;
  final Offset flapBotOuter;
  final bool fromRight;
  final double arc;

  @override
  void paint(Canvas canvas, Size size) {
    if (arc <= 0.01) return;

    // 1. Soft shadow cast onto the revealed underlying page
    final shadowW = 62.0 * arc;
    final dir = fromRight ? 1.0 : -1.0;
    final foldShadow = Path()
      ..moveTo(topFoldX + dir * shadowW, 0)
      ..lineTo(topFoldX, 0)
      ..lineTo(botFoldX, size.height)
      ..lineTo(botFoldX + dir * shadowW, size.height)
      ..close();
    final foldPaint = Paint()
      ..shader = LinearGradient(
        begin: fromRight ? Alignment.centerRight : Alignment.centerLeft,
        end: fromRight ? Alignment.centerLeft : Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.14 * arc),
          Colors.black.withValues(alpha: 0.34 * arc),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(
        Rect.fromLTRB(
          math.min(topFoldX, botFoldX) - (fromRight ? 1 : shadowW),
          0,
          math.max(topFoldX, botFoldX) + (fromRight ? shadowW : 1),
          size.height,
        ),
      );
    canvas.drawPath(foldShadow, foldPaint);

    // 2. Soft drop shadow beneath the flap's outer edge
    final flapShadow = Path()
      ..moveTo(flapTopOuter.dx - 20 * arc, flapTopOuter.dy)
      ..lineTo(flapTopOuter.dx + 20 * arc, flapTopOuter.dy)
      ..lineTo(flapBotOuter.dx + 20 * arc, flapBotOuter.dy)
      ..lineTo(flapBotOuter.dx - 20 * arc, flapBotOuter.dy)
      ..close();
    canvas.drawPath(
      flapShadow,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.20 * arc)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  @override
  bool shouldRepaint(_AnyFlipShadowPainter oldDelegate) =>
      oldDelegate.topFoldX != topFoldX ||
      oldDelegate.botFoldX != botFoldX ||
      oldDelegate.flapTopOuter != flapTopOuter ||
      oldDelegate.flapBotOuter != flapBotOuter ||
      oldDelegate.fromRight != fromRight ||
      oldDelegate.arc != arc;
}
