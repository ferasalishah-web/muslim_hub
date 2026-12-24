import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:paper_curl/paper_curl.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_reader_app_bar_title.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_bookmark_sheet.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_display_sheet.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_hifz_veil.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_page_jump_sheet.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_reader_dock.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_scanned_page.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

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

  static const MethodChannel _sfxChannel = MethodChannel(
    'com.smartailabs.muslim.hub/sfx',
  );
  DateTime _lastFlipSoundAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    unawaited(_initFlipSound());
  }

  Future<void> _initFlipSound() async {
    try {
      await _sfxChannel.invokeMethod<bool>('preloadPageFlip');
    } catch (e) {
      debugPrint('[PageFlipAudio] native preload skipped: $e');
    }
  }

  Future<void> _playFlipSound() async {
    if (!ref.read(hafiziFlipSoundProvider)) return;
    final now = DateTime.now();
    if (now.difference(_lastFlipSoundAt).inMilliseconds < 85) return;
    _lastFlipSoundAt = now;

    try {
      await _sfxChannel.invokeMethod<bool>('playPageFlip');
    } catch (e) {
      debugPrint('[PageFlipAudio] native play skipped: $e');
    }
  }

  void _onPageChanged(int page) {
    if (page == _page) return;
    HapticFeedback.selectionClick();
    unawaited(_playFlipSound());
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
    final quran = ref.read(sixteenLineQuranProvider).asData?.value;
    final juzNum = quran?.juzForPage(_page) ?? 1;
    final surahName = _surahDisplayNameForPage(_page, isUrdu);

    await HafiziBookmarkSheet.show(
      context: context,
      ref: ref,
      page: _page,
      juzNumber: juzNum,
      surahName: surahName,
      surahNameForPage: (p) => _surahDisplayNameForPage(p, isUrdu),
    );
  }

  void _showQuickJumpSheet(int maxPages, bool isUrdu) {
    HapticFeedback.selectionClick();
    final quran = ref.read(sixteenLineQuranProvider).asData?.value;
    HafiziPageJumpSheet.show(
      context: context,
      currentPage: _page,
      maxPages: maxPages,
      quran: quran,
      surahNameForPage: (p) => _surahDisplayNameForPage(p, isUrdu),
      onJumpToPage: (target) => _jumpToPage(target, maxPages),
      onOpenIndex: _openIndex,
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

          // 2. Tactile Huffaz Revision Veil (draggable + line-by-line stepping)
          if (_hifzVeilEnabled)
            HafiziHifzVeil(
              colors: colors,
              topFraction: _hifzVeilTopFraction,
              isUrdu: isUrdu,
              onFractionChanged: (next) =>
                  setState(() => _hifzVeilTopFraction = next),
              onClose: () => setState(() => _hifzVeilEnabled = false),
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
                    child: HafiziReaderDock(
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

  int _toCurlIndex(int pageIndex) =>
      (widget.quran.pageCount - 1 - pageIndex).clamp(0, widget.quran.pageCount - 1);

  int _fromCurlIndex(int curlIndex) =>
      (widget.quran.pageCount - 1 - curlIndex).clamp(0, widget.quran.pageCount - 1);

  late final PageCurlController _curlController = PageCurlController(
    initialPage: _toCurlIndex(widget.initialPage - 1),
  );
  late int _index = widget.initialPage - 1;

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
    _curlController.dispose();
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

  void _settle() {}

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
                // GPU-accelerated 3D Physical Page Curl (RTL: drag left->right for next page)
                PageCurlView(
                  controller: _curlController,
                  itemCount: widget.quran.pageCount,
                  pageColor: widget.colors.background,
                  backColor: widget.colors.background,
                  ink: 0.12,
                  shadow: 0.85,
                  maxRadius: 56,
                  duration: const Duration(milliseconds: 380),
                  enableGestures: _canTurn,
                  onPageChanged: (curlIndex) {
                    final pageIdx = _fromCurlIndex(curlIndex);
                    if (pageIdx != _index) {
                      _index = pageIdx;
                      widget.onFlipSound();
                      widget.onPageChanged(pageIdx + 1);
                    }
                  },
                  itemBuilder: (context, curlIndex) {
                    final pageIdx = _fromCurlIndex(curlIndex);
                    return Directionality(
                      textDirection: appDirection,
                      child: RepaintBoundary(child: _page(pageIdx)),
                    );
                  },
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
