import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_adhan_reminders_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_arrival_language_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_bottom_bar.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_focus_goals_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_horizon_location_step.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

enum OnboardingStep { welcome, focus, location, notifications }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  var _step = OnboardingStep.welcome;
  bool _movingForward = true;
  bool _requestingNotifications = false;
  bool _updatingLocation = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final currentLang = ref.read(appSettingsNotifierProvider).language;
      if (currentLang != AppLanguage.en && currentLang != AppLanguage.ur) {
        ref
            .read(appSettingsNotifierProvider.notifier)
            .setLanguage(AppLanguage.en);
      }
    });
  }

  void _next() {
    if (_step.index == OnboardingStep.values.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _movingForward = true;
      _step = OnboardingStep.values[_step.index + 1];
    });
  }

  void _back() {
    if (_step.index > 0) {
      if (!isTestBinding) HapticFeedback.selectionClick();
      setState(() {
        _movingForward = false;
        _step = OnboardingStep.values[_step.index - 1];
      });
    }
  }

  Future<void> _requestNotifications() async {
    if (_requestingNotifications) return;
    setState(() => _requestingNotifications = true);
    try {
      final service = ref.read(notificationServiceProvider);
      await service.init();
      await service.requestPermissions();
      await ref
          .read(prayerNotificationManagerProvider)
          .scheduleNotifications(force: true);
    } catch (_) {
      // Non-blocking fallback
    }
    if (!mounted) return;
    setState(() => _requestingNotifications = false);
    _finish();
  }

  Future<void> _continueFromLocation() async {
    if (_updatingLocation) return;
    final savedLocation = ref.read(userLocationNotifierProvider);
    if (savedLocation != null) {
      _next();
      return;
    }

    setState(() => _updatingLocation = true);
    LocationUpdateResult result = LocationUpdateResult.failed;
    try {
      result = await ref
          .read(userLocationNotifierProvider.notifier)
          .updateUserLocationWithStatus();
    } catch (_) {
      result = LocationUpdateResult.failed;
    }
    if (!mounted) return;
    setState(() => _updatingLocation = false);
    if (result == LocationUpdateResult.serviceDisabled) {
      final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
      showHubToast(
        context,
        isUrdu
            ? 'درست اوقات کے لیے لوکیشن (GPS) آن کریں'
            : 'Please turn on Location (GPS) for exact village times.',
      );
      await Geolocator.openLocationSettings();
      return;
    }
    _next();
  }

  Future<void> _finish() async {
    await ref
        .read(sharedPreferencesProvider)
        .setBool('onboarding_completed_v2', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: AnalyticsScreenNames.home),
        pageBuilder: (_, _, _) => const AppShellScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(opacity: curved, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _handleContinue() {
    switch (_step) {
      case OnboardingStep.welcome:
      case OnboardingStep.focus:
        _next();
      case OnboardingStep.location:
        _continueFromLocation();
      case OnboardingStep.notifications:
        _requestNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final canvasBg = HubColors.background(isDark);
    final gold = HubColors.goldIcon(isDark);

    final isFirst = _step == OnboardingStep.welcome;
    final isLast = _step == OnboardingStep.notifications;
    final isLoading = _requestingNotifications || _updatingLocation;

    return PopScope(
      canPop: isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isFirst) _back();
      },
      child: Scaffold(
        backgroundColor: canvasBg,
        body: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.82),
              radius: 1.05,
              colors: [
                HubColors.goldAccent.withValues(alpha: isDark ? 0.08 : 0.06),
                canvasBg,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  children: [
                    // 1. Minimal Top Bar: Back Button + 4 Illuminated Gold Step Pills
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 40,
                            height: 40,
                            child: isFirst
                                ? const SizedBox.shrink()
                                : IconButton(
                                    key: const ValueKey('onboarding_back_btn'),
                                    onPressed: _back,
                                    icon: Icon(
                                      isUrdu
                                          ? Icons.arrow_forward_rounded
                                          : Icons.arrow_back_rounded,
                                      size: 21,
                                      color: HubColors.textPrimary(isDark),
                                    ),
                                  ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (
                                  var i = 0;
                                  i < OnboardingStep.values.length;
                                  i++
                                ) ...[
                                  if (i > 0) const SizedBox(width: 6),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                    width: i == _step.index ? 28 : 8,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i <= _step.index
                                          ? gold
                                          : HubColors.border(isDark),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),

                    // 2. Smooth Directional Step Canvas
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final beginX = _movingForward ? 0.06 : -0.06;
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(beginX, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: switch (_step) {
                          OnboardingStep.welcome => OnboardingWelcomeStep(
                            palette: palette,
                            isDark: isDark,
                            isUrdu: isUrdu,
                          ),
                          OnboardingStep.focus => OnboardingFocusGoalsStep(
                            palette: palette,
                            isDark: isDark,
                            isUrdu: isUrdu,
                          ),
                          OnboardingStep.location => OnboardingLocationStep(
                            palette: palette,
                            isDark: isDark,
                            isUrdu: isUrdu,
                          ),
                          OnboardingStep.notifications =>
                            OnboardingNotificationStep(
                              palette: palette,
                              isDark: isDark,
                              isUrdu: isUrdu,
                            ),
                        },
                      ),
                    ),

                    // 3. Adaptive Warm Obsidian / Champagne Gold Bottom CTA
                    OnboardingBottomBar(
                      palette: palette,
                      isUrdu: isUrdu,
                      isLast: isLast,
                      isLoading: isLoading,
                      onContinue: _handleContinue,
                      onSkip: _finish,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
