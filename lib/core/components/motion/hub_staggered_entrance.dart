import 'package:flutter/material.dart';

/// Structural wrapper kept for entrance slot compatibility across screens.
///
/// Renders [child] immediately at full opacity so OS native page transitions
/// slide incoming screens into view cleanly with zero initial blank frame or
/// delayed content flicker.
class HubStaggeredEntrance extends StatelessWidget {
  const HubStaggeredEntrance({
    super.key,
    required this.child,
    required this.index,
    this.duration = const Duration(milliseconds: 260),
    this.staggerDelay = const Duration(milliseconds: 22),
    this.slideOffset = 0.035,
    this.curve = Curves.easeOutCubic,
  });

  /// The child widget to render.
  final Widget child;

  /// Legacy sequence index preserved for source compatibility.
  final int index;

  /// Preserved constructor parameter for source compatibility.
  final Duration duration;

  /// Preserved constructor parameter for source compatibility.
  final Duration staggerDelay;

  /// Preserved constructor parameter for source compatibility.
  final double slideOffset;

  /// Preserved constructor parameter for source compatibility.
  final Curve curve;

  @override
  Widget build(BuildContext context) => child;
}
