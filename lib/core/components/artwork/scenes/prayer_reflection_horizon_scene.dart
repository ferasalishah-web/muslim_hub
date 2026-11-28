import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 11: Tranquil Mosque Horizon & Reflective Water Courtyard (Hauz)
/// Purpose: Designed exclusively for Prayer Reflection & Daily Solitude.
/// Concept: Peaceful serenity. A calm mosque horizon mirrored gently in the waters
/// of an ablution courtyard (Hauz) beneath a tranquil twilight sky.
class PrayerReflectionHorizonScene {
  const PrayerReflectionHorizonScene._();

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
    final horizonY = h * 0.76;

    // 1. Water Courtyard (Hauz) pool below horizon
    final poolRect = Rect.fromLTWH(w * 0.40, horizonY, w * 0.60, h - horizonY);
    canvas.drawRect(poolRect, Paint()..color = softFill);

    // Subtle water ripple reflection lines
    final ripplePaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.20 : 0.12)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.65, horizonY + 6), Offset(w * 0.85, horizonY + 6), ripplePaint);
    canvas.drawLine(Offset(w * 0.70, horizonY + 12), Offset(w * 0.92, horizonY + 12), ripplePaint);
    canvas.drawLine(Offset(w * 0.60, horizonY + 18), Offset(w * 0.78, horizonY + 18), ripplePaint);

    // 2. Tranquil Central Mosque Dome on the horizon
    HubArtPrimitives.drawMosqueDomes(canvas, w * 0.78, horizonY, 24.0, primary, gold);

    // 3. Slender Minaret rising on the right
    HubArtPrimitives.drawMinaret(canvas, w * 0.92, horizonY, h * 0.28, 7.5, primary, gold);

    // 4. Crescent Moon with gentle halo
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      Offset(w * 0.60, h * 0.25),
      12.0,
      gold,
      isDark: isDark,
    );

    // 5. Evening Stars
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.48, h * 0.18), 2.5, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.70, h * 0.15), 2.0, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.86, h * 0.22), 1.8, gold);
  }
}

