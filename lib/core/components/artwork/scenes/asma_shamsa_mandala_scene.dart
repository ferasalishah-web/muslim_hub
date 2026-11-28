import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 10: 16-Point Sacred Solar Rosette (Shamsa / Khatim Sulayman)
/// Purpose: Designed exclusively for Asma Ul Husna (The 99 Beautiful Names of Allah).
/// Concept: Divine transcendence and perfection. A centered geometric solar mandala
/// radiating soft golden Noor, interlocking sacred stars, and corner arabesques.
class AsmaShamsaMandalaScene {
  const AsmaShamsaMandalaScene._();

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
    final center = Offset(w * 0.50, h * 0.48);

    // 1. Soft Radial Divine Aura behind the Sacred Name
    final auraRadius = math.min(w * 0.38, h * 0.65);
    canvas.drawCircle(
      center,
      auraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: isDark ? 0.20 : 0.12),
            gold.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: auraRadius)),
    );

    // 2. Concentric Sacred 8-Pointed Stars (Rub el Hizb)
    HubArtPrimitives.drawStar8(
      canvas,
      center,
      auraRadius * 0.88,
      secondary.withValues(alpha: isDark ? 0.20 : 0.12),
      strokeOnly: true,
      strokeWidth: 1.0,
    );

    HubArtPrimitives.drawStar8(
      canvas,
      center,
      auraRadius * 0.72,
      gold.withValues(alpha: isDark ? 0.35 : 0.22),
      strokeOnly: true,
      strokeWidth: 0.8,
    );

    HubArtPrimitives.drawStar8(
      canvas,
      center,
      auraRadius * 0.50,
      primary.withValues(alpha: isDark ? 0.16 : 0.10),
      strokeOnly: true,
      strokeWidth: 0.8,
    );

    // 3. 16 Radiating Celestial Light Rays from center
    final rayPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.25 : 0.15)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final r1 = auraRadius * 0.90;
    final r2 = auraRadius * 1.15;
    for (int i = 0; i < 16; i++) {
      final angle = (i * math.pi) / 8;
      final p1 = center + Offset(math.cos(angle) * r1, math.sin(angle) * r1);
      final p2 = center + Offset(math.cos(angle) * r2, math.sin(angle) * r2);
      canvas.drawLine(p1, p2, rayPaint);
    }

    // 4. Corner Tezhip Arabesques
    HubArtPrimitives.drawTezhipCorner(canvas, const Offset(18, 18), isTopLeft: true, color: primary, gold: gold);
    HubArtPrimitives.drawTezhipCorner(canvas, Offset(w - 18, 18), isTopLeft: false, color: primary, gold: gold);

    // 5. Celestial Sparkles in corners
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.14, h * 0.20), 2.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.86, h * 0.20), 2.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.80, h * 0.80), 2.2, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.20, h * 0.80), 2.2, gold);
  }
}

