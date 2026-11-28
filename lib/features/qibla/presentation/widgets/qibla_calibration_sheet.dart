import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';

/// Modal bottom sheet guiding the user through the Figure-8 magnetometer calibration.
class QiblaCalibrationSheet extends StatefulWidget {
  const QiblaCalibrationSheet({super.key});

  static Future<void> show(BuildContext context) {
    return HubBottomSheet.show<void>(
      context: context,
      child: const QiblaCalibrationSheet(),
    );
  }

  @override
  State<QiblaCalibrationSheet> createState() => _QiblaCalibrationSheetState();
}

class _QiblaCalibrationSheetState extends State<QiblaCalibrationSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = HubColors.textPrimary(isDark);
    final textSecondary = HubColors.textSecondary(isDark);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text(
            'Calibrate Compass Sensor',
            style: TextStyle(
              color: textPrimary,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Wave your device in a smooth figure-8 motion',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSecondary,
              fontFamily: 'Urbanist',
              fontSize: 13,
            ),
          ),
          const SizedBox(height: HubSpacing.lg),

          // Animated Figure-8 Graphic
          SizedBox(
            width: 220,
            height: 110,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _Figure8Painter(
                    progress: _controller.value,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: HubSpacing.lg),

          // Pro-tips card (reusing HubCard)
          HubCard(
            isElevated: true,
            borderRadius: HubSpacing.radiusMd,
            padding: HubSpacing.cardPadding,
            child: Column(
              children: [
                _TipRow(
                  icon: Icons.shield_outlined,
                  text: 'Keep away from laptops, metallic cases, or magnets.',
                  isDark: isDark,
                ),
                const SizedBox(height: HubSpacing.xs),
                _TipRow(
                  icon: Icons.screen_rotation_outlined,
                  text: 'Rotate across all 3 axes for full magnetometer lock.',
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: HubSpacing.lg),

          // Done button
          HubTouchFeedback(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
            child: Container(
              width: double.infinity,
              height: 46,
              decoration: BoxDecoration(
                color: HubColors.sagePrimary,
                borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: HubColors.sagePrimary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'Calibration Done',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Urbanist',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  final IconData icon;
  final String text;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: HubColors.goldAccent,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: isDark
                  ? HubColors.darkTextSecondary
                  : HubColors.lightTextSecondary,
              fontFamily: 'Urbanist',
              fontSize: 12.5,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

/// CustomPainter that renders the Lemniscate of Bernoulli (Figure-8)
/// along with an orbiting gold/emerald beacon showing the motion trajectory.
class _Figure8Painter extends CustomPainter {
  const _Figure8Painter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final a = size.width * 0.42;

    // Draw the subtle dashed/continuous figure-8 track
    final trackPath = Path();
    const steps = 120;
    for (var i = 0; i <= steps; i++) {
      final t = (i / steps) * 2 * math.pi;
      final pt = _lemniscatePoint(t, a, center);
      if (i == 0) {
        trackPath.moveTo(pt.dx, pt.dy);
      } else {
        trackPath.lineTo(pt.dx, pt.dy);
      }
    }

    final trackPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.black.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(trackPath, trackPaint);

    // Orbiting particle (beacon)
    final currentT = progress * 2 * math.pi;
    final beaconPt = _lemniscatePoint(currentT, a, center);

    // Glow aura around beacon
    final glowPaint = Paint()
      ..color = HubColors.goldAccent.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(beaconPt, 9, glowPaint);

    // Core beacon
    final beaconPaint = Paint()
      ..color = HubColors.goldAccent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(beaconPt, 5, beaconPaint);

    // Central crosshair pivot
    final pivotPaint = Paint()
      ..color = HubColors.sagePrimary.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3, pivotPaint);
  }

  Offset _lemniscatePoint(double t, double a, Offset center) {
    final sinT = math.sin(t);
    final cosT = math.cos(t);
    final denom = 1 + sinT * sinT;
    final x = (a * cosT) / denom;
    final y = (a * sinT * cosT) / denom;
    return Offset(center.dx + x, center.dy + y);
  }

  @override
  bool shouldRepaint(_Figure8Painter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
