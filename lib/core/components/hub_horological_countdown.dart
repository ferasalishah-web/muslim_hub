import 'package:flutter/material.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';

/// Reusable precision horological countdown with per-digit mechanical drum-roll
/// transitions, fade-masked vertical clip slots, and a rhythmic breathing separator.
///
/// Used cleanly in both [HomeHeroPrayer] and [AdhanStatusHeroCard].
class HubHorologicalCountdown extends StatelessWidget {
  const HubHorologicalCountdown({
    super.key,
    required this.hours,
    required this.mins,
    required this.secs,
    required this.isDark,
    required this.isUrdu,
    required this.digitColor,
    required this.accentColor,
    required this.mutedColor,
    this.isUrgent = false,
    this.digitSize = 42.0,
    this.hourDigitSize,
    this.captionSize = 8.5,
    this.separatorSpacing = 5.0,
  });

  final int hours;
  final int mins;
  final int secs;
  final bool isDark;
  final bool isUrdu;
  final bool isUrgent;
  final Color digitColor;
  final Color accentColor;
  final Color mutedColor;
  final double digitSize;
  final double? hourDigitSize;
  final double captionSize;
  final double separatorSpacing;

  @override
  Widget build(BuildContext context) {
    final showHours = hours > 0;
    final hStr = hours.toString().padLeft(2, '0');
    final mStr = mins.toString().padLeft(2, '0');
    final sStr = secs.toString().padLeft(2, '0');

    final effectiveSize = showHours ? (hourDigitSize ?? digitSize - 6.0) : digitSize;
    final effectiveUrduCaptionSize = (captionSize + 1.5).clamp(8.5, 11.5);
    final sepFontSize = (effectiveSize - 8.0).clamp(13.0, 36.0);
    final sepBottomPad = isUrdu
        ? effectiveUrduCaptionSize + 8.0
        : captionSize + 7.5;
    final colonFadeOn = secs.isEven;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (showHours) ...[
            _DigitPairColumn(
              digits: hStr,
              caption: isUrdu ? 'گھنٹے' : 'Hr',
              fontSize: effectiveSize,
              captionSize: isUrdu ? effectiveUrduCaptionSize : captionSize,
              digitColor: digitColor,
              captionColor: mutedColor,
              isDark: isDark,
              isUrdu: isUrdu,
            ),
            _BreathingSeparator(
              visible: colonFadeOn,
              color: accentColor,
              fontSize: sepFontSize,
              horizontalPad: separatorSpacing,
              bottomPad: sepBottomPad,
            ),
          ],
          _DigitPairColumn(
            digits: mStr,
            caption: isUrdu ? 'منٹ' : 'Min',
            fontSize: effectiveSize,
            captionSize: isUrdu ? effectiveUrduCaptionSize : captionSize,
            digitColor: isUrgent ? accentColor : digitColor,
            captionColor: isUrgent ? accentColor : mutedColor,
            isDark: isDark,
            isUrdu: isUrdu,
          ),
          _BreathingSeparator(
            visible: colonFadeOn,
            color: accentColor,
            fontSize: sepFontSize,
            horizontalPad: separatorSpacing,
            bottomPad: sepBottomPad,
          ),
          _DigitPairColumn(
            digits: sStr,
            caption: isUrdu ? 'سیکنڈ' : 'Sec',
            fontSize: effectiveSize,
            captionSize: isUrdu ? effectiveUrduCaptionSize : captionSize,
            digitColor: isUrgent
                ? accentColor
                : digitColor.withValues(alpha: showHours ? 0.84 : 0.94),
            captionColor: accentColor,
            isDark: isDark,
            isUrdu: isUrdu,
          ),
        ],
      ),
    );
  }
}

class _DigitPairColumn extends StatelessWidget {
  const _DigitPairColumn({
    required this.digits,
    required this.caption,
    required this.fontSize,
    required this.captionSize,
    required this.digitColor,
    required this.captionColor,
    required this.isDark,
    required this.isUrdu,
  });

  final String digits;
  final String caption;
  final double fontSize;
  final double captionSize;
  final Color digitColor;
  final Color captionColor;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final chars = digits.split('');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final ch in chars)
              _TumblerDigitCell(
                char: ch,
                fontSize: fontSize,
                color: digitColor,
                isDark: isDark,
              ),
          ],
        ),
        const SizedBox(height: 1),
        Text(
          caption,
          style: TextStyle(
            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
            fontSize: captionSize,
            fontWeight: FontWeight.w700,
            letterSpacing: isUrdu ? 0 : 1.4,
            height: isUrdu ? 1.35 : 1.1,
            color: captionColor.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}

class _TumblerDigitCell extends StatelessWidget {
  const _TumblerDigitCell({
    required this.char,
    required this.fontSize,
    required this.color,
    required this.isDark,
  });

  final String char;
  final double fontSize;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: RuntimeClockFontLoader.isLoaded,
      builder: (context, outfitReady, _) {
        final style = TextStyle(
          fontFamily: outfitReady ? RuntimeClockFontLoader.family : 'Urbanist',
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          fontVariations: outfitReady
              ? const [FontVariation('wght', 800)]
              : null,
          letterSpacing: fontSize > 30 ? -1.0 : -0.4,
          height: 1.05,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
          shadows: isDark && fontSize > 28
              ? [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.36),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        );

        return ClipRect(
          child: SizedBox(
            height: fontSize * 1.24,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.center,
                children: [...previousChildren, ?currentChild],
              ),
              transitionBuilder: (child, animation) {
                final isIncoming = child.key == ValueKey<String>(char);
                final slideTween = isIncoming
                    ? Tween<Offset>(
                        begin: const Offset(0, 0.42),
                        end: Offset.zero,
                      )
                    : Tween<Offset>(
                        begin: const Offset(0, -0.42),
                        end: Offset.zero,
                      );
                final opacityAnim = CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.30, 1.0, curve: Curves.easeOut),
                );
                return FadeTransition(
                  opacity: opacityAnim,
                  child: SlideTransition(
                    position: slideTween.animate(animation),
                    child: child,
                  ),
                );
              },
              child: Center(
                key: ValueKey<String>(char),
                child: Text(
                  char,
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BreathingSeparator extends StatelessWidget {
  const _BreathingSeparator({
    required this.visible,
    required this.color,
    required this.fontSize,
    required this.horizontalPad,
    required this.bottomPad,
  });

  final bool visible;
  final Color color;
  final double fontSize;
  final double horizontalPad;
  final double bottomPad;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: horizontalPad,
        right: horizontalPad,
        bottom: bottomPad,
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOut,
        opacity: visible ? 0.85 : 0.34,
        child: Text(
          ':',
          style: TextStyle(
            fontFamily: 'Urbanist',
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            color: color,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

