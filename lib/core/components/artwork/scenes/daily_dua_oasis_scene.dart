import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 2: Desert Oasis at Night (Date Palms, Dunes & Resting Ground Fanous)
/// Purpose: Designed exclusively for Duas & Daily Supplications.
/// Concept: A peaceful desert night where the believer converses intimately with Allah.
/// Silhouetted date palm fronds (Nakhlah), gentle sand dune ripples, and a warm candlelit
/// Fanous resting securely on the ground (no arbitrary hanging chains or mosques).
class DailyDuaOasisScene {
  const DailyDuaOasisScene._();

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

    // 1. Soft Desert Sand Dunes (flowing curves)
    final bgDune = Path()
      ..moveTo(w * 0.40, h)
      ..quadraticBezierTo(w * 0.65, h * 0.82, w, h * 0.86)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(bgDune, Paint()..color = secondary);

    final fgDune = Path()
      ..moveTo(w * 0.55, h)
      ..quadraticBezierTo(w * 0.78, h * 0.88, w, h * 0.92)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(fgDune, Paint()..color = softFill);

    // 2. Date Palm Fronds (Nakhlah) arching gracefully overhead from upper right
    HubArtPrimitives.drawPalmBranch(
      canvas,
      Offset(w + 10, h * 0.22),
      w * 0.38,
      primary,
    );
    HubArtPrimitives.drawPalmBranch(
      canvas,
      Offset(w + 6, h * 0.38),
      w * 0.32,
      secondary,
    );

    // 3. Candlelit Fanous Resting on the Sand (standing base)
    // Placed on the gentle slope of the dune at (w * 0.86, h * 0.76)
    HubArtPrimitives.drawOrnateLantern(
      canvas,
      Offset(w * 0.86, h * 0.76),
      width: 18,
      height: 28,
      chainLength: 0,
      color: primary,
      gold: gold,
      isDark: isDark,
      restingOnGround: true,
    );

    // 4. Subtle pools of golden candlelight illuminating the sand around the lantern
    final candleCenter = Offset(w * 0.86, h * 0.90);
    final candleRect = Rect.fromCenter(center: candleCenter, width: 52, height: 18);
    canvas.drawOval(
      candleRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: isDark ? 0.18 : 0.12),
            gold.withValues(alpha: 0),
          ],
        ).createShader(candleRect),
    );

    // 5. Delicate distant crescent moon in the night sky
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      Offset(w * 0.64, h * 0.20),
      12.0,
      gold,
      isDark: isDark,
    );

    // 6. Desert Constellations & Quiet Stars
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.52, h * 0.14), 2.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.74, h * 0.10), 2.0, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.46, h * 0.32), 1.8, gold);
    HubArtPrimitives.drawStar5(canvas, Offset(w * 0.58, h * 0.38), 2.0, gold.withValues(alpha: 0.6));
  }
}

