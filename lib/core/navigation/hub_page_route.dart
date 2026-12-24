import 'package:flutter/material.dart';

enum HubRouteTransition {
  /// Delegates to the platform's native [PageTransitionsTheme] (predictive back on Android, swipe-back on iOS).
  native,

  /// Editorial shared-axis glide (subtle zoom + upward drift + fade) for sanctuary transitions.
  sharedAxis,
}

/// Native OS-delegating route for Muslim Hub with optional shared-axis motion.
class HubPageRoute<T> extends MaterialPageRoute<T> {
  HubPageRoute({
    required super.builder,
    super.settings,
    super.maintainState = true,
    super.fullscreenDialog = false,
    super.allowSnapshotting = true,
    this.transition = HubRouteTransition.native,
  });

  final HubRouteTransition transition;

  @override
  Duration get transitionDuration =>
      transition == HubRouteTransition.sharedAxis
          ? const Duration(milliseconds: 280)
          : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      transition == HubRouteTransition.sharedAxis
          ? const Duration(milliseconds: 220)
          : super.reverseTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (transition == HubRouteTransition.native ||
        MediaQuery.disableAnimationsOf(context)) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.965, end: 1.0).animate(curved),
          child: child,
        ),
      ),
    );
  }
}
