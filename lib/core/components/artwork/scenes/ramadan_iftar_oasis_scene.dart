import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 8: Ramadan Hilal, Iftar Dates (Tamr), Water Ewer & Cairo Fanous
/// Purpose: Designed exclusively for Ramadan Fasting & Iftar moments.
/// Concept: The beloved symbols of the blessed month of fasting:
/// The sighting of the Ramadan crescent, the sunnah of breaking fast with dates and water,
/// and the majestic traditional Cairo Fanous.
class RamadanIftarOasisScene {
  const RamadanIftarOasisScene._();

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

    // 1. Grand Ramadan Hilal Crescent with Star
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      Offset(w * 0.74, h * 0.22),
      15.0,
      gold,
      isDark: isDark,
    );
    HubArtPrimitives.drawStar8(canvas, Offset(w * 0.62, h * 0.16), 5.0, gold);

    // 2. Traditional Cairo Fanous on right
    HubArtPrimitives.drawOrnateLantern(
      canvas,
      Offset(w * 0.88, h * 0.38),
      width: 20,
      height: 32,
      chainLength: h * 0.18,
      color: primary,
      gold: gold,
      isDark: isDark,
    );

    // 3. Date Palm Frond in top right corner
    HubArtPrimitives.drawPalmBranch(
      canvas,
      Offset(w + 8, h * 0.15),
      w * 0.35,
      secondary,
    );

    // 4. Iftar Tray (Dates & Water Ewer silhouette on table/ground)
    final trayBaseY = h * 0.86;
    final trayX = w * 0.82;

    // Ornate Tray Base
    final trayPath = Path()
      ..moveTo(trayX - 26, trayBaseY)
      ..lineTo(trayX + 26, trayBaseY)
      ..lineTo(trayX + 20, trayBaseY + 4)
      ..lineTo(trayX - 20, trayBaseY + 4)
      ..close();
    canvas.drawPath(trayPath, Paint()..color = secondary);

    // Traditional Water Ewer (Aftaba) silhouette
    final ewerPath = Path()
      ..moveTo(trayX - 16, trayBaseY)
      ..quadraticBezierTo(trayX - 20, trayBaseY - 14, trayX - 14, trayBaseY - 22)
      ..lineTo(trayX - 12, trayBaseY - 26)
      ..lineTo(trayX - 8, trayBaseY - 26)
      ..lineTo(trayX - 6, trayBaseY - 22)
      ..quadraticBezierTo(trayX, trayBaseY - 14, trayX - 4, trayBaseY)
      ..close();
    canvas.drawPath(ewerPath, Paint()..color = primary);

    // Ewer Spout & Handle
    final handlePath = Path()
      ..moveTo(trayX - 14, trayBaseY - 22)
      ..quadraticBezierTo(trayX - 22, trayBaseY - 18, trayX - 18, trayBaseY - 8);
    canvas.drawPath(
      handlePath,
      Paint()
        ..color = primary
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke,
    );

    // Dates (Tamr) stacked in bowl
    final datesBowl = Path()
      ..moveTo(trayX + 4, trayBaseY)
      ..quadraticBezierTo(trayX + 14, trayBaseY + 2, trayX + 24, trayBaseY)
      ..lineTo(trayX + 22, trayBaseY - 6)
      ..lineTo(trayX + 6, trayBaseY - 6)
      ..close();
    canvas.drawPath(datesBowl, Paint()..color = primary);

    // Individual date silhouettes
    canvas.drawOval(Rect.fromCenter(center: Offset(trayX + 11, trayBaseY - 8), width: 7, height: 4), Paint()..color = gold);
    canvas.drawOval(Rect.fromCenter(center: Offset(trayX + 17, trayBaseY - 8), width: 7, height: 4), Paint()..color = gold);
    canvas.drawOval(Rect.fromCenter(center: Offset(trayX + 14, trayBaseY - 11), width: 6, height: 4), Paint()..color = gold);

    // 5. Ramadan Sparkles
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.54, h * 0.18), 2.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.48, h * 0.36), 1.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.68, h * 0.44), 2.0, gold);
  }
}

