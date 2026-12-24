import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Reusable, Dribbble-grade Surah/Juz/Bookmark card with a signature GPU-safe
/// scroll-entrance glide and Golden 8-Point Star (Rub el Hizb) rotation settle.
/// Shared across Quran Reader and Hafizi (16-Line IndoPak) Quran.
class HubSurahListCard extends StatefulWidget {
  const HubSurahListCard({
    super.key,
    required this.surahNumber,
    required this.title,
    this.meaning = '',
    this.revelationType = '',
    this.verseCount = 0,
    required this.arabicName,
    required this.onTap,
    this.pageLabel,
    this.customSubtitle,
    this.isActive = false,
    this.trailing,
  });

  final int surahNumber;
  final String title;
  final String meaning;
  final String revelationType;
  final int verseCount;
  final String arabicName;
  final VoidCallback onTap;
  final String? pageLabel;
  final String? customSubtitle;
  final bool isActive;
  final Widget? trailing;

  static String _cleanArabicSurahName(String raw) {
    var cleaned = raw.trim().replaceAll('\u0671', '\u0627');
    // Strip leading "سورة" / "سُورَةُ" with diacritics so calligraphy is pure & iconic
    cleaned = cleaned.replaceFirst(
      RegExp(
        r'^س[\u064B-\u065F\u0670]*و[\u064B-\u065F\u0670]*ر[\u064B-\u065F\u0670]*ة[\u064B-\u065F\u0670]*\s+',
      ),
      '',
    );
    return cleaned.isEmpty ? raw.trim() : cleaned;
  }

  static String _revelationLabel(String raw, {required bool isUrdu}) {
    final lower = raw.trim().toLowerCase();
    final isMedinan = lower.startsWith('med') || lower.startsWith('mad');
    if (isUrdu) {
      return isMedinan ? 'مدنی' : 'مکی';
    }
    return isMedinan ? 'Madani' : 'Makki';
  }

  @override
  State<HubSurahListCard> createState() => _HubSurahListCardState();
}

class _HubSurahListCardState extends State<HubSurahListCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  late final Animation<double> _translateY;
  late final Animation<double> _starTurns;

  bool get _skipAnimation => Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    final easeOut = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
      ),
    );
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(easeOut);
    _translateY = Tween<double>(begin: 14.0, end: 0.0).animate(easeOut);
    // Signature eighth-turn (22.5°) geometric lock-in for the Golden Rub el Hizb star
    _starTurns = Tween<double>(begin: -0.0625, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    if (_skipAnimation) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        _skipAnimation || MediaQuery.disableAnimationsOf(context);
    if (disableAnimations && _controller.value < 1.0) {
      _controller.value = 1.0;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final accent = HubColors.accentText(isDark);
    final gold = isDark ? HubColors.goldSoft : HubColors.goldAccent;

    final numStr = widget.surahNumber.toLocalizedNumber(context);
    final String metaLine;
    if (widget.customSubtitle != null &&
        widget.customSubtitle!.trim().isNotEmpty) {
      metaLine = (widget.pageLabel != null && widget.pageLabel!.isNotEmpty)
          ? '${widget.customSubtitle!.trim()} • ${widget.pageLabel}'
          : widget.customSubtitle!.trim();
    } else {
      final revStr = HubSurahListCard._revelationLabel(
        widget.revelationType,
        isUrdu: isUrdu,
      );
      final versesStr = isUrdu
          ? '${widget.verseCount.toLocalizedNumber(context)} آیات'
          : '${widget.verseCount} Verses';
      metaLine = (widget.pageLabel != null && widget.pageLabel!.isNotEmpty)
          ? '$revStr • $versesStr • ${widget.pageLabel}'
          : '$revStr • $versesStr';
    }

    final displayArabic = HubSurahListCard._cleanArabicSurahName(
      widget.arabicName,
    );

    final card = HubCard(
      onTap: widget.onTap,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      borderColor: widget.isActive
          ? HubColors.goldBorder(isDark)
          : HubColors.borderSubtle(isDark),
      backgroundColor: widget.isActive
          ? HubDesignTokens.parchmentSurface(isDark)
          : HubColors.surface(isDark),
      child: Row(
        children: [
          // 1. Golden 8-Point Star (Rub el Hizb) Emblem with Geometric Scroll Lock-In
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                RotationTransition(
                  turns: _starTurns,
                  child: SizedBox.expand(
                    child: CustomPaint(
                      painter: _RubElHizbStarPainter(
                        strokeColor: widget.isActive ? accent : gold,
                        strokeWidth: 1.5,
                      ),
                    ),
                  ),
                ),
                Text(
                  numStr,
                  style: TextStyle(
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: widget.surahNumber >= 100 ? 11 : 12.5,
                    fontWeight: FontWeight.w800,
                    color: widget.isActive
                        ? accent
                        : HubColors.textPrimary(isDark),
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 13),

          // 2. Editorial Title (Meaning) + Revelation • Verses
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: widget.title,
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: isUrdu ? 15.5 : 15,
                          fontWeight: FontWeight.w700,
                          color: widget.isActive
                              ? accent
                              : HubColors.textPrimary(isDark),
                          height: isUrdu ? 1.4 : 1.25,
                        ),
                      ),
                      if (widget.meaning.trim().isNotEmpty)
                        TextSpan(
                          text: ' (${widget.meaning.trim()})',
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: isUrdu ? 12 : 13,
                            fontWeight: FontWeight.w400,
                            color: HubColors.textSecondary(isDark),
                            height: isUrdu ? 1.35 : 1.25,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  metaLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: HubColors.textMuted(isDark),
                    height: isUrdu ? 1.35 : 1.2,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // 3. Authentic Arabic Surah/Juz Calligraphy (or active audio control)
          if (widget.trailing != null)
            widget.trailing!
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 92),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  displayArabic,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: urduFontFamily,
                    fontSize: 18.5,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                    color: widget.isActive
                        ? accent
                        : HubColors.textPrimary(isDark),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (disableAnimations) return card;

    return AnimatedBuilder(
      animation: _controller,
      child: card,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(0, _translateY.value),
            child: Transform.scale(
              scale: _scale.value,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _RubElHizbStarPainter extends CustomPainter {
  const _RubElHizbStarPainter({
    required this.strokeColor,
    this.strokeWidth = 1.5,
  });

  final Color strokeColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final side = size.shortestSide * 0.56;
    final rect = Rect.fromCenter(center: Offset.zero, width: side, height: side);
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2.2)),
      paint,
    );
    canvas.rotate(math.pi / 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2.2)),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RubElHizbStarPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

