import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 6: Astronomical Astrolabe, 5-Prayer Sun Path & Holy Ka'bah Direction
/// Purpose: Designed exclusively for Onboarding Step 2 (Location, Prayer Times & Qibla).
/// Concept: The classical Islamic fusion of astronomy and devotion.
/// Features a calibrated historic Astrolabe dial, the parabolic solar trajectory of the 5
/// daily prayers, and an accurate vector ray pointing toward the Holy Ka'bah in Mecca.
class OnboardingAstrolabeQiblaScene {
  const OnboardingAstrolabeQiblaScene._();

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

    // 1. Classical Astrolabe Celestial Dial (positioned in upper right)
    final astrolabeCenter = Offset(w * 0.82, h * 0.32);
    final astrolabeRadius = math.min(w * 0.16, h * 0.28);
    HubArtPrimitives.drawAstrolabe(
      canvas,
      astrolabeCenter,
      astrolabeRadius,
      primary,
      gold,
    );

    // 2. Parabolic Solar Arc (Tracking the 5 Daily Prayer times across the horizon)
    final sunPath = Path()
      ..moveTo(w * 0.45, h * 0.78)
      ..quadraticBezierTo(w * 0.70, h * 0.36, w * 0.96, h * 0.74);

    canvas.drawPath(
      sunPath,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.35 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 5 Prayer Time Solar Nodes along the arc
    // Fajr, Dhuhr, Asr, Maghrib, Isha
    const prayerTValues = [0.08, 0.32, 0.52, 0.74, 0.94];
    final p0 = Offset(w * 0.45, h * 0.78);
    final p1 = Offset(w * 0.70, h * 0.36);
    final p2 = Offset(w * 0.96, h * 0.74);

    for (final t in prayerTValues) {
      final oneMinusT = 1.0 - t;
      final bx = oneMinusT * oneMinusT * p0.dx + 2 * oneMinusT * t * p1.dx + t * t * p2.dx;
      final by = oneMinusT * oneMinusT * p0.dy + 2 * oneMinusT * t * p1.dy + t * t * p2.dy;

      canvas.drawCircle(Offset(bx, by), 3.0, Paint()..color = gold);
      canvas.drawCircle(
        Offset(bx, by),
        5.5,
        Paint()
          ..color = gold.withValues(alpha: isDark ? 0.25 : 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }

    // 3. Qibla Directional Vector Ray toward Mecca
    final kaabaPos = Offset(w * 0.84, h * 0.82);
    final qiblaRay = Paint()
      ..color = primary.withValues(alpha: isDark ? 0.45 : 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Dashed ray from Astrolabe down to Ka'bah
    canvas.drawLine(
      Offset(astrolabeCenter.dx, astrolabeCenter.dy + astrolabeRadius + 4),
      Offset(kaabaPos.dx, kaabaPos.dy - 22),
      qiblaRay,
    );

    // 4. The Sacred Ka'bah Cubic Silhouette with Golden Kiswah Band
    HubArtPrimitives.drawKaabaSilhouette(
      canvas,
      kaabaPos,
      28.0,
      primary,
      gold,
    );

    // 5. Qibla Beacon Star atop the Ka'bah
    HubArtPrimitives.drawStar8(canvas, Offset(kaabaPos.dx, kaabaPos.dy - 20), 4.5, gold);

    // 6. Cardinal Compass Sparkles
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.58, h * 0.22), 2.5, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.65, h * 0.58), 2.0, gold);
  }
}

