import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Ultra-subtle metallic gold light sweep that glides across luxury hero cards
/// (Home Hero Prayer & Ramadan Countdown) once every 5.5 seconds.
///
/// Automatically pauses when offscreen ([TickerMode]), respects system Reduced
/// Motion, and stays parked in Flutter tests so `pumpAndSettle` never hangs.
class HubGoldSheen extends StatefulWidget {
  const HubGoldSheen({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.sheenColor,
    this.intensity,
  });

  final Widget child;
  final double borderRadius;
  final Color? sheenColor;
  final double? intensity;

  @override
  State<HubGoldSheen> createState() => _HubGoldSheenState();
}

class _HubGoldSheenState extends State<HubGoldSheen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      if (_controller.isAnimating) _controller.stop(canceled: false);
      return;
    }
    final active = TickerMode.valuesOf(context).enabled;
    if (active) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = widget.sheenColor ??
        (isDark ? HubColors.goldSoft : HubColors.goldAccent);
    final peakAlpha = widget.intensity ?? (isDark ? 0.12 : 0.10);

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    // Sweep during first 20% (~1.1s), calm rest for remaining 80%
                    final t = _controller.value;
                    if (t > 0.22) return const SizedBox.shrink();
                    final progress = Curves.easeInOutCubic.transform(t / 0.22);
                    return CustomPaint(
                      painter: _GoldSheenPainter(
                        progress: progress,
                        color: color,
                        peakAlpha: peakAlpha,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldSheenPainter extends CustomPainter {
  const _GoldSheenPainter({
    required this.progress,
    required this.color,
    required this.peakAlpha,
  });

  final double progress;
  final Color color;
  final double peakAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final bandWidth = size.width * 0.42;
    final startX = -bandWidth + (size.width + bandWidth * 2) * progress;
    final rect = Rect.fromLTWH(startX, 0, bandWidth, size.height);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: peakAlpha),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_GoldSheenPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.peakAlpha != peakAlpha;
}

