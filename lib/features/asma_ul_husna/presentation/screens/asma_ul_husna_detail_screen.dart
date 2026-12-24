import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_ul_husna_urdu_meanings.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_un_nabi_urdu_meanings.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

bool _isUrdu(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ur';

String sacredNameHeroTag(
  int number, {
  SacredNameCollection collection = SacredNameCollection.allah,
}) => collection == SacredNameCollection.prophet
    ? 'prophet-asma-name-$number'
    : 'asma-name-$number';

String asmaMeaning(
  BuildContext context,
  AsmaUlHusna item, {
  SacredNameCollection collection = SacredNameCollection.allah,
}) {
  if (!_isUrdu(context)) return item.meaning;
  return switch (collection) {
    SacredNameCollection.allah =>
      asmaUlHusnaUrduMeanings[item.number] ?? item.meaning,
    SacredNameCollection.prophet =>
      asmaUnNabiUrduMeanings[item.number] ?? item.meaning,
  };
}

String asmaDescription(
  BuildContext context,
  AsmaUlHusna item, {
  SacredNameCollection collection = SacredNameCollection.allah,
}) {
  if (!_isUrdu(context)) return item.desc;
  return switch (collection) {
    SacredNameCollection.allah => asmaUlHusnaUrduDescription(item.number),
    SacredNameCollection.prophet => asmaUnNabiUrduDescription(item.number),
  };
}

/// One name per page; 3D perspective & counter-parallax swipe between all 99 names.
class AsmaulHusnaDetailScreen extends ConsumerStatefulWidget {
  const AsmaulHusnaDetailScreen({
    super.key,
    required this.initialIndex,
    this.collection = SacredNameCollection.allah,
  });

  final int initialIndex;
  final SacredNameCollection collection;

  @override
  ConsumerState<AsmaulHusnaDetailScreen> createState() =>
      _AsmaulHusnaDetailScreenState();
}

class _AsmaulHusnaDetailScreenState
    extends ConsumerState<AsmaulHusnaDetailScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late final AnimationController _bloomController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    _bloomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final names = ref.watch(sacredNamesProvider(widget.collection));
    final current = names[_index];
    final progress = names.isNotEmpty ? (_index + 1) / names.length : 0.0;
    final accent = HubColors.accentText(isDark);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title:
            '${current.number.toLocalizedNumber(context)} / '
            '${names.length.toLocalizedNumber(context)}',
        palette: palette,
        showBackButton: true,
        actions: [
          IconButton(
            tooltip: 'Share name',
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.ayahPictureMaker,
              arguments: SacredShareStudioArgs.asma(
                asmaNumber: current.number,
                asmaCollection: widget.collection,
              ),
            ),
            icon: const Icon(CupertinoIcons.share, size: 22),
            color: palette.title,
          ),
        ],
      ),
      body: Column(
        children: [
          // Sleek animated progress hairline across the 99 names
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 2.5,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.05),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          Expanded(
            child: PageView.builder(
              key: const ValueKey('asma_detail_pages'),
              controller: _pages,
              itemCount: names.length,
              onPageChanged: (index) {
                HapticFeedback.selectionClick();
                setState(() => _index = index);
                _bloomController.forward(from: 0.0);
              },
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _pages,
                  builder: (context, _) {
                    final page =
                        _pages.hasClients && _pages.position.haveDimensions
                        ? (_pages.page ?? _index.toDouble())
                        : _index.toDouble();
                    final delta = (index - page).clamp(-1.0, 1.0);
                    final absDelta = delta.abs();
                    final scale = 1.0 - (absDelta * 0.055);
                    final opacity = (1.0 - (absDelta * 0.35)).clamp(0.0, 1.0);
                    final tiltY = delta * 0.20;

                    return Opacity(
                      opacity: opacity,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0011)
                          ..scaleByDouble(scale, scale, 1.0, 1.0)
                          ..rotateY(tiltY),
                        child: _AsmaDetailPage(
                          item: names[index],
                          collection: widget.collection,
                          palette: palette,
                          parallaxDelta: delta,
                          bloomAnimation: _bloomController,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AsmaDetailPage extends ConsumerWidget {
  const _AsmaDetailPage({
    required this.item,
    required this.collection,
    required this.palette,
    required this.parallaxDelta,
    required this.bloomAnimation,
  });

  final AsmaUlHusna item;
  final SacredNameCollection collection;
  final SettingsPalette palette;
  final double parallaxDelta;
  final Animation<double> bloomAnimation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final description = asmaDescription(context, item, collection: collection);
    final fontFamily = localizedFontFamily(context);
    final absDelta = parallaxDelta.abs();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            quranPlayerAwareBottomPadding(
              context,
              playerVisible: playerVisible,
            ),
          ),
          children: [
            HubEditorialCard(
              tone: HubEditorialTone.parchment,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              borderRadius: HubSpacing.radiusHero,
              child: Builder(
                builder: (ctx) {
                  final isDark = Theme.of(ctx).brightness == Brightness.dark;
                  final gold = HubDesignTokens.iconForeground(isDark);
                  return Column(
                    children: [
                      Transform.translate(
                        offset: Offset(parallaxDelta * 14, 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: HubDesignTokens.parchmentRecess(isDark),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: HubDesignTokens.parchmentBorder(isDark),
                              width: 0.9,
                            ),
                          ),
                          child: Text(
                            item.number.toLocalizedNumber(context),
                            style: TextStyle(
                              color: gold,
                              fontFamily: fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Subtle Warm Radial Bloom + Counter-Parallax Arabic Calligraphy
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: bloomAnimation,
                            builder: (_, _) {
                              final t = Curves.easeOutCubic.transform(
                                bloomAnimation.value,
                              );
                              final wave = math.sin(t * math.pi);
                              final bloomScale =
                                  (0.85 + 0.25 * t) * (1.0 - absDelta * 0.15);
                              return Transform.scale(
                                scale: bloomScale,
                                child: Container(
                                  width: 164,
                                  height: 98,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        HubColors.goldAccent.withValues(
                                          alpha: (isDark ? 0.12 : 0.14) +
                                              0.10 * wave,
                                        ),
                                        HubColors.goldAccent.withValues(
                                          alpha: 0.0,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          Transform.translate(
                            offset: Offset(parallaxDelta * 44, 0),
                            child: Hero(
                              tag: sacredNameHeroTag(
                                item.number,
                                collection: collection,
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    item.name,
                                    maxLines: 1,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      color: isDark
                                          ? const Color(0xFFFEF3C7)
                                          : HubColors.textPrimary(false),
                                      fontFamily: arabicFontFamily,
                                      fontSize: 54,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!isUrduLocale(context)) ...[
                        const SizedBox(height: 6),
                        Transform.translate(
                          offset: Offset(parallaxDelta * 22, 0),
                          child: Text(
                            item.transliteration,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: HubColors.textPrimary(isDark),
                              fontFamily: latinFontFamily,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Staggered-depth Meaning Card
            Transform.translate(
              offset: Offset(parallaxDelta * 16, absDelta * 10),
              child: _DetailSection(
                palette: palette,
                icon: PhosphorIcons.bookOpenText,
                title: context.loc.asmaulhusnaMeaning,
                child: Text(
                  asmaMeaning(context, item, collection: collection),
                  style: TextStyle(
                    color: palette.title,
                    fontFamily: fontFamily,
                    fontSize: 22,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Transform.translate(
                offset: Offset(parallaxDelta * 26, absDelta * 18),
                child: _DetailSection(
                  palette: palette,
                  icon: PhosphorIcons.bookOpenTextBold,
                  title: context.loc.asmaulhusnaExplanation,
                  child: Text(
                    description,
                    style: TextStyle(
                      color: palette.subtitle,
                      fontFamily: fontFamily,
                      fontSize: 15.5,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Transform.translate(
              offset: Offset(parallaxDelta * 32, absDelta * 24),
              child: _CopyNameActionCard(
                item: item,
                collection: collection,
                palette: palette,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.palette,
    required this.icon,
    required this.title,
    required this.child,
  });

  final SettingsPalette palette;
  final PhosphorIconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return HubCard(
      padding: const EdgeInsets.all(16),
      borderRadius: HubSpacing.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PhosphorIcon(icon, size: 15, color: HubColors.accentText(isDark)),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: HubColors.accentText(isDark),
                  fontFamily: localizedFontFamily(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _CopyNameActionCard extends StatelessWidget {
  const _CopyNameActionCard({
    required this.item,
    required this.collection,
    required this.palette,
  });

  final AsmaUlHusna item;
  final SacredNameCollection collection;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final isUrdu = _isUrdu(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return HubTouchFeedback(
      onTap: () {
        Clipboard.setData(
          ClipboardData(
            text:
                '${item.name} — ${item.transliteration} (${asmaMeaning(context, item, collection: collection)})',
          ),
        );
        showHubToast(
          context,
          isUrdu ? 'نام کاپی ہو گیا' : 'Name copied to clipboard',
        );
      },
      borderRadius: BorderRadius.circular(HubSpacing.radiusLg),
      child: HubCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        borderRadius: HubSpacing.radiusLg,
        backgroundColor: HubColors.surfaceElevated(isDark),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PhosphorIcon(
              PhosphorIcons.copyBold,
              size: 16,
              color: HubColors.sagePrimary,
            ),
            const SizedBox(width: 8),
            Text(
              isUrdu ? 'نام اور معنی کاپی کریں' : 'Copy Name & Meaning',
              style: TextStyle(
                color: palette.title,
                fontFamily: localizedFontFamily(context),
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
