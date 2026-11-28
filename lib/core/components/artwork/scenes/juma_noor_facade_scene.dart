import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 4: Grand Courtyard Mosque Facade & Descending Nur Pillar
/// Purpose: Designed exclusively for Friday Sunnah (Jumu'ah Mubarak).
/// Concept: Direct visual translation of the Friday Hadith:
/// "Whoever reads Surah Al-Kahf on Friday, Allah will illuminate for him light between the two Fridays."
/// Features a grand symmetrical mosque sanctuary facade with a radiant vertical pillar
/// of celestial Noor descending directly from heaven onto the congregation.
class JumaNoorFacadeScene {
  const JumaNoorFacadeScene._();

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

    // 1. Descending Pillar of Divine Light (Nur between the two Fridays)
    // Symmetrical soft vertical beam descending onto the sanctuary
    final nurWidth = w * 0.28;
    final nurX = w * 0.80;
    final nurRect = Rect.fromLTWH(nurX - (nurWidth / 2), 0, nurWidth, h * 0.90);

    canvas.drawRect(
      nurRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            gold.withValues(alpha: isDark ? 0.22 : 0.15),
            gold.withValues(alpha: isDark ? 0.08 : 0.04),
            gold.withValues(alpha: 0.0),
          ],
        ).createShader(nurRect),
    );

    // Fine celestial light rays within the pillar
    final rayPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.25 : 0.16)
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(nurX, 0), Offset(nurX, h * 0.85), rayPaint);
    canvas.drawLine(Offset(nurX - 16, 0), Offset(nurX - 14, h * 0.85), rayPaint);
    canvas.drawLine(Offset(nurX + 16, 0), Offset(nurX + 14, h * 0.85), rayPaint);

    // 2. Grand Sanctuary Facade Base (Sahn Courtyard Wall)
    final facadeBaseY = h * 0.86;
    final facadePath = Path()
      ..moveTo(w * 0.60, h)
      ..lineTo(w * 0.60, facadeBaseY)
      ..lineTo(w, facadeBaseY)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(facadePath, Paint()..color = softFill);

    // Courtyard arcades (pointed Islamic arches along the wall)
    final archPaint = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (double ax = w * 0.65; ax <= w * 0.95; ax += 22.0) {
      final arch = Path()
        ..moveTo(ax - 7, facadeBaseY)
        ..lineTo(ax - 7, facadeBaseY - 10)
        ..quadraticBezierTo(ax, facadeBaseY - 18, ax + 7, facadeBaseY - 10)
        ..lineTo(ax + 7, facadeBaseY);
      canvas.drawPath(arch, archPaint);
    }

    // 3. Central Grand Mihrab Iwan Arch (illuminated portal)
    final iwanX = nurX;
    final iwanPath = Path()
      ..moveTo(iwanX - 18, facadeBaseY)
      ..lineTo(iwanX - 18, facadeBaseY - 24)
      ..quadraticBezierTo(iwanX, facadeBaseY - 38, iwanX + 18, facadeBaseY - 24)
      ..lineTo(iwanX + 18, facadeBaseY)
      ..close();
    canvas.drawPath(iwanPath, Paint()..color = primary.withValues(alpha: primary.a * 0.9));

    // 4. Central Sanctuary Dome above the Iwan
    HubArtPrimitives.drawMosqueDomes(canvas, iwanX, facadeBaseY - 24, 20.0, primary, gold);

    // 5. Flanking Minarets at courtyard flanks
    HubArtPrimitives.drawMinaret(canvas, w * 0.66, facadeBaseY, h * 0.32, 7.0, secondary, gold);
    HubArtPrimitives.drawMinaret(canvas, w * 0.95, facadeBaseY, h * 0.28, 7.5, primary, gold);

    // 6. Friday Celestial Star & Radiance in the upper sky
    HubArtPrimitives.drawStar8(canvas, Offset(nurX, h * 0.14), 7.0, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.62, h * 0.22), 3.0, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.94, h * 0.20), 2.5, gold);
  }
}
