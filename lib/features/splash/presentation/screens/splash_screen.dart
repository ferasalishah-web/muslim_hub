import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/splash/application/splash_bootstrap_controller.dart';
import 'package:muslim_hub/features/splash/presentation/widgets/splash_emblem_halo.dart';

/// Seamless Warm Obsidian Ink & Illuminated Antique Gold Splash Screen.
///
/// Pixel-matched to the Android native splash canvas (`#F7F5F0` Light /
/// `#0E0D0C` Dark) so cold launch feels like one continuous breath into Home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const Duration displayDuration = Duration(milliseconds: 850);
  static const Duration animationDuration = Duration(milliseconds: 780);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _haloProgress;
  late final Animation<double> _bismillahOpacity;
  late final Animation<Offset> _bismillahSlide;
  late final Animation<double> _brandOpacity;
  late final Animation<Offset> _brandSlide;
  late final Animation<double> _ruleProgress;

  Timer? _navigationTimer;
  bool _warmedUp = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: SplashScreen.animationDuration,
    );

    _haloProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.68, curve: Curves.easeOutCubic),
    );

    _bismillahOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.56, curve: Curves.easeOutCubic),
    );
    _bismillahSlide =
        Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.16, 0.60, curve: Curves.easeOutCubic),
          ),
        );

    _brandOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic),
    );
    _brandSlide =
        Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.28, 0.76, curve: Curves.easeOutCubic),
          ),
        );

    _ruleProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.96, curve: Curves.easeOutQuart),
    );

    _controller.forward();
    _navigationTimer = Timer(
      SplashScreen.displayDuration,
      _navigateToNextScreen,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_warmedUp) {
      _warmedUp = true;
      SplashBootstrapController.warmupEssentialAssets(context);
    }
  }

  void _navigateToNextScreen() {
    if (!mounted) return;
    final destination = SplashBootstrapController.resolveDestination(
      ref.read(sharedPreferencesProvider),
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => destination == SplashDestination.home
            ? const AppShellScreen()
            : const OnboardingScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = HubColors.goldIcon(isDark);

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Steady Emblem + Tracing Illuminated Antique Gold Halo
                Hero(
                  tag: 'muslim_hub_emblem',
                  child: SplashEmblemHalo(
                    progress: _haloProgress,
                    isDark: isDark,
                  ),
                ),

                const SizedBox(height: 22),

                // 2. Quiet Sacred Bismillah in DigitalKhattIndoPak
                FadeTransition(
                  opacity: _bismillahOpacity,
                  child: SlideTransition(
                    position: _bismillahSlide,
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        'بِسْمِ اللّٰهِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: HubTypography.arabicFontFamily,
                          fontFamilyFallback: HubTypography.arabicFontFallback,
                          fontSize: 20,
                          height: 1.5,
                          color: gold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // 3. Editorial Brand Wordmark & Concise Tagline
                FadeTransition(
                  opacity: _brandOpacity,
                  child: SlideTransition(
                    position: _brandSlide,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isUrdu ? 'مسلم ہب' : 'Muslim Hub',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: isUrdu ? 28 : 27,
                            fontWeight: FontWeight.w800,
                            letterSpacing: isUrdu ? 0 : -0.4,
                            height: isUrdu ? 1.4 : 1.15,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isUrdu
                              ? 'نماز، قرآن اور اذکار کا روزمرہ ساتھی'
                              : 'Daily Prayer, Quran & Dhikr',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: isUrdu ? 14 : 13.5,
                            fontWeight: FontWeight.w500,
                            height: isUrdu ? 1.5 : 1.35,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 4. Expanding Illuminated Antique Gold Hairline Rule
                AnimatedBuilder(
                  animation: _ruleProgress,
                  builder: (_, _) => Container(
                    width: 44 * _ruleProgress.value,
                    height: 1.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: [
                          gold.withValues(alpha: 0.0),
                          gold.withValues(alpha: 0.85),
                          gold.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
