import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Reusable mathematical vector primitives for Muslim Hub bespoke artwork.
/// Clean, deterministic, hardware-accelerated 2D canvas drawing routines.
class HubArtPrimitives {
  const HubArtPrimitives._();

  /// Draws a clean vector crescent moon
  static void drawCrescent(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Path()..addOval(
        Rect.fromCircle(
          center: center + Offset(radius * 0.44, -radius * 0.24),
          radius: radius * 0.84,
        ),
      ),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Draws a Golden Crescent Moon with subtle atmospheric halo
  static void drawCrescentWithGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color, {
    required bool isDark,
  }) {
    canvas.drawCircle(
      center,
      radius * 1.8,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: isDark ? 0.14 : 0.08),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.8)),
    );
    drawCrescent(canvas, center, radius, color);
  }

  /// Draws an authentic Islamic Eight-Pointed Star (Rub el Hizb)
  static void drawStar8(
    Canvas canvas,
    Offset center,
    double radius,
    Color color, {
    bool strokeOnly = false,
    double strokeWidth = 1.0,
  }) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final r = (i % 2 == 0) ? radius : radius * 0.52;
      final angle = (i * math.pi) / 8 - (math.pi / 2);
      final pt = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    final paint = Paint()..color = color;
    if (strokeOnly) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
    }
    canvas.drawPath(path, paint);
  }

  /// Draws a 5-pointed star
  static void drawStar5(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = (i % 2 == 0) ? radius : radius * 0.42;
      final angle = (i * math.pi) / 5 - (math.pi / 2);
      final pt = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Draws a 4-point celestial diamond sparkle
  static void drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final inner = r * 0.26;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + inner, c.dy - inner, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + inner, c.dy + inner, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - inner, c.dy + inner, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - inner, c.dy - inner, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Draws an authentic Islamic Fanous (Lantern) with hanging chain, glass facet body, and candle glow
  static void drawOrnateLantern(
    Canvas canvas,
    Offset center, {
    required double width,
    required double height,
    required double chainLength,
    required Color color,
    required Color gold,
    required bool isDark,
    bool restingOnGround = false,
  }) {
    final x = center.dx;
    final y = center.dy;
    final halfW = width / 2;
    final halfH = height / 2;

    // 1. Hanging Chain or Standing Base
    if (!restingOnGround && chainLength > 0) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, y - halfH),
        Paint()
          ..color = color
          ..strokeWidth = 0.9,
      );
    }

    // 2. Warm Candle Glow
    canvas.drawCircle(
      Offset(x, y),
      width * 1.2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: isDark ? 0.20 : 0.12),
            gold.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(x, y), radius: width * 1.2)),
    );

    // 3. Lantern Cap
    final capPath = Path()
      ..moveTo(x - halfW * 0.6, y - halfH)
      ..lineTo(x + halfW * 0.6, y - halfH)
      ..lineTo(x + halfW * 0.9, y - halfH * 0.5)
      ..lineTo(x - halfW * 0.9, y - halfH * 0.5)
      ..close();
    canvas.drawPath(capPath, Paint()..color = color);

    // 4. Faceted Glass Body
    final bodyPath = Path()
      ..moveTo(x - halfW * 0.9, y - halfH * 0.5)
      ..lineTo(x + halfW * 0.9, y - halfH * 0.5)
      ..lineTo(x + halfW, y + halfH * 0.4)
      ..lineTo(x, y + halfH)
      ..lineTo(x - halfW, y + halfH * 0.4)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = color);

    // Inner warm flame core
    canvas.drawCircle(
      Offset(x, y),
      width * 0.24,
      Paint()..color = gold.withValues(alpha: 0.8),
    );

    // Glass lattice line
    canvas.drawLine(
      Offset(x, y - halfH * 0.5),
      Offset(x, y + halfH * 0.9),
      Paint()
        ..color = gold.withValues(alpha: 0.4)
        ..strokeWidth = 0.8,
    );

    // Base finial or stand
    if (restingOnGround) {
      // Standing foot
      canvas.drawLine(
        Offset(x - halfW * 0.6, y + halfH + 3),
        Offset(x + halfW * 0.6, y + halfH + 3),
        Paint()
          ..color = gold
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    } else {
      // Hanging finial
      canvas.drawLine(
        Offset(x, y + halfH),
        Offset(x, y + halfH + 4),
        Paint()
          ..color = gold
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// Draws an authentic Ottoman Minaret
  static void drawMinaret(
    Canvas canvas,
    double x,
    double baseY,
    double topY,
    double width,
    Color color,
    Color gold,
  ) {
    final halfW = width / 2;
    final path = Path()
      ..moveTo(x - halfW, baseY)
      ..lineTo(x - halfW * 0.8, topY + 28)
      ..lineTo(x - halfW * 1.3, topY + 28)
      ..lineTo(x - halfW * 1.3, topY + 24)
      ..lineTo(x - halfW * 0.7, topY + 24)
      ..lineTo(x - halfW * 0.6, topY + 14)
      ..lineTo(x - halfW * 1.0, topY + 14)
      ..lineTo(x - halfW * 1.0, topY + 11)
      ..lineTo(x - halfW * 0.5, topY + 11)
      ..lineTo(x, topY)
      ..lineTo(x + halfW * 0.5, topY + 11)
      ..lineTo(x + halfW * 1.0, topY + 11)
      ..lineTo(x + halfW * 1.0, topY + 14)
      ..lineTo(x + halfW * 0.6, topY + 14)
      ..lineTo(x + halfW * 0.7, topY + 24)
      ..lineTo(x + halfW * 1.3, topY + 24)
      ..lineTo(x + halfW * 1.3, topY + 28)
      ..lineTo(x + halfW * 0.8, topY + 28)
      ..lineTo(x + halfW, baseY)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
    drawCrescent(canvas, Offset(x, topY - 3), 3.0, gold);
  }

  /// Draws a central Ottoman/Onion Dome with flanking half-domes
  static void drawMosqueDomes(
    Canvas canvas,
    double centerX,
    double baseY,
    double radius,
    Color color,
    Color gold,
  ) {
    final domePath = Path()
      ..moveTo(centerX - radius, baseY)
      ..lineTo(centerX - radius, baseY - radius * 0.45)
      ..quadraticBezierTo(centerX - radius * 0.95, baseY - radius * 1.35, centerX, baseY - radius * 1.70)
      ..quadraticBezierTo(centerX + radius * 0.95, baseY - radius * 1.35, centerX + radius, baseY - radius * 0.45)
      ..lineTo(centerX + radius, baseY)
      ..close();
    canvas.drawPath(domePath, Paint()..color = color);
    drawCrescent(canvas, Offset(centerX, baseY - radius * 1.70 - 4), 4.0, gold);

    final leftDomePath = Path()
      ..moveTo(centerX - radius * 1.6, baseY)
      ..quadraticBezierTo(centerX - radius * 1.3, baseY - radius * 0.8, centerX - radius * 0.8, baseY - radius * 0.45)
      ..lineTo(centerX - radius * 0.8, baseY)
      ..close();
    canvas.drawPath(leftDomePath, Paint()..color = color.withValues(alpha: color.a * 0.8));
  }

  /// Draws an authentic silhouetted date palm frond (Nakhlah)
  static void drawPalmBranch(Canvas canvas, Offset base, double length, Color color) {
    final stemPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx - length * 0.45,
        base.dy - length * 0.7,
        base.dx - length * 0.85,
        base.dy - length * 0.9,
      );

    canvas.drawPath(
      stemPath,
      Paint()
        ..color = color
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke,
    );

    final leafPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.85)
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (double t = 0.25; t <= 0.95; t += 0.08) {
      final p0 = base;
      final p1 = Offset(base.dx - length * 0.45, base.dy - length * 0.7);
      final p2 = Offset(base.dx - length * 0.85, base.dy - length * 0.9);
      final oneMinusT = 1.0 - t;
      final bx = oneMinusT * oneMinusT * p0.dx + 2 * oneMinusT * t * p1.dx + t * t * p2.dx;
      final by = oneMinusT * oneMinusT * p0.dy + 2 * oneMinusT * t * p1.dy + t * t * p2.dy;

      final leafLength = 12.0 * (1.0 - t * 0.4);
      canvas.drawLine(Offset(bx, by), Offset(bx - leafLength * 0.8, by - leafLength * 0.5), leafPaint);
      canvas.drawLine(Offset(bx, by), Offset(bx + leafLength * 0.3, by - leafLength * 0.8), leafPaint);
    }
  }

  /// Draws a graceful swallow in flight
  static void drawSwallow(Canvas canvas, Offset pos, double size, Color color) {
    final x = pos.dx;
    final y = pos.dy;
    final half = size / 2;
    final path = Path()
      ..moveTo(x - half, y)
      ..quadraticBezierTo(x - half * 0.4, y - half * 0.7, x, y - half * 0.1)
      ..quadraticBezierTo(x + half * 0.4, y - half * 0.7, x + half, y)
      ..quadraticBezierTo(x + half * 0.3, y - half * 0.2, x, y + half * 0.2)
      ..quadraticBezierTo(x - half * 0.3, y - half * 0.2, x - half, y)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Draws a sacred wooden X-frame bookstand (Rehal) with open Quran pages and ascending Nur
  static void drawRehal(Canvas canvas, Offset center, double size, Color color, Color gold) {
    final cx = center.dx;
    final cy = center.dy;
    final half = size / 2;

    // Upward Nur light radiance rays
    final nurPaint = Paint()
      ..color = gold.withValues(alpha: 0.22)
      ..strokeWidth = 1.0;
    for (int i = -2; i <= 2; i++) {
      canvas.drawLine(
        Offset(cx + i * 5.0, cy - half * 0.4),
        Offset(cx + i * 11.0, cy - half * 1.5),
        nurPaint,
      );
    }

    final legPaint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx - half * 0.7, cy - half * 0.2), Offset(cx + half * 0.7, cy + half * 0.6), legPaint);
    canvas.drawLine(Offset(cx + half * 0.7, cy - half * 0.2), Offset(cx - half * 0.7, cy + half * 0.6), legPaint);

    final bookPath = Path()
      ..moveTo(cx, cy - half * 0.2)
      ..quadraticBezierTo(cx - half * 0.5, cy - half * 0.6, cx - half * 0.9, cy - half * 0.4)
      ..lineTo(cx - half * 0.85, cy - half * 0.2)
      ..quadraticBezierTo(cx - half * 0.45, cy - half * 0.38, cx, cy - half * 0.1)
      ..quadraticBezierTo(cx + half * 0.45, cy - half * 0.38, cx + half * 0.85, cy - half * 0.2)
      ..lineTo(cx + half * 0.9, cy - half * 0.4)
      ..quadraticBezierTo(cx + half * 0.5, cy - half * 0.6, cx, cy - half * 0.2)
      ..close();

    canvas.drawPath(bookPath, Paint()..color = color);

    canvas.drawLine(
      Offset(cx, cy - half * 0.1),
      Offset(cx, cy + half * 0.4),
      Paint()
        ..color = gold
        ..strokeWidth = 1.0,
    );
  }

  /// Draws the Sacred Ka'bah cubic silhouette
  static void drawKaabaSilhouette(Canvas canvas, Offset center, double size, Color color, Color gold) {
    final cx = center.dx;
    final cy = center.dy;
    final half = size / 2;

    // Isometric Cube base of Holy Ka'bah
    final frontFace = Path()
      ..moveTo(cx - half, cy - half * 0.6)
      ..lineTo(cx, cy - half)
      ..lineTo(cx + half, cy - half * 0.6)
      ..lineTo(cx + half, cy + half * 0.8)
      ..lineTo(cx, cy + half * 1.2)
      ..lineTo(cx - half, cy + half * 0.8)
      ..close();
    canvas.drawPath(frontFace, Paint()..color = color);

    // Golden Kiswah Band (Hizam)
    final kiswahBand = Path()
      ..moveTo(cx - half, cy - half * 0.2)
      ..lineTo(cx, cy - half * 0.6)
      ..lineTo(cx + half, cy - half * 0.2)
      ..lineTo(cx + half, cy - half * 0.05)
      ..lineTo(cx, cy - half * 0.45)
      ..lineTo(cx - half, cy - half * 0.05)
      ..close();
    canvas.drawPath(kiswahBand, Paint()..color = gold.withValues(alpha: 0.8));

    // Subtle center division line
    canvas.drawLine(
      Offset(cx, cy - half),
      Offset(cx, cy + half * 1.2),
      Paint()
        ..color = gold.withValues(alpha: 0.4)
        ..strokeWidth = 0.8,
    );
  }

  /// Draws an authentic historic Islamic astrolabe celestial dial
  static void drawAstrolabe(Canvas canvas, Offset center, double radius, Color color, Color gold) {
    final ringRadius = radius * 0.18;
    final ringCenter = Offset(center.dx, center.dy - radius - ringRadius * 0.8);
    canvas.drawCircle(
      ringCenter,
      ringRadius,
      Paint()
        ..color = gold.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi) / 6;
      final outerPt = center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      final innerPt = center + Offset(math.cos(angle) * (radius - 4.5), math.sin(angle) * (radius - 4.5));
      canvas.drawLine(
        outerPt,
        innerPt,
        Paint()
          ..color = gold.withValues(alpha: 0.4)
          ..strokeWidth = 1.0,
      );
    }

    canvas.drawCircle(
      center,
      radius * 0.72,
      Paint()
        ..color = color.withValues(alpha: color.a * 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    drawStar8(canvas, center, radius * 0.16, gold);
  }

  /// Draws 3 concentric acoustic resonance arcs radiating outward
  static void drawAdhanWaves(Canvas canvas, Offset origin, Color gold) {
    final radii = [24.0, 44.0, 68.0];
    final opacities = [0.45, 0.30, 0.18];
    final strokeWidths = [1.2, 1.0, 0.8];

    for (int i = 0; i < 3; i++) {
      final rect = Rect.fromCircle(center: origin, radius: radii[i]);
      canvas.drawArc(
        rect,
        math.pi * 0.75,
        math.pi * 0.50,
        false,
        Paint()
          ..color = gold.withValues(alpha: opacities[i])
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidths[i]
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// Draws a graceful cascading string of Tasbih prayer beads with decorative tassel
  static void drawTasbih(Canvas canvas, Offset start, Color color, Color gold) {
    final x = start.dx;
    final y = start.dy;

    final beadOffsets = [
      Offset(x, y),
      Offset(x + 5, y + 8),
      Offset(x + 12, y + 16),
      Offset(x + 20, y + 23),
      Offset(x + 30, y + 28),
      Offset(x + 40, y + 29),
      Offset(x + 50, y + 26),
      Offset(x + 58, y + 20),
      Offset(x + 64, y + 12),
      Offset(x + 67, y + 3),
      Offset(x + 65, y - 6),
      Offset(x + 58, y - 13),
      Offset(x + 48, y - 17),
      Offset(x + 36, y - 18),
      Offset(x + 24, y - 15),
      Offset(x + 13, y - 9),
      Offset(x + 4, y - 2),
    ];

    final beadPaint = Paint()..color = color;
    for (final pt in beadOffsets) {
      canvas.drawCircle(pt, 2.2, beadPaint);
    }

    final imamPt = Offset(x, y + 4);
    canvas.drawCircle(imamPt, 3.2, Paint()..color = gold);

    canvas.drawLine(imamPt, Offset(imamPt.dx - 4, imamPt.dy + 16), Paint()..color = gold.withValues(alpha: 0.6)..strokeWidth = 1.0);
    canvas.drawLine(imamPt, Offset(imamPt.dx, imamPt.dy + 18), Paint()..color = gold.withValues(alpha: 0.7)..strokeWidth = 1.2);
    canvas.drawLine(imamPt, Offset(imamPt.dx + 4, imamPt.dy + 16), Paint()..color = gold.withValues(alpha: 0.6)..strokeWidth = 1.0);
  }

  /// Draws an imperial Ottoman Tezhip (illuminated manuscript) corner scroll
  static void drawTezhipCorner(
    Canvas canvas,
    Offset origin, {
    required bool isTopLeft,
    required Color color,
    required Color gold,
  }) {
    final dx = isTopLeft ? 1.0 : -1.0;
    final dy = isTopLeft ? 1.0 : -1.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final scroll = Path()
      ..moveTo(origin.dx, origin.dy + 26 * dy)
      ..quadraticBezierTo(origin.dx, origin.dy, origin.dx + 26 * dx, origin.dy)
      ..moveTo(origin.dx + 6 * dx, origin.dy + 18 * dy)
      ..quadraticBezierTo(origin.dx + 6 * dx, origin.dy + 6 * dy, origin.dx + 18 * dx, origin.dy + 6 * dy);
    canvas.drawPath(scroll, paint);

    drawStar8(canvas, Offset(origin.dx + 12 * dx, origin.dy + 12 * dy), 3.5, gold);
  }

  /// Draws the Sacred Tree of Good Deeds (Shajarat al-Khayr) for Sadaqah Jariyah
  static void drawTreeOfGoodness(
    Canvas canvas,
    Offset trunkBase,
    double height,
    Color color,
    Color gold,
  ) {
    final x = trunkBase.dx;
    final y = trunkBase.dy;

    // Firm Trunk and Roots (Surah Ibrahim: "asluha thabit")
    final trunkPath = Path()
      ..moveTo(x - 3, y)
      ..quadraticBezierTo(x - 2, y - height * 0.35, x - 1, y - height * 0.65)
      ..lineTo(x + 1, y - height * 0.65)
      ..quadraticBezierTo(x + 2, y - height * 0.35, x + 3, y)
      ..close();
    canvas.drawPath(trunkPath, Paint()..color = color);

    // Deep roots anchoring into ground
    canvas.drawLine(Offset(x - 3, y), Offset(x - 8, y + 4), Paint()..color = color..strokeWidth = 1.2);
    canvas.drawLine(Offset(x + 3, y), Offset(x + 8, y + 4), Paint()..color = color..strokeWidth = 1.2);

    // Branching boughs reaching skyward ("wa far'uha fi al-sama'")
    final branchPaint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Left branch
    final leftBough = Path()
      ..moveTo(x, y - height * 0.5)
      ..quadraticBezierTo(x - height * 0.25, y - height * 0.65, x - height * 0.35, y - height * 0.85);
    canvas.drawPath(leftBough, branchPaint);

    // Right branch
    final rightBough = Path()
      ..moveTo(x, y - height * 0.55)
      ..quadraticBezierTo(x + height * 0.25, y - height * 0.70, x + height * 0.38, y - height * 0.90);
    canvas.drawPath(rightBough, branchPaint);

    // Foliage clusters with delicate fruit/flower buds (Olive / Pomegranate of Khayr)
    final clusterPoints = [
      Offset(x - height * 0.35, y - height * 0.85),
      Offset(x - height * 0.20, y - height * 0.95),
      Offset(x, y - height * 1.02),
      Offset(x + height * 0.20, y - height * 0.98),
      Offset(x + height * 0.38, y - height * 0.90),
    ];

    for (final pt in clusterPoints) {
      canvas.drawCircle(pt, 5.5, Paint()..color = color.withValues(alpha: color.a * 0.6));
      canvas.drawCircle(pt, 2.5, Paint()..color = gold.withValues(alpha: 0.8));
    }

    // Floating Noor embers dispersing into the heavens (ongoing reward)
    final emberOffsets = [
      Offset(x - height * 0.45, y - height * 1.15),
      Offset(x - height * 0.15, y - height * 1.25),
      Offset(x + height * 0.10, y - height * 1.30),
      Offset(x + height * 0.40, y - height * 1.18),
      Offset(x + height * 0.55, y - height * 1.05),
    ];
    for (final pt in emberOffsets) {
      drawSparkle(canvas, pt, 2.4, gold);
    }
  }

  /// Draws a mathematical Islamic Mihrab Archway Niche with pointed horseshoe cusps
  /// and double hairline manuscript borders.
  static void drawMihrabNiche(
    Canvas canvas,
    Rect bounds, {
    required Color gold,
    required Color primary,
    required bool isDark,
    double cornerRadius = 14.0,
  }) {
    final x = bounds.left;
    final y = bounds.top;
    final w = bounds.width;
    final h = bounds.height;
    final cx = bounds.center.dx;

    // 1. Subtle illuminated gradient wash inside the niche
    final nichePath = Path()
      ..moveTo(x + cornerRadius, y + h)
      ..lineTo(x + w - cornerRadius, y + h)
      ..quadraticBezierTo(x + w, y + h, x + w, y + h - cornerRadius)
      ..lineTo(x + w, y + h * 0.45)
      // Right arch curve ascending to pointed apex
      ..cubicTo(
        x + w,
        y + h * 0.18,
        cx + w * 0.22,
        y + h * 0.02,
        cx,
        y,
      )
      // Left arch curve descending to shoulder
      ..cubicTo(
        cx - w * 0.22,
        y + h * 0.02,
        x,
        y + h * 0.18,
        x,
        y + h * 0.45,
      )
      ..lineTo(x, y + h - cornerRadius)
      ..quadraticBezierTo(x, y + h, x + cornerRadius, y + h)
      ..close();

    // Soft celestial backdrop shader
    canvas.drawPath(
      nichePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            gold.withValues(alpha: isDark ? 0.14 : 0.08),
            primary.withValues(alpha: isDark ? 0.06 : 0.03),
            Colors.transparent,
          ],
        ).createShader(bounds),
    );

    // 2. Outer hairline golden border (0.8px)
    canvas.drawPath(
      nichePath,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.35 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    // 3. Inner inset dotted/hairline frame
    final insetBounds = bounds.deflate(5.0);
    final inX = insetBounds.left;
    final inY = insetBounds.top;
    final inW = insetBounds.width;
    final inH = insetBounds.height;
    final inCx = insetBounds.center.dx;

    final innerPath = Path()
      ..moveTo(inX + 8, inY + inH)
      ..lineTo(inX + inW - 8, inY + inH)
      ..quadraticBezierTo(inX + inW, inY + inH, inX + inW, inY + inH - 8)
      ..lineTo(inX + inW, inY + inH * 0.45)
      ..cubicTo(
        inX + inW,
        inY + inH * 0.18,
        inCx + inW * 0.22,
        inY + inH * 0.02,
        inCx,
        inY,
      )
      ..cubicTo(
        inCx - inW * 0.22,
        inY + inH * 0.02,
        inX,
        inY + inH * 0.18,
        inX,
        inY + inH * 0.45,
      )
      ..lineTo(inX, inY + inH - 8)
      ..quadraticBezierTo(inX, inY + inH, inX + 8, inY + inH)
      ..close();

    canvas.drawPath(
      innerPath,
      Paint()
        ..color = primary.withValues(alpha: isDark ? 0.22 : 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );

    // 4. Apex Finial jewel
    drawSparkle(canvas, Offset(cx, y - 2), 3.2, gold);
  }

  /// Draws a mathematical 16-point illuminated manuscript rosette (Shamsa)
  /// with dual concentric Rub-el-Hizb and delicate hairline finials.
  static void drawIlluminatedMedallion(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color gold,
    required Color primary,
    required bool isDark,
  }) {
    // 1. Soft radial luminous aura
    canvas.drawCircle(
      center,
      radius * 1.35,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: isDark ? 0.18 : 0.10),
            gold.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.35)),
    );

    // 2. 16-lobed scalloped outer ring
    const lobes = 16;
    final lobePath = Path();
    for (int i = 0; i < lobes; i++) {
      final angle = (i * 2 * math.pi) / lobes;
      final nextAngle = ((i + 1) * 2 * math.pi) / lobes;
      final midAngle = (angle + nextAngle) / 2;

      final p1 = center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      final pTip = center + Offset(math.cos(midAngle) * (radius * 1.15), math.sin(midAngle) * (radius * 1.15));
      final p2 = center + Offset(math.cos(nextAngle) * radius, math.sin(nextAngle) * radius);

      if (i == 0) {
        lobePath.moveTo(p1.dx, p1.dy);
      }
      lobePath.quadraticBezierTo(pTip.dx, pTip.dy, p2.dx, p2.dy);
    }
    lobePath.close();

    // Fill and border of rosette
    canvas.drawPath(
      lobePath,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.12 : 0.06)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      lobePath,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.38 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    // 3. Inner 8-pointed star (Rub-el-Hizb)
    drawStar8(
      canvas,
      center,
      radius * 0.76,
      primary.withValues(alpha: isDark ? 0.28 : 0.16),
      strokeOnly: true,
      strokeWidth: 0.9,
    );

    // 4. Concentric fine gold ring
    canvas.drawCircle(
      center,
      radius * 0.52,
      Paint()
        ..color = gold.withValues(alpha: isDark ? 0.35 : 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    // 5. Center jewel
    canvas.drawCircle(center, 2.8, Paint()..color = gold);

    // 6. Cardinal micro-sparkles
    for (int j = 0; j < 4; j++) {
      final sparkAngle = (j * math.pi) / 2;
      final sparkOffset = center + Offset(math.cos(sparkAngle) * (radius * 1.25), math.sin(sparkAngle) * (radius * 1.25));
      drawSparkle(canvas, sparkOffset, 2.2, gold);
    }
  }
}

