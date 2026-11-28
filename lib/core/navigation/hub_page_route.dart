import 'package:flutter/material.dart';

/// Native OS-delegating route for Muslim Hub.
///
/// Subtypes [MaterialPageRoute] directly so every push/pop uses the platform's
/// native [PageTransitionsTheme] (Android 14 [PredictiveBackPageTransitionsBuilder],
/// iOS [CupertinoPageTransitionsBuilder]) with zero custom transition overhead.
class HubPageRoute<T> extends MaterialPageRoute<T> {
  HubPageRoute({
    required super.builder,
    super.settings,
    super.maintainState = true,
    super.fullscreenDialog = false,
    super.allowSnapshotting = true,
  });
}
