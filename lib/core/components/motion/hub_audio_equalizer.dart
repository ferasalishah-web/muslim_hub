import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Crisp 3-bar animated emerald audio equalizer for active Quran recitation
/// badges and mini-player controls.
///
/// Smoothly dances while [isPlaying] is `true`, settles to calm resting bars
/// when paused, and parks cleanly during Flutter tests or Reduced Motion.
class HubAudioEqualizer extends StatefulWidget {
  const HubAudioEqualizer({
    super.key,
    required this.isPlaying,
    required this.color,
    this.size = 12.0,
  });

  final bool isPlaying;
  final Color color;
  final double size;

  @override
  State<HubAudioEqualizer> createState() => _HubAudioEqualizerState();
}

class _HubAudioEqualizerState extends State<HubAudioEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(HubAudioEqualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      _sync();
    }
  }

  void _sync() {
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      if (_controller.isAnimating) _controller.stop(canceled: false);
      return;
    }
    final active = TickerMode.valuesOf(context).enabled && widget.isPlaying;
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
    final barWidth = (widget.size * 0.20).clamp(2.0, 3.0);
    final gap = (widget.size * 0.14).clamp(1.4, 2.2);

    return SizedBox(
      width: barWidth * 3 + gap * 2,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final phase = _controller.value * 2 * math.pi;
          final h1 = widget.isPlaying && !isTestBinding
              ? 0.35 + 0.65 * ((math.sin(phase) + 1) / 2)
              : 0.42;
          final h2 = widget.isPlaying && !isTestBinding
              ? 0.35 + 0.65 * ((math.sin(phase + 2.1) + 1) / 2)
              : 0.72;
          final h3 = widget.isPlaying && !isTestBinding
              ? 0.35 + 0.65 * ((math.sin(phase + 4.2) + 1) / 2)
              : 0.36;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(barWidth, widget.size * h1),
              _bar(barWidth, widget.size * h2),
              _bar(barWidth, widget.size * h3),
            ],
          );
        },
      ),
    );
  }

  Widget _bar(double width, double height) {
    return Container(
      width: width,
      height: height.clamp(3.0, widget.size),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

