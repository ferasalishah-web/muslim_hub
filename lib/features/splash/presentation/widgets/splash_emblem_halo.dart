import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';

/// Illuminated Antique Gold Rub-el-Hizb geometric halo framing the app emblem.
///
/// The center emblem renders steady on frame 1 for a seamless handoff from the
/// Android native splash, while the razor-sharp 1px geometric stroke traces
/// smoothly around it using GPU-friendly [PathMetric] progression.
class SplashEmblemHalo extends StatelessWidget {
  const SplashEmblemHalo({
    super.key,
    required this.progress,
    required this.isDark,
    this.size = 152,
  });

  final Animation<double> progress;
  final bool isDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final gold = HubColors.goldIcon(isDark);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: progress,
              builder: (_, _) => CustomPaint(
                size: Size.square(size),
                painter: _IlluminatedHaloPainter(
                  progress: progress.value,
                  gold: gold,
                  isDark: isDark,
                ),
              ),
            ),
          ),
          // Steady Warm Parchment emblem card — zero neon drop shadow
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: HubDesignTokens.parchmentSurface(isDark),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: HubColors.goldBorder(isDark),
                width: 1.0,
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/app_icon_ui.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  FlutterIslamicIcons.mosque,
                  size: 40,
                  color: gold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IlluminatedHaloPainter extends CustomPainter {
  const _IlluminatedHaloPainter({
    required this.progress,
    required this.gold,
    required this.isDark,
  });

  final double progress;
  final Color gold;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.47;
    final starHalf = size.width * 0.345;

    // 1. Subtle outer hairline ring
    final ringPaint = Paint()
      ..color = gold.withValues(alpha: (isDark ? 0.22 : 0.18) * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawCircle(center, outerRadius, ringPaint);

    // 2. Two rotated squares forming an 8-point Rub-el-Hizb, traced progressively
    final strokePaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.58 : 0.46)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawProgressiveSquare(canvas, center, starHalf, 0, progress, strokePaint);
    _drawProgressiveSquare(
      canvas,
      center,
      starHalf,
      math.pi / 4,
      progress,
      strokePaint,
    );

    // 3. Eight delicate vertex dots that bloom as the stroke completes
    final dotProgress = ((progress - 0.55) / 0.45).clamp(0.0, 1.0);
    if (dotProgress > 0) {
      final dotPaint = Paint()
        ..color = gold.withValues(alpha: (isDark ? 0.72 : 0.62) * dotProgress)
        ..style = PaintingStyle.fill;
      final dotRadius = 1.65 * dotProgress;
      final vertexDist = starHalf * math.sqrt2;
      for (var i = 0; i < 8; i++) {
        final angle = i * (math.pi / 4);
        final pt = Offset(
          center.dx + math.cos(angle) * vertexDist,
          center.dy + math.sin(angle) * vertexDist,
        );
        canvas.drawCircle(pt, dotRadius, dotPaint);
      }
    }
  }

  void _drawProgressiveSquare(
    Canvas canvas,
    Offset center,
    double halfSide,
    double rotation,
    double t,
    Paint paint,
  ) {
    final corners = <Offset>[
      Offset(-halfSide, -halfSide),
      Offset(halfSide, -halfSide),
      Offset(halfSide, halfSide),
      Offset(-halfSide, halfSide),
    ];

    final cosA = math.cos(rotation);
    final sinA = math.sin(rotation);
    final transformed = corners.map((p) {
      final rx = p.dx * cosA - p.dy * sinA;
      final ry = p.dx * sinA + p.dy * cosA;
      return Offset(center.dx + rx, center.dy + ry);
    }).toList(growable: false);

    final path = Path()
      ..moveTo(transformed[0].dx, transformed[0].dy)
      ..lineTo(transformed[1].dx, transformed[1].dy)
      ..lineTo(transformed[2].dx, transformed[2].dy)
      ..lineTo(transformed[3].dx, transformed[3].dy)
      ..close();

    for (final metric in path.computeMetrics()) {
      final extracted = metric.extractPath(0, metric.length * t.clamp(0.0, 1.0));
      canvas.drawPath(extracted, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _IlluminatedHaloPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark ||
      oldDelegate.gold != gold;
}

