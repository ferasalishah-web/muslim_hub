import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 1: Imperial Mushaf Tezhip & Shamsa Tapestry
/// Purpose: Designed exclusively for Quran Surah headers.
/// Concept: Sacred manuscript frontispiece (Unwan) with corner Tezhip arabesques,
/// geometric margin strapwork, and delicate hairline illuminations.
/// Engineered with subtle ambient depth so foreground text never collides.
class SurahMushafTezhipScene {
  const SurahMushafTezhipScene._();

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

    // 1. Double Outer Illuminated Manuscript Border (Hairline margins)
    const outerMargin = 8.0;
    const innerMargin = 14.0;
    final borderPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.22 : 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(outerMargin, outerMargin, w - (outerMargin * 2), h - (outerMargin * 2)),
        const Radius.circular(16),
      ),
      borderPaint,
    );

    final innerBorderPaint = Paint()
      ..color = primary.withValues(alpha: isDark ? 0.14 : 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(innerMargin, innerMargin, w - (innerMargin * 2), h - (innerMargin * 2)),
        const Radius.circular(12),
      ),
      innerBorderPaint,
    );

    // 2. Imperial Tezhip Corner Scrolls in all 4 corners
    HubArtPrimitives.drawTezhipCorner(
      canvas,
      const Offset(22, 22),
      isTopLeft: true,
      color: primary,
      gold: gold,
    );
    HubArtPrimitives.drawTezhipCorner(
      canvas,
      Offset(w - 22, 22),
      isTopLeft: false,
      color: primary,
      gold: gold,
    );
    HubArtPrimitives.drawTezhipCorner(
      canvas,
      Offset(22, h - 22),
      isTopLeft: false,
      color: primary,
      gold: gold,
    );
    HubArtPrimitives.drawTezhipCorner(
      canvas,
      Offset(w - 22, h - 22),
      isTopLeft: true,
      color: primary,
      gold: gold,
    );

    // 3. Subtle Ambient Sacred Watermark Lattice (Right flank, non-colliding)
    final rightCenterX = w * 0.86;
    final rightCenterY = h * 0.50;
    final rightRadius = h * 0.38;

    // Soft celestial golden aura
    canvas.drawCircle(
      Offset(rightCenterX, rightCenterY),
      rightRadius * 1.3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: isDark ? 0.10 : 0.05),
            gold.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(rightCenterX, rightCenterY), radius: rightRadius * 1.3)),
    );

    // Subtle 8-pointed star hairline watermark
    HubArtPrimitives.drawStar8(
      canvas,
      Offset(rightCenterX, rightCenterY),
      rightRadius * 0.70,
      gold.withValues(alpha: isDark ? 0.16 : 0.09),
      strokeOnly: true,
      strokeWidth: 0.75,
    );

    HubArtPrimitives.drawStar8(
      canvas,
      Offset(rightCenterX, rightCenterY),
      rightRadius * 0.42,
      primary.withValues(alpha: isDark ? 0.14 : 0.08),
      strokeOnly: true,
      strokeWidth: 0.65,
    );

    // 4. Delicate sacred manuscript gold sparkles
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.62, h * 0.20), 2.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.74, h * 0.80), 2.2, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.94, h * 0.18), 2.0, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.52, h * 0.84), 1.6, gold);
  }
}
