import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const Duration displayDuration = Duration(milliseconds: 1200);
  static const Duration animationDuration = Duration(milliseconds: 950);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _glowAnimation;
  Timer? _navigationTimer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: SplashScreen.animationDuration,
    );

    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeInOut),
      ),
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
    _precacheEssentialAssets();
  }

  void _precacheEssentialAssets() {
    if (_precached) return;
    _precached = true;
    const prayerAssets = [
      'assets/images/fajr.webp',
      'assets/images/dhuhr.webp',
      'assets/images/asr.webp',
      'assets/images/maghrib.webp',
      'assets/images/isha.webp',
      'assets/images/app_icon.png',
    ];
    for (final asset in prayerAssets) {
      precacheImage(AssetImage(asset), context);
    }
  }

  void _navigateToNextScreen() {
    if (!mounted) return;
    final onboardingCompleted =
        ref.read(sharedPreferencesProvider).getBool('onboarding_completed_v2') ??
        false;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            onboardingCompleted
                ? const AppShellScreen()
                : const OnboardingScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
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

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Glowing Icon Container
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: HubColors.surface(isDark),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: HubColors.sagePrimary.withValues(
                            alpha: _glowAnimation.value,
                          ),
                          width: 1.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: HubColors.sagePrimary.withValues(
                              alpha: isDark ? 0.35 : 0.2,
                            ),
                            blurRadius: 28,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => const Icon(
                            Icons.auto_awesome,
                            size: 48,
                            color: HubColors.sagePrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // App Title
                    Text(
                      isUrdu ? 'مسلم ہب' : 'Muslim Hub',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: isUrdu ? 0 : -0.5,
                        color: HubColors.textPrimary(isDark),
                        fontFamily: isUrdu
                            ? 'Noto Nastaliq Urdu'
                            : 'Urbanist',
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Spiritual Subtitle
                    Text(
                      isUrdu
                          ? 'آپ کا روزمرہ روحانی ساتھی'
                          : 'Your Daily Spiritual Sanctuary',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: HubColors.textSecondary(isDark),
                        fontFamily: isUrdu
                            ? 'Noto Nastaliq Urdu'
                            : 'Urbanist',
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Subtle Emerald Progress Indicator
                    SizedBox(
                      width: 32,
                      height: 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          color: HubColors.sagePrimary,
                          backgroundColor: HubColors.borderSubtle(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

