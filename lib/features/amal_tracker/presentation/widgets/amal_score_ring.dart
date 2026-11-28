import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class AmalScoreRing extends StatefulWidget {
  const AmalScoreRing({super.key, required this.record, this.onTap});

  final DailyAmalRecord record;
  final VoidCallback? onTap;

  @override
  State<AmalScoreRing> createState() => _AmalScoreRingState();
}

class _AmalScoreRingState extends State<AmalScoreRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  late Animation<double> _scoreAnimation;
  double _currentProgress = 0.0;
  late double _targetProgress;

  bool get _isTestBinding =>
      Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    _targetProgress = (widget.record.spiritualScore / 100.0).clamp(0.0, 1.0);
    _progressController = AnimationController(
      vsync: this,
      duration: _isTestBinding
          ? Duration.zero
          : const Duration(milliseconds: 700),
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
    final score = widget.record.spiritualScore;
    final useWarmAccent = score < 40;

    return HubCard(
      onTap: widget.onTap,
      padding: HubSpacing.cardPadding,
      child: Column(
        children: [
          Row(
            children: [
              // Single clean radial progress ring (no yellow mid-sweep flip or overlapping dots)
              RepaintBoundary(
                child: SizedBox(
                  width: 86,
                  height: 86,
                  child: AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, _) {
                      final animatedProgress = _scoreAnimation.value.clamp(
                        0.0,
                        1.0,
                      );
                      final displayedPercent = (animatedProgress * 100).round();
                      return CustomPaint(
                        painter: _ScoreArcPainter(
                          score: animatedProgress,
                          useWarmAccent: useWarmAccent,
                          isDark: isDark,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${displayedPercent.toLocalizedNumber(context)}%',
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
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
                                  fontFamily: isUrdu
                                      ? HubTypography.urduFontFamily
                                      : 'Urbanist',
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
                  ),
                ),
              ),

              const SizedBox(width: HubSpacing.lg),

              // Summary Text & Stats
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
                                ? Icons.arrow_back_ios_new_rounded
                                : Icons.arrow_forward_ios_rounded,
                            size: 13,
                            color: HubColors.textMuted(isDark),
                          ),
                      ],
                    ),
                    const SizedBox(height: HubSpacing.xxs),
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
                        fontFamily: isUrdu
                            ? HubTypography.urduFontFamily
                            : 'Urbanist',
                        fontSize: 12,
                        color: HubColors.textSecondary(isDark),
                        height: isUrdu ? 1.45 : 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: HubSpacing.md),

          // Badges Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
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
                  icon: PhosphorIcons.sparkle,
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

class _ScoreArcPainter extends CustomPainter {
  final double score;
  final bool useWarmAccent;
  final bool isDark;

  _ScoreArcPainter({
    required this.score,
    required this.useWarmAccent,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 10) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle recessed track
    final trackPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.08)
          : HubColors.borderSubtle(false)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5;

    canvas.drawCircle(center, radius, trackPaint);

    if (score <= 0.002) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * score.clamp(0.0, 1.0);

    final arcColor = useWarmAccent
        ? (isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706))
        : (isDark ? const Color(0xFF10B981) : const Color(0xFF059669));

    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6.8;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _ScoreArcPainter oldDelegate) {
    return oldDelegate.score != score ||
        oldDelegate.useWarmAccent != useWarmAccent ||
        oldDelegate.isDark != isDark;
  }
}
