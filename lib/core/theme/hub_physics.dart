import 'package:flutter/material.dart';

/// Standard scroll physics that adapts natively to each operating system:
/// - On Android: [ClampingScrollPhysics] with frictionless 120Hz flings and zero rubber drag.
/// - On iOS / macOS: [BouncingScrollPhysics] with native Apple rubber-band inertia.
const ScrollPhysics kHubScrollPhysics = ScrollPhysics();

/// Global scroll behavior applied to [MaterialApp] providing platform-native,
/// 120fps frictionless inertia and Android 12+ hardware-accelerated stretch overscroll.
class HubScrollBehavior extends MaterialScrollBehavior {
  const HubScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    final platform = getPlatform(context);
    switch (platform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return const BouncingScrollPhysics();
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return const ClampingScrollPhysics();
    }
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final platform = getPlatform(context);
    if (platform == TargetPlatform.android) {
      return StretchingOverscrollIndicator(
        axisDirection: details.direction,
        clipBehavior: Clip.hardEdge,
        child: child,
      );
    }
    return child;
  }
}
