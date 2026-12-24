import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';

/// Atmospheric Mosque Sanctuary skyline painter for [HomeSanctuaryHeader],
/// featuring time-of-day horizon glow, onion domes, ornate twin minarets,
/// lantern arches, and seasonal Ramadan hanging Fanoos lanterns.
class HomeSanctuarySkylinePainter extends CustomPainter {
  const HomeSanctuarySkylinePainter({
    required this.isDark,
    required this.currentPrayer,
    required this.isRamadanSeason,
    required this.ambientPhase,
  });

  final bool isDark;
  final Prayer? currentPrayer;
  final bool isRamadanSeason;
  final double ambientPhase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    const gold = Color(0xFFEBD190);

    // Smooth 6-second breathing pulse & gentle lantern sway
    final breath = 0.86 + 0.14 * math.sin(ambientPhase * 2 * math.pi);
    final swayX = math.sin(ambientPhase * 2 * math.pi) * 2.4;

    // Time-of-day horizon tint (warm amber-bronze at Fajr/Maghrib, champagne gold otherwise)
    final isTwilight = currentPrayer == Prayer.fajr ||
        currentPrayer == Prayer.sunrise ||
        currentPrayer == Prayer.maghrib;
    final horizonColor = isTwilight
        ? const Color(0xFFD99B4E)
        : const Color(0xFFC5A059);

