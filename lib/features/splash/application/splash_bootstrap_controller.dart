import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:muslim_hub/core/typography/protected_script_font_loader.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Post-splash target screen resolved from persisted user state.
enum SplashDestination {
  home,
  onboarding,
}

/// Coordinates lightweight startup warmups and next-route resolution for
/// [SplashScreen] without blocking the first frame.
abstract final class SplashBootstrapController {
  static const String _onboardingKey = 'onboarding_completed_v2';

  static const List<String> _essentialAssets = [
    'assets/images/fajr.webp',
    'assets/images/dhuhr.webp',
    'assets/images/asr.webp',
    'assets/images/maghrib.webp',
    'assets/images/isha.webp',
    'assets/images/app_icon_ui.png',
  ];

  /// Resolves whether the user should enter the main shell or onboarding.
  static SplashDestination resolveDestination(SharedPreferences prefs) {
    final completed = prefs.getBool(_onboardingKey) ?? false;
    return completed ? SplashDestination.home : SplashDestination.onboarding;
  }

  /// Warms up prayer hero images, cached `Outfit` clock font, and background
  /// Quran isolate decoding in parallel so Home and Quran open with zero flash.
  static void warmupEssentialAssets(BuildContext context) {
    unawaited(ProtectedScriptFontLoader.ensureLoaded());
    unawaited(RuntimeClockFontLoader.ensureLoaded());
    if (!isTestBinding) {
      unawaited(preloadQuranData().then<void>((_) {}, onError: (_) {}));
    }
    for (final asset in _essentialAssets) {
      unawaited(
        precacheImage(
          ResizeImage.resizeIfNeeded(600, null, AssetImage(asset)),
          context,
        ).catchError((_) {}),
      );
    }
  }
}

