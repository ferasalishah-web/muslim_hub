import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_editorial_card.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified Warm Parchment Spiritual Fulfillment Hero with integrated Day
/// Switcher, Illuminated Antique Gold animated ring, and Outfit numerals.
class AmalScoreRing extends ConsumerStatefulWidget {
  const AmalScoreRing({super.key, required this.record, this.onTap});

  final DailyAmalRecord record;
  final VoidCallback? onTap;

  @override
  ConsumerState<AmalScoreRing> createState() => _AmalScoreRingState();
}

class _AmalScoreRingState extends ConsumerState<AmalScoreRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  late Animation<double> _scoreAnimation;
  double _currentProgress = 0.0;
  late double _targetProgress;

  bool get _isTestBinding => Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    _targetProgress = (widget.record.spiritualScore / 100.0).clamp(0.0, 1.0);
    _progressController = AnimationController(
      vsync: this,
      duration: _isTestBinding
          ? Duration.zero
          : const Duration(milliseconds: 680),
    );
    _scoreAnimation = Tween<double>(begin: 0.0, end: _targetProgress).animate(
      CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeOutCubic,
      ),
    )..addListener(() {
      _currentProgress = _scoreAnimation.value;
    });

    if (_isTestBinding) {
      _progressController.value = 1.0;
      _currentProgress = _targetProgress;
    } else {
      _progressController.forward();
      RuntimeClockFontLoader.ensureLoaded();
    }
  }

  @override
  void didUpdateWidget(covariant AmalScoreRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newTarget = (widget.record.spiritualScore / 100.0).clamp(0.0, 1.0);
    if ((newTarget - _targetProgress).abs() > 0.001) {
      _targetProgress = newTarget;
      _scoreAnimation = Tween<double>(
        begin: _currentProgress,
        end: newTarget,
      ).animate(
        CurvedAnimation(
          parent: _progressController,
          curve: Curves.easeOutCubic,
        ),
      );
      if (_isTestBinding) {
        _progressController.value = 1.0;
        _currentProgress = newTarget;
      } else {
        _progressController
          ..reset()
          ..forward();
      }
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final selectedDate = ref.watch(selectedAmalDateProvider);
    final score = widget.record.spiritualScore;
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    final now = DateTime.now();
    final isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
    final isYesterday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day - 1;

    final localeCode = isUrdu ? 'ur' : 'en';
    final dateLabel = isToday
        ? (isUrdu
              ? 'آج، ${DateFormat('d MMM', localeCode).format(selectedDate)}'
              : 'Today, ${DateFormat('d MMM').format(selectedDate)}')
        : isYesterday
        ? (isUrdu
              ? 'کل، ${DateFormat('d MMM', localeCode).format(selectedDate)}'
              : 'Yesterday, ${DateFormat('d MMM').format(selectedDate)}')
        : DateFormat('EEE, d MMM yyyy', localeCode).format(selectedDate);

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      onTap: widget.onTap,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Integrated Compact Day Switcher Header
          Row(
            children: [
              _DayArrowButton(
                icon: isUrdu
                    ? PhosphorIcons.caretRight
                    : PhosphorIcons.caretLeft,
                isDark: isDark,
                onTap: () {
                  if (!_isTestBinding) HapticFeedback.selectionClick();
                  ref.read(selectedAmalDateProvider.notifier).state =
                      selectedDate.subtract(const Duration(days: 1));
                },
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dateLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isToday ? gold : HubColors.textPrimary(isDark),
                        height: isUrdu ? 1.45 : 1.2,
                      ),
                    ),
                    if (!isToday)
                      GestureDetector(
                        onTap: () {
                          if (!_isTestBinding) HapticFeedback.selectionClick();
                          ref.read(selectedAmalDateProvider.notifier).state =
                              DateTime.now();
                        },
                        child: Text(
                          isUrdu ? 'آج پر جائیں' : 'Jump to Today',
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: gold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _DayArrowButton(
                icon: isUrdu
                    ? PhosphorIcons.caretLeft
                    : PhosphorIcons.caretRight,
                isDark: isDark,
                onTap: isToday
                    ? null
                    : () {
                        if (!_isTestBinding) HapticFeedback.selectionClick();
                        ref.read(selectedAmalDateProvider.notifier).state =
                            selectedDate.add(const Duration(days: 1));
                      },
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Progress Ring + Fulfillment Message
          Row(
            children: [
              RepaintBoundary(
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: RuntimeClockFontLoader.isLoaded,
                    builder: (context, outfitReady, _) {
                      final numFamily = isUrdu
                          ? HubTypography.urduFontFamily
                          : (outfitReady
                                ? RuntimeClockFontLoader.family
                                : 'Urbanist');
                      return AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, _) {
                          final animatedProgress = _scoreAnimation.value.clamp(
                            0.0,
                            1.0,
                          );
                          final displayedPercent =
                              (animatedProgress * 100).round();
                          return CustomPaint(
                            painter: _ScoreArcPainter(
                              score: animatedProgress,
                              isDark: isDark,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${displayedPercent.toLocalizedNumber(context)}%',
                                    style: TextStyle(
                                      fontFamily: numFamily,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      fontVariations: (!isUrdu && outfitReady)
                                          ? const [FontVariation('wght', 700)]
                                          : null,
                                      color: HubColors.textPrimary(isDark),
                                      letterSpacing: -0.5,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    isUrdu ? 'مکمل' : 'Fulfilled',
                                    style: TextStyle(
                                      fontFamily: localizedFontFamily(context),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      color: HubColors.textMuted(isDark),
                                      height: isUrdu ? 1.4 : 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: HubSpacing.lg),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            isUrdu ? 'روحانی تکمیل' : 'Spiritual Fulfillment',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HubTypography.cardTitle(isDark),
                          ),
                        ),
                        if (widget.onTap != null)
                          Icon(
                            isUrdu
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            size: 18,
                            color: HubColors.textMuted(isDark),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      score >= 80
                          ? (isUrdu
                                ? 'ماشاءاللہ! بہترین لگن، اللہ قبول فرمائے۔'
                                : 'Exceptional dedication today! May Allah accept it.')
                          : score >= 50
                          ? (isUrdu
                                ? 'اچھی پیش رفت! سنن مکمل کرنے کی کوشش کریں۔'
                                : 'Keep striving in prayer and remembrance.')
                          : (isUrdu
                                ? 'آغاز کیجیے! ہر چھوٹا عمل قیمتی ہے۔'
                                : 'A fresh day for mercy and good deeds.'),
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12.5,
                        color: HubColors.textSecondary(isDark),
                        height: isUrdu ? 1.45 : 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Summary Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: kHubScrollPhysics,
            child: Row(
              children: [
                HubBadge(
                  label: isUrdu
                      ? 'فرض: ${widget.record.completedFarzCount.toLocalizedNumber(context)}/۵'
                      : 'Farz: ${widget.record.completedFarzCount}/5',
                  type: widget.record.completedFarzCount == 5
                      ? HubBadgeType.success
                      : HubBadgeType.neutral,
                  icon: PhosphorIcons.checkCircle,
                ),
                const SizedBox(width: HubSpacing.xs),
                HubBadge(
                  label: isUrdu
                      ? 'سنن: ${widget.record.rawatib.completedRakats.toLocalizedNumber(context)}/۱۲'
                      : 'Sunan: ${widget.record.rawatib.completedRakats}/12',
                  type: widget.record.rawatib.completedRakats >= 10
                      ? HubBadgeType.success
                      : HubBadgeType.neutral,
                  icon: PhosphorIcons.handsPraying,
                ),
                const SizedBox(width: HubSpacing.xs),
                HubBadge(
                  label: isUrdu
                      ? 'قرآن: ${widget.record.quranAdhkar.pagesReadToday.toLocalizedNumber(context)} صفحات'
                      : 'Quran: ${widget.record.quranAdhkar.pagesReadToday} pgs',
                  type: widget.record.quranAdhkar.pagesReadToday > 0
                      ? HubBadgeType.success
                      : HubBadgeType.neutral,
                  icon: PhosphorIcons.bookOpen,
                ),
                const SizedBox(width: HubSpacing.xs),
                if (widget.record.fasting != FastingType.none) ...[
                  HubBadge(
                    label: isUrdu ? 'روزہ' : 'Fasting',
                    type: HubBadgeType.warning,
                    icon: PhosphorIcons.sun,
                  ),
                  const SizedBox(width: HubSpacing.xs),
                ],
                if (widget.record.gaveSadaqah)
                  HubBadge(
                    label: isUrdu ? 'صدقہ' : 'Sadaqah',
                    type: HubBadgeType.warning,
                    icon: PhosphorIcons.heart,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayArrowButton extends StatelessWidget {
  const _DayArrowButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: enabled ? 0.07 : 0.03)
          : Colors.black.withValues(alpha: enabled ? 0.045 : 0.02),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? HubColors.textPrimary(isDark)
                : HubColors.textMuted(isDark).withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

class _ScoreArcPainter extends CustomPainter {
  const _ScoreArcPainter({
    required this.score,
    required this.isDark,
  });

  final double score;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 10) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.09)
          : const Color(0xFFE3DAC9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5;

    canvas.drawCircle(center, radius, trackPaint);

    if (score <= 0.002) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * score.clamp(0.0, 1.0);

    final arcColor =
        isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6.8;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _ScoreArcPainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.isDark != isDark;
  }
}
