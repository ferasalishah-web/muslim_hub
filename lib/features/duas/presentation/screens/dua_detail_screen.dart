import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_manuscript_card.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_reading_preferences_sheet.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_recitation_bar.dart';

/// Modular "Read & Learn" Dua Detail Sanctuary with smooth GPU-composited
/// depth-parallax swipe transitions between Duas.
class DuaDetailScreen extends ConsumerStatefulWidget {
  final DuaItem dua;
  final List<DuaItem>? duas;
  final int initialIndex;

  const DuaDetailScreen({
    super.key,
    required this.dua,
    this.duas,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends ConsumerState<DuaDetailScreen> {
  PageController? _pageController;
  late int _index;
  int _lastDirection = 1;

  List<DuaItem> get _items => (widget.duas != null && widget.duas!.isNotEmpty)
      ? widget.duas!
      : <DuaItem>[widget.dua];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, _items.length - 1);
    if (_items.length > 1) {
      _pageController = PageController(initialPage: _index);
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _goToPage(int target) {
    final controller = _pageController;
    if (controller == null) return;
    final clamped = target.clamp(0, _items.length - 1);
    if (clamped == _index) return;
    HapticFeedback.selectionClick();
    controller.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final arabicFontSize = ref.watch(duaArabicFontSizeProvider);
    final translationMode = ref.watch(duaTranslationModeProvider);
    final showTransliteration = ref.watch(duaShowTransliterationProvider);
    final items = _items;
    final current = items[_index];
    final isFavorite = ref.watch(favoriteDuaIdsProvider).contains(current.id);
    final hasPager = items.length > 1 && _pageController != null;
    final progress = items.isNotEmpty ? (_index + 1) / items.length : 1.0;

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: '',
        titleWidget: hasPager
            ? Container(
                constraints: const BoxConstraints(minWidth: 72),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: HubColors.surface(isDark),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: HubColors.borderSubtle(isDark),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRect(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutQuart,
                        switchOutCurve: Curves.easeInQuart,
                        layoutBuilder: (currentChild, previousChildren) =>
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                ...previousChildren,
                                ?currentChild,
                              ],
                            ),
                        transitionBuilder: (child, anim) {
                          final isIncoming =
                              child.key == ValueKey<int>(_index);
                          final dy = isIncoming
                              ? 0.45 * _lastDirection
                              : -0.45 * _lastDirection;
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(0, dy),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          '${_index + 1}',
                          key: ValueKey<int>(_index),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: HubColors.textPrimary(isDark),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    Text(
                      ' / ${items.length}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: HubColors.textMuted(isDark),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              )
            : Text(
                isUrdu ? 'دعا' : 'Supplication',
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
        showBackButton: true,
        onBack: () => Navigator.of(context).pop(),
        actions: [
          IconButton(
            tooltip: isUrdu ? 'فونٹ اور ترجمہ' : 'Reading & Translation',
            icon: const Icon(PhosphorIcons.textAaBold, size: 21),
            color: HubColors.textPrimary(isDark),
            onPressed: () => showDuaReadingPreferencesSheet(context, isDark),
          ),
          IconButton(
            tooltip: isFavorite
                ? (isUrdu ? 'محفوظ سے ہٹائیں' : 'Remove from Saved')
                : (isUrdu ? 'محفوظ کریں' : 'Save Dua'),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                isFavorite
                    ? PhosphorIcons.bookmarkSimpleFill
                    : PhosphorIcons.bookmarkSimple,
                key: ValueKey<bool>(isFavorite),
                size: 21,
                color: isFavorite
                    ? HubColors.goldIcon(isDark)
                    : HubColors.textPrimary(isDark),
              ),
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              ref
                  .read(favoriteDuaIdsProvider.notifier)
                  .toggleFavorite(current.id);
            },
          ),
          IconButton(
            tooltip: isUrdu ? 'شیئر کریں' : 'Share Dua',
            icon: const Icon(PhosphorIcons.shareNetworkBold, size: 21),
            color: HubColors.textPrimary(isDark),
            onPressed: () => _shareDua(context, current, translationMode),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          if (hasPager)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress),
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 2.0,
                backgroundColor: HubColors.borderSubtle(isDark),
                valueColor: AlwaysStoppedAnimation<Color>(
                  HubColors.goldIcon(isDark),
                ),
              ),
            ),
          Expanded(
            child: hasPager
                ? PageView.builder(
                    key: const ValueKey('dua_detail_pages'),
                    controller: _pageController,
                    physics: kHubScrollPhysics,
                    itemCount: items.length,
                    onPageChanged: (index) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _lastDirection = index >= _index ? 1 : -1;
                        _index = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final controller = _pageController!;
                      final pageBody = _DuaDetailBody(
                        key: ValueKey<String>(items[index].id),
                        dua: items[index],
                        isDark: isDark,
                        isUrdu: isUrdu,
                        arabicFontSize: arabicFontSize,
                        translationMode: translationMode,
                        showTransliteration: showTransliteration,
                      );
                      return AnimatedBuilder(
                        animation: controller,
                        child: pageBody,
                        builder: (context, child) {
                          final page =
                              controller.hasClients &&
                                  controller.position.haveDimensions
                              ? (controller.page ?? _index.toDouble())
                              : _index.toDouble();
                          final absDelta = (index - page).abs().clamp(0.0, 1.0);
                          final scale = 1.0 - (absDelta * 0.055);
                          final opacity = (1.0 - (absDelta * 0.42)).clamp(
                            0.55,
                            1.0,
                          );
                          return Opacity(
                            opacity: opacity,
                            child: Transform.scale(
                              scale: scale,
                              child: child,
                            ),
                          );
                        },
                      );
                    },
                  )
                : _DuaDetailBody(
                    key: ValueKey<String>(current.id),
                    dua: current,
                    isDark: isDark,
                    isUrdu: isUrdu,
                    arabicFontSize: arabicFontSize,
                    translationMode: translationMode,
                    showTransliteration: showTransliteration,
                  ),
          ),
          DuaRecitationBar(
            dua: current,
            isDark: isDark,
            isUrdu: isUrdu,
            hasPager: hasPager,
            canGoPrev: _index > 0,
            canGoNext: _index < items.length - 1,
            onPrev: () => _goToPage(_index - 1),
            onNext: () => _goToPage(_index + 1),
          ),
        ],
      ),
    );
  }
}

