import 'package:flutter/services.dart';

/// Business logic and interaction helpers for the main App Shell.
abstract final class AppShellLogics {
  /// Provides subtle tactile click when switching bottom tabs
  static void onTabSwitch() {
    HapticFeedback.selectionClick();
  }
}

