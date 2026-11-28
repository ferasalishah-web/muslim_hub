import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';

/// Bespoke Celestial Observatory & Astrolabe Solar Gauge painter for [HomeHeroPrayer].
///
/// Combines a breathing atmospheric sky glow keyed to the astronomical prayer window,
/// etched geometric Rub-el-Hizb filigree, a 180-degree watchmaker azimuth gauge
/// with 36 calibrated ticks, shimmering night constellations, and a glowing solar
/// or crescent beacon travelling accurately from 0% -> 100% across the current window.
class PrayerHorizonPainter extends CustomPainter {
  const PrayerHorizonPainter({
    required this.prayer,
    required this.progress,
    required this.isDark,
    required this.animValue,
    this.isRtl = false,
    this.isUrgent = false,
  });

  final Prayer prayer;
  final double progress;
  final bool isDark;
  final double animValue;
  final bool isRtl;
  final bool isUrgent;

  bool get _isNight =>
      prayer == Prayer.fajr ||
      prayer == Prayer.maghrib ||
      prayer == Prayer.isha;

  double _mapX(Size size, double fraction) =>
      isRtl ? size.width * (1.0 - fraction) : size.width * fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animValue * 2 * math.pi;
    final clamped = progress.clamp(0.0, 1.0);
    final domeCenter = Offset(_mapX(size, 0.755), size.height * 0.735);
    final domeRx = size.width * 0.18;
    final domeRy = size.height * 0.39;

    // 1. Dynamic Prayer-Hour Atmospheric Corona & Glass Specular Sheen
    _drawAtmosphere(canvas, size, domeCenter, phase);

    // 2. Glacially Rotating Sacred Geometric Watermark & Etched Astrolabe Rings
    _drawAstrolabeFiligree(canvas, size, domeCenter, domeRx, domeRy, phase);

    // 3. Night Sky Scintillating Constellations (Fajr, Maghrib, Isha)
    if (_isNight) {
      _drawConstellations(canvas, size, phase);
    }

    // 4. Unified Full-Card Horizon Baseline Connecting Typography -> Observatory
    _drawUnifiedHorizonLine(canvas, size, domeCenter, domeRx);

