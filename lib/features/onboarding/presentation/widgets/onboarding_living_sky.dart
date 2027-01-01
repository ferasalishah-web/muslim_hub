import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Continuous, GPU-rendered Living-Sky backdrop for Muslim Hub's 4-step
/// Onboarding story (`Night Arrival -> Dawn Intentions -> Golden Morning ->
/// Twilight Serenity`).
///
/// Morphs sky warmth, rising celestial orb, starlight, subtle mosque skyline,
/// and hanging Fanoos lanterns smoothly across steps — 0 KB added to the APK.
class OnboardingLivingSky extends StatefulWidget {
  const OnboardingLivingSky({
    super.key,
    required this.stepIndex,
    required this.isDark,
  });

  final int stepIndex;
  final bool isDark;

  @override
  State<OnboardingLivingSky> createState() => _OnboardingLivingSkyState();
}

class _OnboardingLivingSkyState extends State<OnboardingLivingSky>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      if (_ambientController.isAnimating) {
        _ambientController.stop(canceled: false);
      }
      return;
    }
    final active = TickerMode.valuesOf(context).enabled;
    if (active) {
      if (!_ambientController.isAnimating) _ambientController.repeat();
    } else if (_ambientController.isAnimating) {
      _ambientController.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetT = (widget.stepIndex / 3.0).clamp(0.0, 1.0);

    return IgnorePointer(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetT),
          duration: isTestBinding
              ? Duration.zero
              : const Duration(milliseconds: 680),
          curve: Curves.easeInOutCubic,
          builder: (context, storyProgress, _) => AnimatedBuilder(
            animation: _ambientController,
            builder: (context, _) => CustomPaint(
              painter: _OnboardingLivingSkyPainter(
                storyProgress: storyProgress,
                ambientPhase: _ambientController.value,
                isDark: widget.isDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingLivingSkyPainter extends CustomPainter {
  const _OnboardingLivingSkyPainter({
    required this.storyProgress,
    required this.ambientPhase,
    required this.isDark,
  });

  final double storyProgress;
  final double ambientPhase;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final breath = 0.86 + 0.14 * math.sin(ambientPhase * 2 * math.pi);
    final swayX = math.sin(ambientPhase * 2 * math.pi) * 2.8;
    const gold = Color(0xFFE7CE8E);

    // 1. Continuous morphing sky gradient across all 4 chapters
    final topColor = isDark
        ? _lerpMulti(
            const [
              Color(0xFF0E0D0C), // Step 0: Midnight Obsidian
              Color(0xFF17130E), // Step 1: Pre-Dawn
              Color(0xFF1E1810), // Step 2: Golden Morning
              Color(0xFF14110D), // Step 3: Twilight Serenity
            ],
            storyProgress,
          )
        : _lerpMulti(
            const [
              Color(0xFFF6F2E9), // Step 0: Warm Alabaster
              Color(0xFFF8F1E3), // Step 1: Soft Dawn Cream
              Color(0xFFFAF2DF), // Step 2: Golden Morning Mist
              Color(0xFFF4EDE0), // Step 3: Serene Dusk Parchment
            ],
            storyProgress,
          );

    final bottomColor = isDark
        ? _lerpMulti(
            const [
              Color(0xFF12100C),
              Color(0xFF19140E),
              Color(0xFF17130D),
              Color(0xFF0F0E0C),
            ],
            storyProgress,
          )
        : _lerpMulti(
            const [
              Color(0xFFEFE8D8),
              Color(0xFFF3E7D2),
              Color(0xFFF5E6C8),
              Color(0xFFECE3D3),
            ],
            storyProgress,
          );

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ).createShader(Offset.zero & size),
    );

    // 2. Gliding celestial horizon halo following the story arc
    final arcX = w * (0.18 + 0.64 * storyProgress);
    final arcY = h * (0.28 - 0.14 * math.sin(storyProgress * math.pi));
    final haloRadius = w * 0.62;
    canvas.drawCircle(
      Offset(arcX, arcY),
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: (isDark ? 0.16 : 0.22) * breath),
            gold.withValues(alpha: (isDark ? 0.05 : 0.08) * breath),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(
          Rect.fromCircle(center: Offset(arcX, arcY), radius: haloRadius),
        ),
    );

    // 3. Delicate twinkling starlight (stronger at Arrival & Twilight)
    final nightWeight = 0.45 + 0.55 * (1.0 - math.sin(storyProgress * math.pi));
    final starPaint = Paint();
    final starPoints = [
      Offset(w * 0.12, h * 0.10),
      Offset(w * 0.28, h * 0.07),
      Offset(w * 0.69, h * 0.08),
      Offset(w * 0.87, h * 0.13),
      Offset(w * 0.18, h * 0.21),
      Offset(w * 0.81, h * 0.22),
      Offset(w * 0.48, h * 0.05),
    ];
    for (var i = 0; i < starPoints.length; i++) {
      final twinkle =
          0.45 + 0.55 * math.sin(ambientPhase * 2 * math.pi + i * 1.1);
      final alpha = (isDark ? 0.36 : 0.22) * nightWeight * twinkle;
      starPaint.color = (isDark ? gold : const Color(0xFFB5862A)).withValues(
        alpha: alpha,
      );
      final pt = starPoints[i];
      canvas.drawCircle(pt, i.isEven ? 1.2 : 0.9, starPaint);
    }

    // 4. Gently swaying Fanoos lanterns fading in on Step 3 (Notifications)
    final lanternWeight = ((storyProgress - 0.62) / 0.38).clamp(0.0, 1.0);
    if (lanternWeight > 0.01) {
      _drawLantern(
        canvas,
        x: 24,
        swayX: swayX,
        cordLength: h * 0.11,
        alpha: lanternWeight,
        gold: isDark ? gold : const Color(0xFFB5862A),
        breath: breath,
      );
      _drawLantern(
        canvas,
        x: w - 24,
        swayX: -swayX * 0.85,
        cordLength: h * 0.14,
        alpha: lanternWeight,
        gold: isDark ? gold : const Color(0xFFB5862A),
        breath: breath,
      );
    }

    // 5. Subtle persistent mosque silhouette anchored softly along bottom edge
    final silColor = (isDark ? gold : const Color(0xFF7D6538)).withValues(
      alpha: isDark ? 0.09 : 0.10,
    );
    final silPaint = Paint()..color = silColor;
    final baseY = h;
    final cx = w / 2;

    // Gentle plinth
    canvas.drawRect(Rect.fromLTRB(0, h - 54, w, h), silPaint);

    // Central dome
    _drawOnionDome(
      canvas,
      paint: silPaint,
      cx: cx,
      baseY: baseY - 54,
      radiusX: w * 0.19,
      domeHeight: 74,
    );

    // Flanking subtle domes
    _drawOnionDome(
      canvas,
      paint: silPaint,
      cx: cx - w * 0.33,
      baseY: baseY - 54,
      radiusX: w * 0.11,
      domeHeight: 44,
    );
    _drawOnionDome(
      canvas,
      paint: silPaint,
      cx: cx + w * 0.33,
      baseY: baseY - 54,
      radiusX: w * 0.11,
      domeHeight: 44,
    );

    // Twin slender minarets
    for (final mx in [cx - w * 0.25, cx + w * 0.25]) {
      canvas.drawRect(Rect.fromLTWH(mx - 6, baseY - 168, 12, 114), silPaint);
      canvas.drawRect(Rect.fromLTWH(mx - 8.5, baseY - 134, 17, 4), silPaint);
      _drawOnionDome(
        canvas,
        paint: silPaint,
        cx: mx,
        baseY: baseY - 168,
        radiusX: 7,
        domeHeight: 20,
      );
    }
  }

  void _drawOnionDome(
    Canvas canvas, {
    required Paint paint,
    required double cx,
    required double baseY,
    required double radiusX,
    required double domeHeight,
  }) {
    final peakY = baseY - domeHeight;
    final path = Path()
      ..moveTo(cx - radiusX, baseY)
      ..cubicTo(
        cx - radiusX * 1.10,
        baseY - domeHeight * 0.48,
        cx - radiusX * 0.34,
        peakY + domeHeight * 0.16,
        cx,
        peakY,
      )
      ..cubicTo(
        cx + radiusX * 0.34,
        peakY + domeHeight * 0.16,
        cx + radiusX * 1.10,
        baseY - domeHeight * 0.48,
        cx + radiusX,
        baseY,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawLantern(
    Canvas canvas, {
    required double x,
    required double swayX,
    required double cordLength,
    required double alpha,
    required Color gold,
    required double breath,
  }) {
    final tipX = x + swayX;
    canvas.drawLine(
      Offset(x, 0),
      Offset(tipX, cordLength),
      Paint()
        ..color = gold.withValues(alpha: 0.34 * alpha)
        ..strokeWidth = 0.85,
    );
    final bodyH = 16.0;
    final bodyW = 10.0;
    final center = Offset(tipX, cordLength + bodyH * 0.52);

    canvas.drawCircle(
      center,
      18,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: 0.24 * alpha * breath),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 18)),
    );

    final path = Path()
      ..moveTo(tipX, cordLength)
      ..lineTo(tipX + bodyW * 0.46, cordLength + bodyH * 0.25)
      ..lineTo(tipX + bodyW * 0.50, cordLength + bodyH * 0.72)
      ..lineTo(tipX, cordLength + bodyH)
      ..lineTo(tipX - bodyW * 0.50, cordLength + bodyH * 0.72)
      ..lineTo(tipX - bodyW * 0.46, cordLength + bodyH * 0.25)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = gold.withValues(alpha: 0.20 * alpha),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = gold.withValues(alpha: 0.55 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );
  }

  Color _lerpMulti(List<Color> colors, double t) {
    final scaled = t.clamp(0.0, 1.0) * (colors.length - 1);
    final index = scaled.floor().clamp(0, colors.length - 2);
    final localT = scaled - index;
    return Color.lerp(colors[index], colors[index + 1], localT)!;
  }

  @override
  bool shouldRepaint(covariant _OnboardingLivingSkyPainter oldDelegate) =>
      oldDelegate.storyProgress != storyProgress ||
      oldDelegate.ambientPhase != ambientPhase ||
      oldDelegate.isDark != isDark;
}
