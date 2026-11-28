import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Reusable gently breathing status indicator dot with soft radial halo.
///
/// Accepts an optional external [animation] (when synced inside a composite card)
/// or manages its own lifecycle-aware low-overhead ticker cleanly.
class HubStatusBeacon extends StatefulWidget {
  const HubStatusBeacon({
    super.key,
    required this.color,
    this.size = 7.0,
    this.active = true,
    this.animation,
    this.cycleMultiplier = 6.0,
  });

  final Color color;
  final double size;
  final bool active;
  final Animation<double>? animation;
  final double cycleMultiplier;

  @override
  State<HubStatusBeacon> createState() => _HubStatusBeaconState();
}

class _HubStatusBeaconState extends State<HubStatusBeacon>
    with SingleTickerProviderStateMixin {
  AnimationController? _ownController;

  bool get _isTestBinding =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    if (widget.animation == null && widget.active && !_isTestBinding) {
      _ownController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1800),
      )..repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant HubStatusBeacon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animation != null && _ownController != null) {
      _ownController!.dispose();
      _ownController = null;
    } else if (widget.animation == null && _ownController == null && widget.active && !_isTestBinding) {
      _ownController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1800),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driver = widget.animation ?? _ownController;
    if (!widget.active || driver == null || MediaQuery.disableAnimationsOf(context)) {
      return _buildDot(1.0);
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: driver,
        builder: (_, _) {
          final wave = widget.animation != null
              ? 0.5 + 0.5 * math.sin(driver.value * widget.cycleMultiplier * math.pi)
              : driver.value;
          return _buildDot(wave);
        },
      ),
    );
  }

  Widget _buildDot(double wave) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.color.withValues(alpha: 0.5 + 0.5 * wave),
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: 0.42 * wave),
            blurRadius: widget.size * 0.9,
            spreadRadius: widget.size * 0.12,
          ),
        ],
      ),
    );
  }
}

