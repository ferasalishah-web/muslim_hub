import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/core/services/in_app_update_service.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/app_shell/presentation/widgets/hub_bottom_nav_bar.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/screens/amal_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_hub_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/settings_screen.dart';
import 'package:muslim_hub/core/components/fade_indexed_stack.dart';
import 'package:muslim_hub/core/components/hub_dialog.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';

import 'package:muslim_hub/features/prayer_times/application/live_prayer_audio_listener.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_overlay.dart';
import 'package:muslim_hub/features/home/presentation/screens/home_screen.dart';

final appShellTabIndexProvider = StateProvider<int>((ref) => 0);

class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key});

  @override
  ConsumerState<AppShellScreen> createState() {
    return _AppShellScreenState();
  }
}

class _AppShellScreenState extends ConsumerState<AppShellScreen>
    with WidgetsBindingObserver {
  static const _navigationScreenNames = <String>[
    AnalyticsScreenNames.home,
    AnalyticsScreenNames.quran,
    AnalyticsScreenNames.amal,
    AnalyticsScreenNames.settings,
  ];

  final List<int> _tabHistory = <int>[0];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Check for updates after the first frame (silent background flexible update)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        InAppUpdateService.instance.checkForUpdate(context);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      // Timers suspend while Android backgrounds/sleeps the app — force an
      // instant clock & calendar-day refresh so Home never shows yesterday's
      // prayer table or Hijri date.
      ref.invalidate(currentDayProvider);
      ref.invalidate(homeLiveTimeProvider);
    }
  }

  void _showExitConfirmation(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    HubDialog.show(
      context: context,
      title: context.loc.exitApp,
      icon: Image.asset(AppBranding.appIcon, width: 44, height: 44),
      content: Text(
        context.loc.exitAppConfirmation,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          color: HubColors.textSecondary(isDark),
          height: 1.45,
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: HubColors.borderSubtle(isDark)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 13),
          ),
          child: Text(
            context.loc.cancel,
            style: TextStyle(
              color: HubColors.textPrimary(isDark),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () => SystemNavigator.pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: HubDesignTokens.primaryButtonBg(isDark),
            foregroundColor: HubDesignTokens.primaryButtonFg(isDark),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 13),
          ),
          child: Text(
            context.loc.exit,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: HubDesignTokens.primaryButtonFg(isDark),
            ),
          ),
        ),
      ],
    );
  }

  void _selectDestination(int index, {bool recordHistory = true}) {
    final currentIndex = ref.read(appShellTabIndexProvider);
    if (currentIndex == index) return;

    if (recordHistory) {
      _tabHistory.remove(index);
      _tabHistory.add(index);
    }

    ref.read(appShellTabIndexProvider.notifier).state = index;
    ref
        .read(analyticsServiceProvider)
        .logScreenView(_navigationScreenNames[index]);
  }

  @override
  Widget build(BuildContext context) {
    // Keep live Adhan audio monitor globally active across all tabs
    ref.watch(livePrayerAudioNotifierProvider);
    final currentPageIndex = ref.watch(appShellTabIndexProvider);
    final showQuranPlayer = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final iconBrightness = Theme.of(context).brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
    final overlayStyle = SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      statusBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
      statusBarIconBrightness: currentPageIndex == 0
          ? Brightness.light
          : iconBrightness,
      statusBarBrightness: currentPageIndex == 0
          ? Brightness.dark
          : (Theme.of(context).brightness == Brightness.light
              ? Brightness.light
              : Brightness.dark),
      systemStatusBarContrastEnforced: false,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_tabHistory.length > 1) {
          _tabHistory.removeLast();
          _selectDestination(_tabHistory.last, recordHistory: false);
        } else if (currentPageIndex != 0) {
          _tabHistory
            ..clear()
            ..add(0);
          _selectDestination(0, recordHistory: false);
        } else {
          _showExitConfirmation(context);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: Scaffold(
          extendBody: !showQuranPlayer,
          body: FadeIndexedStack(
            index: currentPageIndex,
            children: [
              const RepaintBoundary(child: HomeScreen()),
              const RepaintBoundary(child: QuranHubScreen()),
              const RepaintBoundary(child: AmalScreen()),
              RepaintBoundary(
                child: SettingsScreen(onBack: () => _selectDestination(0)),
              ),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showQuranPlayer) const QuranMiniPlayer(),
              HubBottomNavBar(
                currentIndex: currentPageIndex,
                onDestinationSelected: _selectDestination,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
