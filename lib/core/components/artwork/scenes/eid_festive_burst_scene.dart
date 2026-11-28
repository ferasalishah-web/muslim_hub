import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 9: Festive Starburst Fireworks (Fawwara), Celebration Ribbons & Charms
/// Purpose: Designed exclusively for Eid Celebrations (Eid al-Fitr & Eid al-Adha).
/// Concept: Joy, triumph, and gratitude. Radiating multi-tiered golden starbursts,
/// celebratory ribbon swags, and a festive crescent adorned with pendant charms.
class EidFestiveBurstScene {
  const EidFestiveBurstScene._();

  static void paint(
    Canvas canvas,
    Size size, {
    required bool isDark,
    required Color primary,
    required Color secondary,
    required Color gold,
    required Color softFill,
  }) {
    final w = size.width;
    final h = size.height;

    // 1. Celebratory Ribbon Swags across the top right
    final swag1 = Path()
      ..moveTo(w * 0.45, 0)
      ..quadraticBezierTo(w * 0.70, h * 0.22, w, 0);
    canvas.drawPath(
      swag1,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.35 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final swag2 = Path()
      ..moveTo(w * 0.60, 0)
      ..quadraticBezierTo(w * 0.80, h * 0.30, w, h * 0.12);
    canvas.drawPath(
      swag2,
      Paint()
        ..color = primary.withValues(alpha: isDark ? 0.25 : 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // 2. Multi-tier Festive Starburst Fireworks (Fawwara)
    final burstCenter1 = Offset(w * 0.82, h * 0.34);
    _drawStarburst(canvas, burstCenter1, 26.0, gold, isDark);

    final burstCenter2 = Offset(w * 0.66, h * 0.24);
    _drawStarburst(canvas, burstCenter2, 18.0, gold.withValues(alpha: 0.8), isDark);

    final burstCenter3 = Offset(w * 0.90, h * 0.62);
    _drawStarburst(canvas, burstCenter3, 14.0, gold.withValues(alpha: 0.7), isDark);

    // 3. Grand Eid Crescent Moon with Dangling Charm
    final moonCenter = Offset(w * 0.74, h * 0.72);
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      moonCenter,
      14.0,
      gold,
      isDark: isDark,
    );

    // Dangling star charm from lower crescent tip
    final charmStart = moonCenter + const Offset(4, 14);
    final charmEnd = charmStart + const Offset(0, 12);
    canvas.drawLine(
      charmStart,
      charmEnd,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.45 : 0.30)
        ..strokeWidth = 0.8,
    );
    HubArtPrimitives.drawStar8(canvas, charmEnd + const Offset(0, 4), 3.5, gold);

    // 4. Confetti & Sparkles
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.52, h * 0.14), 3.0, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.58, h * 0.44), 2.2, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.86, h * 0.16), 2.5, gold);
    HubArtPrimitives.drawStar5(canvas, Offset(w * 0.48, h * 0.30), 2.2, gold);
  }

  static void _drawStarburst(Canvas canvas, Offset center, double radius, Color gold, bool isDark) {
    final rayPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.30 : 0.20)
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi) / 6;
      final inner = radius * 0.35;
      final outer = (i % 2 == 0) ? radius : radius * 0.70;
      final p1 = center + Offset(math.cos(angle) * inner, math.sin(angle) * inner);
      final p2 = center + Offset(math.cos(angle) * outer, math.sin(angle) * outer);
      canvas.drawLine(p1, p2, rayPaint);
    }
    HubArtPrimitives.drawSparkle(canvas, center, 3.2, gold);
  }
}

