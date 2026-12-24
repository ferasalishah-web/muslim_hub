import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Modal bottom sheet guiding the user through the Figure-8 magnetometer calibration.
class QiblaCalibrationSheet extends StatefulWidget {
  const QiblaCalibrationSheet({super.key});

  static Future<void> show(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'کمپاس سینسر کیلیبریٹ کریں' : 'Calibrate Compass Sensor',
      subtitle: isUrdu
          ? 'اپنے فون کو ہموار 8 کی شکل میں گھمائیں'
          : 'Wave your device in a smooth figure-8 motion',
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
    );
    if (!isTestBinding) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Animated Figure-8 Graphic
          Center(
            child: SizedBox(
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
          ),
          const SizedBox(height: HubSpacing.md),

          // Warm Parchment Pro-Tips Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF221F1A)
                  : const Color(0xFFF5EFE4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: HubColors.goldAccent.withValues(
                  alpha: isDark ? 0.24 : 0.20,
                ),
              ),
            ),
            child: Column(
              children: [
                _TipRow(
                  icon: Icons.shield_outlined,
                  text: isUrdu
                      ? 'لیپ ٹاپ، دھاتی کور اور مقناطیس سے دور رکھیں۔'
                      : 'Keep away from laptops, metallic cases, or magnets.',
                  isDark: isDark,
                ),
                const SizedBox(height: HubSpacing.xs),
                _TipRow(
                  icon: Icons.screen_rotation_outlined,
                  text: isUrdu
                      ? 'درست قبلہ سمت کے لیے فون کو تینوں زاویوں میں گھمائیں۔'
                      : 'Rotate across all 3 axes for full magnetometer lock.',
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: HubSpacing.lg),

          HubSheetPrimaryButton(
            label: isUrdu ? 'کیلیبریشن مکمل' : 'Calibration Done',
            onTap: () => Navigator.of(context).pop(),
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
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 16,
            color: HubColors.goldAccent,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: HubColors.textSecondary(isDark),
              fontFamily: localizedFontFamily(context),
              fontSize: 12.5,
              height: isUrdu ? 1.5 : 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

/// CustomPainter that renders the Lemniscate of Bernoulli (Figure-8)
/// along with an orbiting gold beacon showing the motion trajectory.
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
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.black.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(trackPath, trackPaint);

    final currentT = progress * 2 * math.pi;
    final beaconPt = _lemniscatePoint(currentT, a, center);

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          HubColors.goldAccent.withValues(alpha: 0.42),
          HubColors.goldAccent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: beaconPt, radius: 13));
    canvas.drawCircle(beaconPt, 13, glowPaint);

    final beaconPaint = Paint()
      ..color = HubColors.goldAccent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(beaconPt, 5, beaconPaint);

    final pivotPaint = Paint()
      ..color = HubColors.goldAccent.withValues(alpha: 0.35)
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
