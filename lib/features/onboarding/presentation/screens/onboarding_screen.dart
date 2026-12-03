import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/country_city_service.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_adhan_reminders_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_arrival_language_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_bottom_bar.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_horizon_location_step.dart';
import 'package:muslim_hub/features/onboarding/presentation/widgets/onboarding_mushaf_showcase_step.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_picker_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

enum OnboardingStep { welcome, features, location, notifications }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  var _step = OnboardingStep.welcome;
  bool _requestingNotifications = false;
  bool _updatingLocation = false;
  String? _country;
  String? _countryCode;
  String? _city;

  @override
  void initState() {
    super.initState();
    final location = ref.read(userLocationNotifierProvider);
    _country = location?.country;
    _countryCode = location?.countryCode;
    _city = location?.city;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final currentLang = ref.read(appSettingsNotifierProvider).language;
      if (currentLang != AppLanguage.en && currentLang != AppLanguage.ur) {
        ref
            .read(appSettingsNotifierProvider.notifier)
            .setLanguage(AppLanguage.en);
      }
      if (ref.read(appSettingsNotifierProvider).themeMode != ThemeMode.system) {
        ref
            .read(appSettingsNotifierProvider.notifier)
            .setThemeMode(ThemeMode.system);
      }
    });
  }

  void _next() {
    if (_step.index == OnboardingStep.values.length - 1) {
      _finish();
      return;
    }
    setState(() => _step = OnboardingStep.values[_step.index + 1]);
  }

  void _back() {
    if (_step.index > 0) {
      setState(() => _step = OnboardingStep.values[_step.index - 1]);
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

  Future<void> _useAutomaticLocation() async {
    if (_updatingLocation) return;
    setState(() => _updatingLocation = true);
    var updated = false;
    try {
      updated = await ref
          .read(userLocationNotifierProvider.notifier)
          .updateUserLocation();
    } catch (_) {
      updated = false;
    }
    if (!mounted) return;
    final location = ref.read(userLocationNotifierProvider);
    setState(() {
      _updatingLocation = false;
      if (updated) {
        _country = location?.country;
        _countryCode = location?.countryCode;
        _city = location?.city;
      }
    });
    showHubToast(
      context,
      updated
          ? context.loc.locationUpdated
          : context.loc.locationPermissionDenied,
    );
  }

  Future<void> _continueFromLocation() async {
    if (_updatingLocation) return;
    final savedLocation = ref.read(userLocationNotifierProvider);
    if (savedLocation != null) {
      _next();
      return;
    }

    setState(() => _updatingLocation = true);
    try {
      await ref
          .read(userLocationNotifierProvider.notifier)
          .autoRequestLocationIfNeeded();
    } catch (_) {
      // Non-blocking fallback
    }
    if (!mounted) return;
    final location = ref.read(userLocationNotifierProvider);
    setState(() {
      _updatingLocation = false;
      if (location != null) {
        _country = location.country;
        _countryCode = location.countryCode;
        _city = location.city;
      }
    });
    _next();
  }

  Future<void> _chooseCountry() async {
    final country = await Navigator.of(context).push<CountryOption>(
      MaterialPageRoute<CountryOption>(
        settings: const RouteSettings(name: AnalyticsScreenNames.countryPicker),
        builder: (_) => CountryPickerScreen(
          selectedCountryCode: _countryCode,
          selectedCountryName: _country,
        ),
      ),
    );
    if (!mounted || country == null) return;
    setState(() {
      if (_countryCode != country.code) _city = null;
      _country = country.name;
      _countryCode = country.code;
    });
    _chooseCity();
  }

  Future<void> _chooseCity() async {
    if (_country == null || _countryCode == null) return;
    final country = CountryOption(
      name: _country!,
      code: _countryCode!,
      emoji: '',
    );
    final city = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        settings: const RouteSettings(name: AnalyticsScreenNames.cityPicker),
        builder: (_) => CityPickerScreen(country: country, selectedCity: _city),
      ),
    );
    if (!mounted || city == null) return;
    setState(() {
      _updatingLocation = true;
    });
    final updated = await ref
        .read(userLocationNotifierProvider.notifier)
        .setManualLocation(
          country: country.name,
          countryCode: country.code,
          city: city,
        );
    if (!mounted) return;
    setState(() {
      _updatingLocation = false;
      if (updated) {
        _city = city;
      }
    });
    showHubToast(
      context,
      updated ? context.loc.locationUpdated : context.loc.locationNotFound,
    );
  }

  Future<void> _finish() async {
    await ref
        .read(sharedPreferencesProvider)
        .setBool('onboarding_completed_v2', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AnalyticsScreenNames.home),
        builder: (_) => const AppShellScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final canvasBg = isDark ? const Color(0xFF090F0C) : const Color(0xFFFAF8F4);

    return Scaffold(
      backgroundColor: canvasBg,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.75),
            radius: 1.15,
            colors: isDark
                ? [
                    const Color(0xFF064E3B).withValues(alpha: 0.30),
                    const Color(0xFF090F0C),
                  ]
                : [
                    const Color(0xFF047857).withValues(alpha: 0.08),
                    const Color(0xFFFAF8F4),
                  ],
          ),
        ),
        child: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, palette, isDark, isUrdu),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: switch (_step) {
                      OnboardingStep.welcome => OnboardingWelcomeStep(
                          palette: palette,
                          isDark: isDark,
                          isUrdu: isUrdu,
                        ),
                      OnboardingStep.features => OnboardingFeaturesStep(
                          palette: palette,
                          isDark: isDark,
                          isUrdu: isUrdu,
                        ),
                      OnboardingStep.location => OnboardingLocationStep(
                          palette: palette,
                          isDark: isDark,
                          isUrdu: isUrdu,
                          updatingLocation: _updatingLocation,
                          city: _city,
                          country: _country,
                          onUseAutomaticLocation: _useAutomaticLocation,
                          onChooseCountry: _chooseCountry,
                        ),
                      OnboardingStep.notifications => OnboardingNotificationStep(
                          palette: palette,
                          isDark: isDark,
                          isUrdu: isUrdu,
                        ),
                    },
                  ),
                ),
              ),
            ),
            OnboardingBottomBar(
              palette: palette,
              isUrdu: isUrdu,
              isLast: _step == OnboardingStep.notifications,
              isLoading: _requestingNotifications || _updatingLocation,
              onContinue: switch (_step) {
                OnboardingStep.location => _continueFromLocation,
                OnboardingStep.notifications => _requestNotifications,
                _ => _next,
              },
              onSkip: _finish,
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    SettingsPalette palette,
    bool isDark,
    bool isUrdu,
  ) {
    final canBack = _step != OnboardingStep.welcome;
    final backIcon =
        isUrdu ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 40,
            child: canBack
                ? IconButton(
                    icon: Icon(backIcon, size: 22),
                    color: palette.title,
                    onPressed: _back,
                    tooltip: context.loc.back,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(OnboardingStep.values.length, (index) {
                  final active = index <= _step.index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: active ? 20 : 9,
                    height: 3.5,
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF047857)
                          : (isDark ? Colors.white24 : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
          ),
          _buildThemeToggle(context, palette, isDark),
        ],
      ),
    );
  }

  Widget _buildThemeToggle(
    BuildContext context,
    SettingsPalette palette,
    bool isDark,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final currentMode = ref.read(appSettingsNotifierProvider).themeMode;
          final nextMode = (currentMode == ThemeMode.dark ||
                  (currentMode == ThemeMode.system && isDark))
              ? ThemeMode.light
              : ThemeMode.dark;
          ref
              .read(appSettingsNotifierProvider.notifier)
              .setThemeMode(nextMode);
        },
        borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2824) : const Color(0xFFF1F5F3),
            borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                size: 15,
                color: isDark
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFFD97706),
              ),
              const SizedBox(width: 4),
              Text(
                isDark ? 'Dark' : 'Light',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: palette.title,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