    // 5. Watchmaker 180° Celestial Gauge + Illuminated Trajectory + Live Orb
    _drawCelestialGauge(
      canvas,
      size,
      domeCenter,
      domeRx,
      domeRy,
      clamped,
      phase,
    );
  }

  void _drawAtmosphere(
    Canvas canvas,
    Size size,
    Offset domeCenter,
    double phase,
  ) {
    final breathe = 0.88 + 0.12 * math.sin(phase);
    final (Color coronaColor, Color horizonMist) = switch (prayer) {
      Prayer.fajr => isDark
          ? (const Color(0x2AE2C98C), const Color(0x1E1B5E4F))
          : (const Color(0x24C5953B), const Color(0x14055C43)),
      Prayer.asr || Prayer.maghrib => isDark
          ? (
              Color(isUrgent ? 0x3DFBBF24 : 0x30E2A856),
              const Color(0x20184D3D),
            )
          : (
              Color(isUrgent ? 0x2AD97706 : 0x22C58A32),
              const Color(0x14055C43),
            ),
      Prayer.isha => isDark
          ? (const Color(0x2634D399), const Color(0x180F382C))
          : (const Color(0x1C055C43), const Color(0x10055C43)),
      _ => isDark
          ? (
              Color(isUrgent ? 0x36FBBF24 : 0x2A34D399),
              const Color(0x1C144A39),
            )
          : (
              Color(isUrgent ? 0x26D97706 : 0x1E0E9F6E),
              const Color(0x12055C43),
            ),
    };

    // Upper-right atmospheric light bloom behind the observatory dome
    final bloomRadius = size.width * 0.56 * breathe;
    final bloomCenter = Offset(domeCenter.dx, size.height * 0.44);
    canvas.drawCircle(
      bloomCenter,
      bloomRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [coronaColor, coronaColor.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: bloomCenter, radius: bloomRadius)),
    );

    // Subtle soft gradient horizon veil rising along the lower band
    final horizonRect = Rect.fromLTWH(
      0,
      size.height * 0.62,
      size.width,
      size.height * 0.38,
    );
    canvas.drawRect(
      horizonRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [horizonMist, Colors.transparent],
        ).createShader(horizonRect),
    );

    // Whisper top specular rim highlight (machined dark glass finish)
    canvas.drawLine(
      Offset(size.width * 0.08, 0.8),
      Offset(size.width * 0.92, 0.8),
      Paint()
        ..strokeWidth = 1.0
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            (isDark ? Colors.white : const Color(0xFF055C43))
                .withValues(alpha: isDark ? 0.14 : 0.10),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, 2)),
    );
  }

  void _drawAstrolabeFiligree(
    Canvas canvas,
    Size size,
    Offset center,
    double domeRx,
    double domeRy,
    double phase,
  ) {
    final ringColor = isDark
        ? const Color(0xFFE2C98C).withValues(alpha: 0.08)
        : const Color(0xFF055C43).withValues(alpha: 0.07);

    // Sacred Rub-el-Hizb 8-fold star lattice etched behind the dial
    final filigreeCenter = Offset(center.dx, size.height * 0.46);
    final squareRadius = domeRy * 0.82;
    canvas.save();
    canvas.translate(filigreeCenter.dx, filigreeCenter.dy);
    canvas.rotate(phase * 0.18);
    final filigreePaint = Paint()
      ..color = isDark
          ? const Color(0xFFE2C98C).withValues(alpha: 0.045)
          : const Color(0xFF055C43).withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    for (final angle in [0.0, math.pi / 4]) {
      canvas.save();
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: squareRadius * 1.42,
            height: squareRadius * 1.42,
          ),
          const Radius.circular(3),
        ),
        filigreePaint,
      );
      canvas.restore();
    }
    canvas.restore();

    // Inner & outer concentric astrolabe reticle arcs
    final outerRect = Rect.fromCenter(
      center: center,
      width: (domeRx + 14) * 2,
      height: (domeRy + 14) * 2,
    );
    final innerRect = Rect.fromCenter(
      center: center,
      width: (domeRx * 0.68) * 2,
      height: (domeRy * 0.68) * 2,
    );

    final arcPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawArc(outerRect, math.pi, math.pi, false, arcPaint);
    canvas.drawArc(innerRect, math.pi, math.pi, false, arcPaint);

    // 24 calibrated watchmaker degree ticks along the outer solar dome rim
    const totalTicks = 24;
    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i <= totalTicks; i++) {
      final theta = math.pi + (math.pi * (i / totalTicks));
      final isMajor = i % 6 == 0;
      final rInX = domeRx + 4.0;
      final rInY = domeRy + 4.0;
      final len = isMajor ? 7.5 : 3.8;
      final p1 = Offset(
        center.dx + math.cos(theta) * rInX,
        center.dy + math.sin(theta) * rInY,
      );
      final p2 = Offset(
        center.dx + math.cos(theta) * (rInX + len),
        center.dy + math.sin(theta) * (rInY + len),
      );
      tickPaint
        ..strokeWidth = isMajor ? 1.25 : 0.8
        ..color = (isDark ? const Color(0xFFE2C98C) : const Color(0xFF055C43))
            .withValues(alpha: isMajor ? 0.28 : 0.12);
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  void _drawConstellations(Canvas canvas, Size size, double phase) {
    const stars = [
      (0.55, 0.19, 1.3, 0.2),
      (0.64, 0.13, 1.7, 1.7),
      (0.75, 0.11, 1.2, 3.1),
      (0.86, 0.17, 1.6, 4.2),
      (0.92, 0.30, 1.2, 2.4),
      (0.51, 0.34, 1.1, 5.0),
      (0.89, 0.45, 1.4, 1.1),
    ];

    final starPaint = Paint()..style = PaintingStyle.fill;
    for (final (fx, fy, radius, seed) in stars) {
      final shimmer = 0.25 + 0.75 * math.pow((math.sin(phase * 2 + seed) + 1) * 0.5, 2);
      starPaint.color =
          (isDark ? const Color(0xFFFAF6E6) : const Color(0xFF055C43))
              .withValues(alpha: (isDark ? 0.52 : 0.22) * shimmer);
      canvas.drawCircle(
        Offset(_mapX(size, fx), size.height * fy),
        radius,
        starPaint,
      );
    }
  }

  void _drawUnifiedHorizonLine(
    Canvas canvas,
    Size size,
    Offset center,
    double domeRx,
  ) {
    final y = center.dy;
    final linePaint = Paint()
      ..strokeWidth = 0.85
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          (isDark ? const Color(0xFFE2C98C) : const Color(0xFF055C43))
              .withValues(alpha: 0.24),
          (isDark ? const Color(0xFFE2C98C) : const Color(0xFF055C43))
              .withValues(alpha: 0.24),
          Colors.transparent,
        ],
        stops: const [0.0, 0.14, 0.88, 1.0],
      ).createShader(Rect.fromLTWH(0, y - 1, size.width, 2));
    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);

    // Subtle jewel pivot dot anchoring the observatory compass base
    canvas.drawCircle(
      center,
      2.4,
      Paint()
        ..color = (isDark ? const Color(0xFFE2C98C) : const Color(0xFF055C43))
            .withValues(alpha: 0.42),
    );
  }

  void _drawCelestialGauge(
    Canvas canvas,
    Size size,
    Offset center,
    double rx,
    double ry,
    double progress,
    double phase,
  ) {
    // Horizon arc sweep from start horizon -> top zenith -> target horizon
    // In LTR: left anchor = pi (180 deg), moving clockwise over top (1.5*pi) -> right anchor (2*pi)
    // In RTL: right anchor = 0, moving counter-clockwise over top (-0.5*pi) -> left anchor (-pi)
    final double startAngle = isRtl ? 0.0 : math.pi;
    final double totalSweep = isRtl ? -math.pi : math.pi;
    final double activeSweep = totalSweep * progress.clamp(0.02, 0.985);
    final domeRect = Rect.fromCenter(
      center: center,
      width: rx * 2,
      height: ry * 2,
    );

    final startPoint = Offset(
      center.dx + math.cos(startAngle) * rx,
      center.dy + math.sin(startAngle) * ry,
    );
    final endPoint = Offset(
      center.dx + math.cos(startAngle + totalSweep) * rx,
      center.dy + math.sin(startAngle + totalSweep) * ry,
    );

    // 1. Quiet gossamer remaining track ahead of the sun/moon
    canvas.drawArc(
      domeRect,
      startAngle,
      totalSweep,
      false,
      Paint()
        ..color = (isDark ? Colors.white : const Color(0xFF055C43))
            .withValues(alpha: isDark ? 0.13 : 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // 2. Soft luminous aurora wedge under the traversed solar sector
    final orbTheta = startAngle + activeSweep;
    final orbPos = Offset(
      center.dx + math.cos(orbTheta) * rx,
      center.dy + math.sin(orbTheta) * ry,
    );

    final wedgePath = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(startPoint.dx, startPoint.dy)
      ..arcTo(domeRect, startAngle, activeSweep, false)
      ..lineTo(center.dx, center.dy)
      ..close();

    final accentMain = isUrgent
        ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706))
        : (isDark ? const Color(0xFFE2C98C) : const Color(0xFFB4842E));
    final trailEmerald =
        isDark ? const Color(0xFF34D399) : const Color(0xFF055C43);

    canvas.drawPath(
      wedgePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentMain.withValues(alpha: isDark ? 0.22 : 0.16),
            trailEmerald.withValues(alpha: isDark ? 0.06 : 0.03),
            Colors.transparent,
          ],
        ).createShader(domeRect),
    );

    // 3. Delicate compass hand linking dial jewel center -> living Celestial Orb
    canvas.drawLine(
      center,
      orbPos,
      Paint()
        ..strokeWidth = 1.1
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            accentMain.withValues(alpha: 0.10),
            accentMain.withValues(alpha: 0.50),
          ],
        ).createShader(Rect.fromPoints(center, orbPos)),
    );

    // 4. Illuminated gradient arc trail up to active orb
    canvas.drawArc(
      domeRect,
      startAngle,
      activeSweep,
      false,
      Paint()
        ..shader = LinearGradient(
          begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
          end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: [trailEmerald, accentMain],
        ).createShader(domeRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );

    // 5. Crisp horizon start & end anchor jewels
    canvas.drawCircle(
      startPoint,
      3.0,
      Paint()..color = trailEmerald.withValues(alpha: 0.78),
    );
    canvas.drawCircle(
      endPoint,
      3.4,
      Paint()
        ..color = isDark ? const Color(0xFF071A14) : const Color(0xFFF5FAF7),
    );
    canvas.drawCircle(
      endPoint,
      3.4,
      Paint()
        ..color = accentMain.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // 6. Sculpted Multi-Halo Solar / Lunar Beacon at current solar angle
    final breathe = 1.0 + 0.15 * math.sin(phase * 1.5);
    final outerHalo = 22.0 * breathe;
    canvas.drawCircle(
      orbPos,
      outerHalo,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentMain.withValues(alpha: isDark ? 0.46 : 0.34),
            accentMain.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: orbPos, radius: outerHalo)),
    );

    if (_isNight) {
      // High-craft shadowed Crescent Moon + quiet companion star sparkle
      final fullMoon = Path()
        ..addOval(Rect.fromCircle(center: orbPos, radius: 8.2));
      final cutout = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(orbPos.dx + 3.6, orbPos.dy - 2.2),
            radius: 6.7,
          ),
        );
      final crescent = Path.combine(PathOperation.difference, fullMoon, cutout);
      canvas.drawPath(
        crescent,
        Paint()
          ..color =
              isDark ? const Color(0xFFFFF3C4) : const Color(0xFFB47818),
      );
      canvas.drawCircle(
        Offset(orbPos.dx + 3.8, orbPos.dy - 1.8),
        1.45,
        Paint()
          ..color =
              isDark ? const Color(0xFFFFF9DC) : const Color(0xFFB47818),
      );
    } else {
      // Solar corona ring + luminous jewel disk + rotating cardinal scintillation
      canvas.drawCircle(
        orbPos,
        10.2,
        Paint()
          ..color = accentMain.withValues(alpha: 0.60)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(
        orbPos,
        6.6,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.28, -0.28),
            colors: isDark
                ? const [Color(0xFFFFFCE6), Color(0xFFE2C98C)]
                : const [Color(0xFFFDE68A), Color(0xFFB4842E)],
          ).createShader(Rect.fromCircle(center: orbPos, radius: 6.6)),
      );

      final rayPaint = Paint()
        ..color = (isDark ? const Color(0xFFFFF8D6) : accentMain)
            .withValues(alpha: 0.72)
        ..strokeWidth = 1.15
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final rayAngle = phase * 0.4 + i * (math.pi / 4);
        final rInner = 11.4;
        final rOuter = i.isEven ? 14.4 : 12.8;
        canvas.drawLine(
          Offset(
            orbPos.dx + math.cos(rayAngle) * rInner,
            orbPos.dy + math.sin(rayAngle) * rInner,
          ),
          Offset(
            orbPos.dx + math.cos(rayAngle) * rOuter,
            orbPos.dy + math.sin(rayAngle) * rOuter,
          ),
          rayPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant PrayerHorizonPainter oldDelegate) =>
      oldDelegate.prayer != prayer ||
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark ||
      oldDelegate.animValue != animValue ||
      oldDelegate.isRtl != isRtl ||
      oldDelegate.isUrgent != isUrgent;
}
