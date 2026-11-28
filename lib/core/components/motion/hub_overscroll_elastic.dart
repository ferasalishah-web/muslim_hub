import 'package:flutter/material.dart';

/// A zero-overhead elastic hero wrapper.
///
/// Delegates all overscroll dynamics directly to the platform's hardware-accelerated
/// overscroll compositor ([StretchingOverscrollIndicator] on Android and native
/// physics on iOS) without any Dart widget-tree rebuilds or scroll-position listener
/// overhead during user scrolling.
class HubOverscrollElastic extends StatelessWidget {
  const HubOverscrollElastic({
    super.key,
    required this.child,
    this.maxScale = 1.04,
  });

  /// The child widget.
  final Widget child;

  /// Maximum scale expansion factor (retained for API compatibility).
  final double maxScale;

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
