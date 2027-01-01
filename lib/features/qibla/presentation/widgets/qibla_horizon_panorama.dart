import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

/// Pure-vector, GPU-accelerated Kaaba Horizon Panorama compass view.
///
/// Pans a layered Masjid al-Haram colonnade, twin minarets, and sculpted
/// Kaaba with golden Kiswah Hizam band horizontally in real time as the user
/// rotates their device, paired with a precision horizontal degree ruler tape.
class QiblaHorizonPanorama extends StatefulWidget {
  const QiblaHorizonPanorama({
    super.key,
    required this.height,
    required this.heading,
    required this.qiblahAngle,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  final double height;
  final double heading;
  final double qiblahAngle;
  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  @override
  State<QiblaHorizonPanorama> createState() => _QiblaHorizonPanoramaState();
}

class _QiblaHorizonPanoramaState extends State<QiblaHorizonPanorama>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!isTestBinding) {
      RuntimeClockFontLoader.ensureLoaded();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      if (_pulseController.isAnimating) _pulseController.stop(canceled: false);
      return;
    }
    final active = TickerMode.valuesOf(context).enabled;
    if (active) {
      if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
    } else if (_pulseController.isAnimating) {
      _pulseController.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  /// Signed shortest turn delta in `[-180, 180]`:
  /// positive means Qibla is to the left (turn left), negative means right.
  double _signedDelta(double rawAngle) {
    final normalized = (rawAngle % 360 + 360) % 360;
    return normalized > 180 ? normalized - 360 : normalized;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final signedDelta = _signedDelta(widget.qiblahAngle);
    final absDelta = signedDelta.abs();
    final isAligned = absDelta <= 5.0;
    final gold = isDark ? HubColors.goldSoft : const Color(0xFFB5862A);
    final qiblaBearing = (widget.heading + widget.qiblahAngle) % 360;

    final readoutText = isAligned
        ? (isUrdu ? 'قبلہ رخ' : '0°')
        : (signedDelta > 0
              ? '← ${absDelta.round()}°'
              : '${absDelta.round()}° →');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Panoramic Kaaba Horizon Viewport
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            height: widget.height,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isAligned
                    ? HubColors.goldAccent.withValues(alpha: isDark ? 0.72 : 0.65)
                    : HubColors.borderSubtle(isDark),
                width: isAligned ? 1.4 : 0.9,
              ),
              boxShadow: isAligned
                  ? [
                      BoxShadow(
                        color: HubColors.goldAccent.withValues(
                          alpha: isDark ? 0.22 : 0.14,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) => CustomPaint(
                        painter: _KaabaHorizonPainter(
                          heading: widget.heading,
                          signedDelta: signedDelta,
                          isDark: isDark,
                          isAligned: isAligned,
                          pulse: _pulseController.value,
                        ),
                      ),
                    ),
                  ),
                  // Focal large degree readout floating cleanly in upper sky
                  Positioned(
                    top: 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ValueListenableBuilder<bool>(
                        valueListenable: RuntimeClockFontLoader.isLoaded,
                        builder: (context, outfitReady, _) => Text(
                          readoutText,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontFamily: isUrdu && isAligned
                                ? urduFontFamily
                                : (outfitReady
                                      ? RuntimeClockFontLoader.family
                                      : 'Urbanist'),
                            fontSize: isAligned && isUrdu ? 24 : 30,
                            fontWeight: FontWeight.w700,
                            fontVariations: (!isUrdu && outfitReady)
                                ? const [FontVariation('wght', 700)]
                                : null,
                            letterSpacing: -0.6,
                            height: 1.1,
                            color: isAligned
                                ? gold
                                : (isDark
                                      ? const Color(0xFFFBF8F1)
                                      : const Color(0xFF1F1C18)),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 2. Horizontal Scrolling Degree Ruler Tape
          SizedBox(
            height: 48,
            width: double.infinity,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _CompassRulerPainter(
                  heading: widget.heading,
                  qiblaBearing: qiblaBearing,
                  isDark: isDark,
                  isAligned: isAligned,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KaabaHorizonPainter extends CustomPainter {
  const _KaabaHorizonPainter({
    required this.heading,
    required this.signedDelta,
    required this.isDark,
    required this.isAligned,
    required this.pulse,
  });

  final double heading;
  final double signedDelta;
  final bool isDark;
  final bool isAligned;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final horizonY = h * 0.72;
    final proximity = (1.0 - (signedDelta.abs() / 45.0)).clamp(0.0, 1.0);
    const gold = Color(0xFFE7CE8E);

    // 1. Sky gradient (Warm Obsidian twilight in Dark, dawn alabaster in Light)
    final skyColors = isDark
        ? [
            const Color(0xFF13110E),
            Color.lerp(
              const Color(0xFF1D1812),
              const Color(0xFF2B2112),
              proximity,
            )!,
            Color.lerp(
              const Color(0xFF171410),
              const Color(0xFF332613),
              proximity,
            )!,
          ]
        : [
            const Color(0xFFE9E2D4),
            Color.lerp(
              const Color(0xFFF3ECE0),
              const Color(0xFFF7EEDB),
              proximity,
            )!,
            Color.lerp(
              const Color(0xFFFAF6EE),
              const Color(0xFFF3DFB3),
              proximity,
            )!,
          ];

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
          stops: const [0.0, 0.56, 1.0],
        ).createShader(Offset.zero & size),
    );

    // 2. Subtle starlight in Dark Mode
    if (isDark) {
      final starAlpha = 0.25 + 0.22 * math.sin(pulse * math.pi);
      final starPaint = Paint()..color = gold.withValues(alpha: starAlpha);
      for (final pt in [
        Offset(w * 0.14, h * 0.18),
        Offset(w * 0.29, h * 0.28),
        Offset(w * 0.73, h * 0.20),
        Offset(w * 0.86, h * 0.30),
        Offset(w * 0.52, h * 0.14),
      ]) {
        canvas.drawCircle(pt, 1.1, starPaint);
      }
    }

    // 3. Soft horizon backlight behind Kaaba position
    // Positive signedDelta => Qibla is left => Kaaba sits left of center until turned
    final pxPerDegree = w / 95.0;
    final kaabaX = cx - signedDelta * pxPerDegree;
    final glowRadius = w * (0.28 + 0.08 * proximity);
    canvas.drawCircle(
      Offset(kaabaX, horizonY - 12),
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE7CE8E).withValues(
              alpha: (isDark ? 0.16 : 0.20) +
                  proximity * (isDark ? 0.20 : 0.16) +
                  (isAligned ? 0.08 * pulse : 0.0),
            ),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(kaabaX, horizonY - 12),
            radius: glowRadius,
          ),
        ),
    );

    // 4. Repeating Masjid al-Haram arched colonnade (gentle 0.45x parallax)
    final parallaxShift = ((heading * pxPerDegree * 0.45) % 44.0);
    final wallPaint = Paint()
      ..color = isDark ? const Color(0xFF1F1B15) : const Color(0xFFDFD5C3);
    final archCutPaint = Paint()
      ..color = isDark ? const Color(0xFF2B241A) : const Color(0xFFEDE5D6);
    final colonnadeTop = horizonY - 28;
    canvas.drawRect(
      Rect.fromLTRB(0, colonnadeTop, w, horizonY + 8),
      wallPaint,
    );
    for (var x = -44.0 - parallaxShift; x < w + 44.0; x += 22.0) {
      final archPath = Path()
        ..moveTo(x + 4, horizonY + 4)
        ..lineTo(x + 4, colonnadeTop + 14)
        ..quadraticBezierTo(x + 11, colonnadeTop + 4, x + 18, colonnadeTop + 14)
        ..lineTo(x + 18, horizonY + 4)
        ..close();
      canvas.drawPath(archPath, archCutPaint);
    }

    // 5. Twin Minarets flanking the Kaaba
    _drawMinaret(canvas, kaabaX - 58, horizonY + 4, isDark);
    _drawMinaret(canvas, kaabaX + 58, horizonY + 4, isDark);

    // 6. Courtyard Mataf Marble Floor
    final floorGradient = isDark
        ? const [Color(0xFF171410), Color(0xFF0E0D0B)]
        : const [Color(0xFFF0E8DA), Color(0xFFE3D8C5)];
    canvas.drawRect(
      Rect.fromLTRB(0, horizonY + 4, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: floorGradient,
        ).createShader(Rect.fromLTRB(0, horizonY + 4, w, h)),
    );

    // Subtle concentric Tawaf rings on the floor centered around the Kaaba
    final ringPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.14 : 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    for (final rx in const [38.0, 58.0, 82.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(kaabaX, horizonY + 14),
          width: rx * 2,
          height: rx * 0.28,
        ),
        ringPaint,
      );
    }

    // 7. Sculpted Kaaba with Illuminated Antique Gold Hizam Band & Door
    final kaabaW = 46.0;
    final kaabaH = 44.0;
    final kaabaRect = Rect.fromLTWH(
      kaabaX - kaabaW / 2,
      horizonY + 12 - kaabaH,
      kaabaW,
      kaabaH,
    );

    // Subtle base shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(kaabaX, horizonY + 13),
        width: kaabaW * 1.25,
        height: 8,
      ),
      Paint()..color = Colors.black.withValues(alpha: isDark ? 0.45 : 0.18),
    );

    // Main Kiswah body
    canvas.drawRRect(
      RRect.fromRectAndRadius(kaabaRect, const Radius.circular(2.5)),
      Paint()..color = const Color(0xFF11100E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(kaabaRect, const Radius.circular(2.5)),
      Paint()
        ..color = gold.withValues(alpha: isAligned ? 0.85 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isAligned ? 1.3 : 0.8,
    );

    // Golden Hizam calligraphy band
    canvas.drawRect(
      Rect.fromLTWH(
        kaabaRect.left + 1,
        kaabaRect.top + 10,
        kaabaRect.width - 2,
        5.5,
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFC59A3D), Color(0xFFF6E2A8), Color(0xFFC59A3D)],
        ).createShader(kaabaRect),
    );

    // Golden Multazam Door
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(kaabaX + 5, kaabaRect.bottom - 18, 8.5, 14),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFD9B45A),
    );

    // 8. Center Target Reticle (vertical hairline + lock pulse when aligned)
    final reticlePaint = Paint()
      ..color = isAligned
          ? gold.withValues(alpha: 0.72 + 0.28 * pulse)
          : (isDark ? Colors.white : const Color(0xFF1F1C18))
                .withValues(alpha: 0.28)
      ..strokeWidth = isAligned ? 1.4 : 0.9;
    canvas.drawLine(
      Offset(cx, horizonY - 56),
      Offset(cx, h - 6),
      reticlePaint,
    );

    if (isAligned) {
      final dotCenter = Offset(cx, horizonY - 56);
      canvas.drawCircle(
        dotCenter,
        5 + 3 * pulse,
        Paint()..color = gold.withValues(alpha: 0.28 * (1 - pulse * 0.4)),
      );
      canvas.drawCircle(dotCenter, 3.2, Paint()..color = gold);
    }
  }

  void _drawMinaret(Canvas canvas, double x, double baseY, bool isDark) {
    final bodyPaint = Paint()
      ..color = isDark ? const Color(0xFF28221A) : const Color(0xFFCBBFA9);
    const gold = Color(0xFFE7CE8E);

    // Shaft
    canvas.drawRect(Rect.fromLTWH(x - 4.5, baseY - 62, 9, 62), bodyPaint);
    // Balcony rings
    canvas.drawRect(Rect.fromLTWH(x - 6.5, baseY - 40, 13, 3), bodyPaint);
    canvas.drawRect(Rect.fromLTWH(x - 6, baseY - 62, 12, 3), bodyPaint);
    // Pointed spire
    final cap = Path()
      ..moveTo(x - 4.5, baseY - 62)
      ..quadraticBezierTo(x - 4.5, baseY - 72, x, baseY - 78)
      ..quadraticBezierTo(x + 4.5, baseY - 72, x + 4.5, baseY - 62)
      ..close();
    canvas.drawPath(cap, bodyPaint);
    canvas.drawCircle(
      Offset(x, baseY - 80),
      1.6,
      Paint()..color = gold.withValues(alpha: isDark ? 0.72 : 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _KaabaHorizonPainter oldDelegate) =>
      oldDelegate.heading != heading ||
      oldDelegate.signedDelta != signedDelta ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isAligned != isAligned ||
      oldDelegate.pulse != pulse;
}

class _CompassRulerPainter extends CustomPainter {
  const _CompassRulerPainter({
    required this.heading,
    required this.qiblaBearing,
    required this.isDark,
    required this.isAligned,
  });

  final double heading;
  final double qiblaBearing;
  final bool isDark;
  final bool isAligned;

  static const _cardinals = <int, String>{
    0: 'N',
    90: 'E',
    180: 'S',
    270: 'W',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const pxPerDeg = 3.2;
    const gold = Color(0xFFE7CE8E);
    final labelColor = isDark
        ? Colors.white.withValues(alpha: 0.62)
        : const Color(0xFF5A5348);

    // Draw visible ticks in [-65, +65] around current heading
    final baseDeg = heading.floor();
    for (var offset = -65; offset <= 65; offset++) {
      final deg = ((baseDeg + offset) % 360 + 360) % 360;
      final x = cx + (baseDeg + offset - heading) * pxPerDeg;
      if (x < 0 || x > size.width) continue;

      final edgeFade = (1.0 - ((x - cx).abs() / cx)).clamp(0.0, 1.0);
      final isMajor = deg % 15 == 0;
      final isMinor = deg % 5 == 0;
      if (!isMinor) continue;

      final tickH = isMajor ? 14.0 : 7.0;
      final tickColor = (isDark ? Colors.white : const Color(0xFF2C2721))
          .withValues(alpha: (isMajor ? 0.55 : 0.25) * edgeFade);
      canvas.drawLine(
        Offset(x, 8),
        Offset(x, 8 + tickH),
        Paint()
          ..color = tickColor
          ..strokeWidth = isMajor ? 1.2 : 0.9,
      );

      if (isMajor) {
        final text = _cardinals[deg] ?? '$deg';
        final isCardinal = _cardinals.containsKey(deg);
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: isCardinal ? 11.5 : 10,
              fontWeight: isCardinal ? FontWeight.w800 : FontWeight.w600,
              color: (isCardinal
                      ? (deg == 0
                            ? const Color(0xFFD96459)
                            : (isDark ? gold : const Color(0xFF9A6B14)))
                      : labelColor)
                  .withValues(alpha: edgeFade),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, 26));
      }
    }

    // Gliding gold Qibla diamond marker on the tape
    var qDelta = (qiblaBearing - heading) % 360;
    if (qDelta > 180) qDelta -= 360;
    if (qDelta < -180) qDelta += 360;
    final qx = (cx + qDelta * pxPerDeg).clamp(8.0, size.width - 8.0);
    final diamond = Path()
      ..moveTo(qx, 0)
      ..lineTo(qx + 4.5, 4.5)
      ..lineTo(qx, 9)
      ..lineTo(qx - 4.5, 4.5)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = isDark ? gold : const Color(0xFFB5862A),
    );

    // Fixed center indicator needle
    final needleColor = isAligned
        ? (isDark ? gold : const Color(0xFFB5862A))
        : (isDark ? Colors.white : const Color(0xFF1F1C18));
    canvas.drawLine(
      Offset(cx, 2),
      Offset(cx, 23),
      Paint()
        ..color = needleColor
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CompassRulerPainter oldDelegate) =>
      oldDelegate.heading != heading ||
      oldDelegate.qiblaBearing != qiblaBearing ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isAligned != isAligned;
}