class _DuaDetailBody extends StatelessWidget {
  final DuaItem dua;
  final bool isDark;
  final bool isUrdu;
  final double arabicFontSize;
  final DuaTranslationMode translationMode;
  final bool showTransliteration;

  const _DuaDetailBody({
    super.key,
    required this.dua,
    required this.isDark,
    required this.isUrdu,
    required this.arabicFontSize,
    required this.translationMode,
    required this.showTransliteration,
  });

  @override
  Widget build(BuildContext context) {
    final accent = HubColors.goldIcon(isDark);

    final showEnglish = switch (translationMode) {
      DuaTranslationMode.auto => !isUrdu,
      DuaTranslationMode.english => true,
      DuaTranslationMode.urdu => false,
      DuaTranslationMode.both => true,
    };
    final showUrdu = switch (translationMode) {
      DuaTranslationMode.auto => isUrdu,
      DuaTranslationMode.english => false,
      DuaTranslationMode.urdu => true,
      DuaTranslationMode.both => true,
    };

    final hasVirtue = (isUrdu && (dua.virtueUr?.isNotEmpty ?? false)) ||
        (!isUrdu && (dua.virtueEn?.isNotEmpty ?? false));
    final hasRef = dua.reference != null && dua.reference!.trim().isNotEmpty;

    return ListView(
      physics: kHubScrollPhysics,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: isUrdu && dua.titleUr.isNotEmpty
              ? Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    dua.titleUr,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: HubColors.textPrimary(isDark),
                      height: 1.45,
                    ),
                  ),
                )
              : Text(
                  dua.titleEn,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: HubColors.textPrimary(isDark),
                    height: 1.25,
                    letterSpacing: -0.2,
                  ),
                ),
        ),

        const SizedBox(height: 14),

        DuaManuscriptCard(
          dua: dua,
          isDark: isDark,
          isUrdu: isUrdu,
          arabicFontSize: arabicFontSize,
        ),

        if (showTransliteration && dua.transliteration.isNotEmpty) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUrdu ? 'تلفظ' : 'Pronunciation',
                  style: TextStyle(
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dua.transliteration,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (showEnglish && dua.englishTranslation.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translationMode == DuaTranslationMode.both
                      ? 'English Translation'
                      : 'Translation',
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dua.englishTranslation,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 15,
                    height: 1.6,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (showUrdu && dua.urduTranslation.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    'اردو ترجمہ',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    dua.urduTranslation,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 17.5,
                      height: 1.9,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (hasVirtue || hasRef) ...[
          const SizedBox(height: 20),
          HubEditorialCard(
            tone: HubEditorialTone.parchment,
            padding: const EdgeInsets.all(16),
            borderRadius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasVirtue) ...[
                  Row(
                    children: [
                      Icon(
                        PhosphorIcons.bookOpenText,
                        size: 16,
                        color: HubColors.goldIcon(isDark),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        isUrdu ? 'فضیلت و فوائد' : 'Virtues & Significance',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: HubColors.goldIcon(isDark),
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isUrdu && (dua.virtueUr?.isNotEmpty ?? false))
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        dua.virtueUr!,
                        style: TextStyle(
                          fontFamily: urduFontFamily,
                          fontSize: 15.5,
                          height: 1.85,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                    )
                  else if (!isUrdu && (dua.virtueEn?.isNotEmpty ?? false))
                    Text(
                      dua.virtueEn!,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.5,
                        height: 1.55,
                        color: HubColors.textSecondary(isDark),
                      ),
                    ),
                ],
                if (hasVirtue && hasRef) ...[
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: HubDesignTokens.parchmentBorder(isDark),
                  ),
                  const SizedBox(height: 10),
                ],
                if (hasRef)
                  Row(
                    children: [
                      Icon(
                        PhosphorIcons.bookBookmark,
                        size: 15,
                        color: HubColors.textMuted(isDark),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          dua.reference!,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: HubColors.textMuted(isDark),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

void _shareDua(
  BuildContext context,
  DuaItem dua,
  DuaTranslationMode mode,
) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  final buffer = StringBuffer();
  buffer.writeln(isUrdu && dua.titleUr.isNotEmpty ? dua.titleUr : dua.titleEn);
  buffer.writeln();
  buffer.writeln(dua.cleanArabicText);

  final includeEn =
      mode == DuaTranslationMode.english ||
      mode == DuaTranslationMode.both ||
      (mode == DuaTranslationMode.auto && !isUrdu);
  final includeUr =
      mode == DuaTranslationMode.urdu ||
      mode == DuaTranslationMode.both ||
      (mode == DuaTranslationMode.auto && isUrdu);

  if (includeEn && dua.englishTranslation.isNotEmpty) {
    buffer.writeln();
    buffer.writeln(dua.englishTranslation);
  }
  if (includeUr && dua.urduTranslation.isNotEmpty) {
    buffer.writeln();
    buffer.writeln(dua.urduTranslation);
  }
  if (dua.reference != null && dua.reference!.isNotEmpty) {
    buffer.writeln();
    buffer.writeln(dua.reference);
  }
  buffer.writeln();
  buffer.writeln('— ${AppBranding.appName}');

  SharePlus.instance.share(ShareParams(text: buffer.toString().trim()));
}