    // 1. Warm luminous horizon backlight anchored behind the lowered central dome
    canvas.drawCircle(
      Offset(cx, h * 0.73),
      w * 0.58,
      Paint()
        ..shader = RadialGradient(
          colors: [
            horizonColor.withValues(alpha: (isDark ? 0.30 : 0.23) * breath),
            horizonColor.withValues(alpha: (isDark ? 0.11 : 0.08) * breath),
            Colors.transparent,
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, h * 0.73), radius: w * 0.58),
        ),
    );

    // 2. Subtle upper night sky starlight (clean calm space behind the clock)
    final starAlpha = (isDark ? 0.48 : 0.34) * breath;
    final starPaint = Paint()..color = gold.withValues(alpha: starAlpha);
    final starPoints = [
      Offset(w * 0.13, h * 0.22),
      Offset(w * 0.26, h * 0.17),
      Offset(w * 0.74, h * 0.18),
      Offset(w * 0.87, h * 0.24),
      Offset(w * 0.19, h * 0.35),
      Offset(w * 0.81, h * 0.34),
    ];
    for (var i = 0; i < starPoints.length; i++) {
      final pt = starPoints[i];
      canvas.drawCircle(pt, isDark ? 1.25 : 1.15, starPaint);
      // Delicate 4-point sparkle on alternating stars in Dark Mode
      if (isDark && i.isEven) {
        final rayPaint = Paint()
          ..color = gold.withValues(alpha: starAlpha * 0.65)
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(pt.dx - 3.2, pt.dy),
          Offset(pt.dx + 3.2, pt.dy),
          rayPaint,
        );
        canvas.drawLine(
          Offset(pt.dx, pt.dy - 3.2),
          Offset(pt.dx, pt.dy + 3.2),
          rayPaint,
        );
      }
    }

    if (isRamadanSeason) {
      // Gently swaying golden Fanoos lanterns along far edges (clear of text)
      _drawHangingLantern(
        canvas,
        x: 20,
        swayX: swayX,
        cordLength: h * 0.26,
        scale: 0.82,
        gold: gold,
        breath: breath,
      );
      _drawHangingLantern(
        canvas,
        x: w - 20,
        swayX: -swayX * 0.85,
        cordLength: h * 0.29,
        scale: 0.78,
        gold: gold,
        breath: breath,
      );
    }

    // 3. Distant mid-ground domes (lowered onto horizon for calm clock clarity)
    final farPaint = Paint()
      ..color = isDark ? const Color(0xFF28221A) : const Color(0xFF2E2920);
    final farRimPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.20 : 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDark ? 0.8 : 0.7;
    _drawOnionDome(
      canvas,
      paint: farPaint,
      rimPaint: farRimPaint,
      cx: cx - w * 0.34,
      baseY: h,
      domeBottomY: h * 0.76,
      radiusX: w * 0.125,
      domeHeight: h * 0.13,
      spireHeight: 12,
    );
    _drawOnionDome(
      canvas,
      paint: farPaint,
      rimPaint: farRimPaint,
      cx: cx + w * 0.34,
      baseY: h,
      domeBottomY: h * 0.76,
      radiusX: w * 0.125,
      domeHeight: h * 0.13,
      spireHeight: 12,
    );

    // 4. Foreground grand sanctuary silhouette (seated cleanly along lower horizon)
    final mainPaint = Paint()
      ..color = isDark ? const Color(0xFF100E0B) : const Color(0xFF14120F);
    final rimPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.32 : 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDark ? 0.95 : 0.85;
    // Soft warm candlelight inside minaret galleries (never competes with clock)
    final windowGlowPaint = Paint()
      ..color = const Color(0xFFF5D88B)
          .withValues(alpha: (isDark ? 0.62 : 0.44) * breath);

    // Grand Central Onion Dome (rises softly behind countdown, clear of clock)
    _drawOnionDome(
      canvas,
      paint: mainPaint,
      rimPaint: rimPaint,
      cx: cx,
      baseY: h,
      domeBottomY: h * 0.77,
      radiusX: w * 0.20,
      domeHeight: h * 0.19,
      spireHeight: 16,
    );
    // Warm subtle portal glow
    _drawPointedArch(
      canvas,
      paint: Paint()
        ..color = gold.withValues(alpha: (isDark ? 0.20 : 0.14) * breath),
      cx: cx,
      bottomY: h,
      width: w * 0.11,
      height: h * 0.14,
    );

    // Flanking Twin Ornate Minarets (framed cleanly to left/right of countdown)
    _drawOrnateMinaret(
      canvas,
      bodyPaint: mainPaint,
      rimPaint: rimPaint,
      windowPaint: windowGlowPaint,
      cx: cx - w * 0.27,
      baseY: h,
      topY: h * 0.54,
      shaftWidth: w * 0.068,
      breath: breath,
    );
    _drawOrnateMinaret(
      canvas,
      bodyPaint: mainPaint,
      rimPaint: rimPaint,
      windowPaint: windowGlowPaint,
      cx: cx + w * 0.27,
      baseY: h,
      topY: h * 0.54,
      shaftWidth: w * 0.068,
      breath: breath,
    );

    // Outer Left & Right Corner Domes
    _drawOnionDome(
      canvas,
      paint: mainPaint,
      rimPaint: rimPaint,
      cx: cx - w * 0.45,
      baseY: h,
      domeBottomY: h * 0.82,
      radiusX: w * 0.14,
      domeHeight: h * 0.13,
      spireHeight: 13,
    );
    _drawOnionDome(
      canvas,
      paint: mainPaint,
      rimPaint: rimPaint,
      cx: cx + w * 0.45,
      baseY: h,
      domeBottomY: h * 0.82,
      radiusX: w * 0.14,
      domeHeight: h * 0.13,
      spireHeight: 13,
    );

    // Connecting sanctuary wall plinth along the lower skyline
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.86, w, h),
      mainPaint,
    );
  }

  void _drawHangingLantern(
    Canvas canvas, {
    required double x,
    required double swayX,
    required double cordLength,
    required double scale,
    required Color gold,
    required double breath,
  }) {
    final tipX = x + swayX;
    canvas.drawLine(
      Offset(x, 0),
      Offset(tipX, cordLength),
      Paint()
        ..color = gold.withValues(alpha: 0.28)
        ..strokeWidth = 0.85,
    );
    final bodyH = 18.0 * scale;
    final bodyW = 11.0 * scale;
    final center = Offset(tipX, cordLength + bodyH * 0.55);

    canvas.drawCircle(
      center,
      20 * scale,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: 0.26 * breath),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 20 * scale)),
    );

    final path = Path()
      ..moveTo(tipX, cordLength)
      ..lineTo(tipX + bodyW * 0.45, cordLength + bodyH * 0.24)
      ..lineTo(tipX + bodyW * 0.5, cordLength + bodyH * 0.72)
      ..lineTo(tipX, cordLength + bodyH)
      ..lineTo(tipX - bodyW * 0.5, cordLength + bodyH * 0.72)
      ..lineTo(tipX - bodyW * 0.45, cordLength + bodyH * 0.24)
      ..close();

    canvas.drawPath(path, Paint()..color = gold.withValues(alpha: 0.20));
    canvas.drawPath(
      path,
      Paint()
        ..color = gold.withValues(alpha: 0.54)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );
    canvas.drawCircle(
      center,
      1.8 * scale,
      Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.88 * breath),
    );
  }

  void _drawOnionDome(
    Canvas canvas, {
    required Paint paint,
    Paint? rimPaint,
    required double cx,
    required double baseY,
    required double domeBottomY,
    required double radiusX,
    required double domeHeight,
    required double spireHeight,
  }) {
    final peakY = domeBottomY - domeHeight;
    final path = Path()
      ..moveTo(cx - radiusX, baseY)
      ..lineTo(cx - radiusX, domeBottomY)
      ..cubicTo(
        cx - radiusX * 1.12,
        domeBottomY - domeHeight * 0.48,
        cx - radiusX * 0.36,
        peakY + domeHeight * 0.16,
        cx,
        peakY,
      )
      ..cubicTo(
        cx + radiusX * 0.36,
        peakY + domeHeight * 0.16,
        cx + radiusX * 1.12,
        domeBottomY - domeHeight * 0.48,
        cx + radiusX,
        domeBottomY,
      )
      ..lineTo(cx + radiusX, baseY)
      ..close();

    canvas.drawPath(path, paint);

    if (rimPaint != null) {
      final rimPath = Path()
        ..moveTo(cx - radiusX, domeBottomY)
        ..cubicTo(
          cx - radiusX * 1.12,
          domeBottomY - domeHeight * 0.48,
          cx - radiusX * 0.36,
          peakY + domeHeight * 0.16,
          cx,
          peakY,
        )
        ..cubicTo(
          cx + radiusX * 0.36,
          peakY + domeHeight * 0.16,
          cx + radiusX * 1.12,
          domeBottomY - domeHeight * 0.48,
          cx + radiusX,
          domeBottomY,
        );
      canvas.drawPath(rimPath, rimPaint);
    }

    // Gold-tinted finial spire + delicate orb
    final spireColor = rimPaint != null
        ? const Color(0xFFEBD190).withValues(alpha: 0.55)
        : paint.color;
    canvas.drawLine(
      Offset(cx, peakY),
      Offset(cx, peakY - spireHeight),
      Paint()
        ..color = spireColor
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(cx, peakY - spireHeight * 0.48),
      2.2,
      Paint()..color = spireColor,
    );
  }

  void _drawOrnateMinaret(
    Canvas canvas, {
    required Paint bodyPaint,
    required Paint rimPaint,
    required Paint windowPaint,
    required double cx,
    required double baseY,
    required double topY,
    required double shaftWidth,
    required double breath,
  }) {
    final halfW = shaftWidth / 2;
    final galleryTopY = topY + 26;
    final galleryBottomY = topY + 56;
    final balconyWidth = shaftWidth * 1.38;

    // Minaret onion cap + finial
    _drawOnionDome(
      canvas,
      paint: bodyPaint,
      rimPaint: rimPaint,
      cx: cx,
      baseY: galleryTopY,
      domeBottomY: galleryTopY,
      radiusX: halfW * 1.12,
      domeHeight: 24,
      spireHeight: 14,
    );

    // Upper cornice ledge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, galleryTopY + 1),
          width: balconyWidth,
          height: 5,
        ),
        const Radius.circular(2),
      ),
      bodyPaint,
    );

    // Lantern gallery block + lower shaft
    canvas.drawRect(
      Rect.fromLTRB(cx - halfW, galleryTopY, cx + halfW, baseY),
      bodyPaint,
    );

    // Lower balcony ring
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, galleryBottomY),
          width: balconyWidth * 1.06,
          height: 5.5,
        ),
        const Radius.circular(2),
      ),
      bodyPaint,
    );

    // Soft golden candlelight aura behind the triple-arched gallery
    final galleryCenter = Offset(cx, (galleryTopY + galleryBottomY) / 2);
    final auraRadius = shaftWidth * (isDark ? 1.15 : 0.95);
    canvas.drawCircle(
      galleryCenter,
      auraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF5D88B)
                .withValues(alpha: (isDark ? 0.34 : 0.22) * breath),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: galleryCenter, radius: auraRadius),
        ),
    );

    // Triple-arched lantern windows
    final archW = shaftWidth * 0.24;
    final archH = (galleryBottomY - galleryTopY) * 0.62;
    for (final offsetFactor in const [-0.30, 0.0, 0.30]) {
      _drawPointedArch(
        canvas,
        paint: windowPaint,
        cx: cx + shaftWidth * offsetFactor,
        bottomY: galleryBottomY - 3,
        width: archW,
        height: archH,
      );
    }
  }

  void _drawPointedArch(
    Canvas canvas, {
    required Paint paint,
    required double cx,
    required double bottomY,
    required double width,
    required double height,
  }) {
    final hw = width / 2;
    final springY = bottomY - height * 0.56;
    final topY = bottomY - height;
    final path = Path()
      ..moveTo(cx - hw, bottomY)
      ..lineTo(cx - hw, springY)
      ..quadraticBezierTo(cx - hw, topY + height * 0.14, cx, topY)
      ..quadraticBezierTo(cx + hw, topY + height * 0.14, cx + hw, springY)
      ..lineTo(cx + hw, bottomY)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HomeSanctuarySkylinePainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.currentPrayer != currentPrayer ||
      oldDelegate.isRamadanSeason != isRamadanSeason ||
      oldDelegate.ambientPhase != ambientPhase;
}

