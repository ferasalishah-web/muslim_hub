import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 5: Sanctuary Arch (Bab al-Salam), Rehal with Ascending Rays & Dawn Swallows
/// Purpose: Designed exclusively for Onboarding Step 1 (Welcome / Sacred Initiation).
/// Concept: Crossing the threshold of peace. An open wooden bookstand (Rehal) radiating
/// the morning light of wisdom, framed by the ceremonial Bab al-Salam arch, accompanied
/// by tranquil swallows in flight.
class OnboardingSanctuaryScene {
  const OnboardingSanctuaryScene._();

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

    // 1. Ceremonial Grand Archway (Bab al-Salam) in top right
    final arch = Path()
      ..moveTo(w * 0.52, 0)
      ..quadraticBezierTo(w * 0.70, h * 0.44, w, h * 0.54)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(arch, Paint()..color = softFill);

    // Arch outline border
    final archStroke = Path()
      ..moveTo(w * 0.58, 0)
      ..quadraticBezierTo(w * 0.74, h * 0.40, w, h * 0.48);
    canvas.drawPath(
      archStroke,
      Paint()
        ..color = primary
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke,
    );

    // 2. Open Wooden Quran Stand (Rehal) radiating Divine Light
    // Centered gracefully on the lower-right quadrant
    final rehalCenter = Offset(w * 0.82, h * 0.76);
    HubArtPrimitives.drawRehal(
      canvas,
      rehalCenter,
      38.0,
      primary,
      gold,
    );

    // 3. Peaceful Morning Swallows (Tayr) soaring in dawn skies
    HubArtPrimitives.drawSwallow(canvas, Offset(w * 0.68, h * 0.24), 16.0, primary);
    HubArtPrimitives.drawSwallow(canvas, Offset(w * 0.84, h * 0.16), 12.0, secondary);
    HubArtPrimitives.drawSwallow(canvas, Offset(w * 0.92, h * 0.28), 10.0, secondary);

    // 4. Luminous Dawn Crescent with subtle warmth
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      Offset(w * 0.75, h * 0.12),
      12.0,
      gold,
      isDark: isDark,
    );

    // 5. Delicate morning sparkles
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.60, h * 0.36), 2.5, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.94, h * 0.42), 2.0, gold);
  }
}

