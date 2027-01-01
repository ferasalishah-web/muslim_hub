import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Signature Muslim Hub motion primitive: antique-gold shimmer dust particles
/// gently drift inward and dissolve into crisp foreground content (ideal for
/// Arabic calligraphy like Name of the Day, Ayah of the Day, and Ramadan Duas).
///
/// Pure GPU [CustomPainter] — 0 KB asset bloat, respects reduced-motion and
/// settles instantly inside widget tests.
class HubGoldDustReveal extends StatefulWidget {
  const HubGoldDustReveal({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 850),
    this.delay = Duration.zero,
    this.particleCount = 26,
    this.seed = 42,
    this.replayOnTap = false,
  });

  final Widget child;
  final Duration duration;
  final Duration delay;
  final int particleCount;
  final int seed;
  final bool replayOnTap;

  @override
  State<HubGoldDustReveal> createState() => _HubGoldDustRevealState();
}

class _HubGoldDustRevealState extends State<HubGoldDustReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_GoldGrain> _grains;

  @override
  void initState() {
    super.initState();
    _grains = _generateGrains(widget.particleCount, widget.seed);
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    if (isTestBinding) {
      _controller.value = 1.0;
    } else if (widget.delay > Duration.zero) {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    } else {
      _controller.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    if (!widget.replayOnTap || isTestBinding) return;
    _controller.forward(from: 0);
  }

  List<_GoldGrain> _generateGrains(int count, int seed) {
    final rng = math.Random(seed);
    return List.generate(count, (i) {
      return _GoldGrain(
        nx: 0.08 + rng.nextDouble() * 0.84,
        ny: 0.14 + rng.nextDouble() * 0.72,
        driftX: (rng.nextDouble() - 0.5) * 34.0,
        driftY: (rng.nextDouble() - 0.5) * 22.0 - 8.0,
        radius: 0.9 + rng.nextDouble() * 1.9,
        sparkle: i % 4 == 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFFB5862A);

    final content = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final eased = Curves.easeOutCubic.transform(t);
          final textOpacity = Curves.easeOut.transform(
            ((t - 0.16) / 0.84).clamp(0.0, 1.0),
          );
          final liftY = (1.0 - eased) * 5.0;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Opacity(
                opacity: textOpacity,
                child: Transform.translate(
                  offset: Offset(0, liftY),
                  child: child,
                ),
              ),
              if (t < 0.995)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _GoldDustPainter(
                        grains: _grains,
                        progress: t,
                        gold: gold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        child: widget.child,
      ),
    );

    if (!widget.replayOnTap) return content;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _replay,
      child: content,
    );
  }
}

class _GoldGrain {
  const _GoldGrain({
    required this.nx,
    required this.ny,
    required this.driftX,
    required this.driftY,
    required this.radius,
    required this.sparkle,
  });

  final double nx;
  final double ny;
  final double driftX;
  final double driftY;
  final double radius;
  final bool sparkle;
}

class _GoldDustPainter extends CustomPainter {
  const _GoldDustPainter({
    required this.grains,
    required this.progress,
    required this.gold,
  });

  final List<_GoldGrain> grains;
  final double progress;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final gather = 1.0 - Curves.easeOutCubic.transform(progress);
    final fade = math.sin(progress * math.pi).clamp(0.0, 1.0);
    if (fade <= 0.01) return;

    for (final g in grains) {
      final px = g.nx * size.width + g.driftX * gather;
      final py = g.ny * size.height + g.driftY * gather;
      final alpha = (0.85 * fade).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = (g.sparkle ? const Color(0xFFFFF3C9) : gold).withValues(
          alpha: alpha,
        );

      if (g.sparkle) {
        final ray = g.radius * 2.2 * (0.65 + 0.35 * fade);
        final stroke = Paint()
          ..color = paint.color
          ..strokeWidth = 0.85
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(px - ray, py), Offset(px + ray, py), stroke);
        canvas.drawLine(Offset(px, py - ray), Offset(px, py + ray), stroke);
      } else {
        canvas.drawCircle(Offset(px, py), g.radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GoldDustPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.gold != gold;
}
