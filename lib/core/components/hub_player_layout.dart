import 'dart:math' as math;
import 'package:flutter/widgets.dart';

const double quranMiniPlayerContentHeight = 56;
const double standardScreenBottomPadding = 60;
const double screenBottomPaddingWithPlayer = 120;
const double navigationScreenBottomPadding = 128;
const double navigationScreenBottomPaddingWithPlayer = 12;

class QuranPlayerVisibility extends InheritedWidget {
  const QuranPlayerVisibility({
    super.key,
    required this.isVisible,
    required super.child,
  });

  final bool isVisible;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<QuranPlayerVisibility>()
          ?.isVisible ??
      false;

  @override
  bool updateShouldNotify(QuranPlayerVisibility oldWidget) =>
      isVisible != oldWidget.isVisible;
}

double quranPlayerAwareBottomPadding(
  BuildContext context, {
  required bool playerVisible,
  double spacing = standardScreenBottomPadding,
}) {
  final bottomSafeArea = MediaQuery.paddingOf(context).bottom;
  if (!playerVisible) {
    return spacing + bottomSafeArea;
  }
  // Content height (56) + bottom safe area + 56px breathing room for shadows and scroll
  final computed = quranMiniPlayerContentHeight + bottomSafeArea + 56.0;
  return math.max(screenBottomPaddingWithPlayer, computed);
}

double navigationScreenPlayerAwareBottomPadding({
  required bool playerVisible,
}) => playerVisible
    ? navigationScreenBottomPaddingWithPlayer
    : navigationScreenBottomPadding;

