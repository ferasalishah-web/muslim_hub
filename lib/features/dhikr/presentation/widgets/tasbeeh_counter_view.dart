import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/dhikr/application/dhikr_logic.dart';
import 'package:muslim_hub/features/dhikr/application/dhikr_provider.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class TasbeehCounterView extends ConsumerStatefulWidget {
  const TasbeehCounterView({super.key});

  @override
  ConsumerState<TasbeehCounterView> createState() => _TasbeehCounterViewState();
}

class _TasbeehCounterViewState extends ConsumerState<TasbeehCounterView>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _tapBounceController;
  late final Animation<double> _tapBounceAnimation;
  late final AnimationController _ambientBreatheController;
  late final Animation<double> _ambientBreatheAnimation;
  late final AnimationController _rippleController;
  bool _isMilestoneRipple = false;
  bool _isResumed = true;

  bool get _isTestBinding =>
      Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Tactile spring bounce on count tap (140ms quick response)
    _tapBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _tapBounceAnimation = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(
        parent: _tapBounceController,
        curve: Curves.easeOutBack,
      ),
    );

    // Concentric ripple ring on every tap (420ms)
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    // Peaceful organic ambient breathing loop on the outer ring (3600ms)
    _ambientBreatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _ambientBreatheAnimation = Tween<double>(begin: 1.0, end: 1.025).animate(
      CurvedAnimation(
        parent: _ambientBreatheController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isResumed = state == AppLifecycleState.resumed;
    if (mounted) _syncTicker();
  }

  void _syncTicker() {
    if (_isTestBinding || !mounted) return;
    final tickerEnabled = TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (_isResumed && tickerEnabled) {
      if (!_ambientBreatheController.isAnimating) {
        _ambientBreatheController.repeat(reverse: true);
      }
    } else if (_ambientBreatheController.isAnimating) {
      _ambientBreatheController.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tapBounceController.dispose();
    _rippleController.dispose();
    _ambientBreatheController.dispose();
    super.dispose();
  }

  void _handleTap(TasbeehNotifier notifier, TasbeehState currentState) {
    final nextCount = currentState.count + 1;
    final hitMilestone =
        nextCount == currentState.target ||
        nextCount == 33 ||
        nextCount == 99 ||
        nextCount == 100;
    if (hitMilestone) {
      HapticFeedback.mediumImpact();
    }
    if (!_isTestBinding && !MediaQuery.disableAnimationsOf(context)) {
      _isMilestoneRipple = hitMilestone;
      _tapBounceController.forward(from: 0.0).then((_) {
        if (mounted) _tapBounceController.reverse();
      });
      _rippleController.forward(from: 0.0);
    }
    notifier.increment();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasbeehNotifierProvider);
    final notifier = ref.read(tasbeehNotifierProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((s) => s.isVisible),
    );

    return Column(
      children: [
        // Spacing below the pinned Tab Bar
        const SizedBox(height: HubSpacing.sm),

        // Top Presets Carousel with consistent Figma Spacing
        SizedBox(
          height: 38,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
            scrollDirection: Axis.horizontal,
            itemCount: DhikrLogics.presets.length,
            separatorBuilder: (_, _) => const SizedBox(width: HubSpacing.xs),
            itemBuilder: (context, index) {
              final preset = DhikrLogics.presets[index];
              final isSelected = state.selectedPresetIndex == index;

              return ChoiceChip(
                label: Text(preset.transliteration),
                selected: isSelected,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  notifier.selectPreset(index);
                },
                selectedColor: HubColors.goldSurface(isDark),
                backgroundColor: HubColors.surface(isDark),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? HubColors.goldIcon(isDark)
                      : HubColors.textSecondary(isDark),
                ),
                side: BorderSide(
                  color: isSelected
                      ? HubColors.goldBorder(isDark)
                      : HubColors.borderSubtle(isDark),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                ),
                showCheckmark: false,
              );
            },
          ),
        ),

        // Main Tap Zone (Screen-Wide Gesture with Spring Scale Response and Proportional Spacing)
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final dialSize =
                  (constraints.maxHeight - 132).clamp(136.0, 200.0);
              return Semantics(
                button: true,
                label:
                    '${state.currentDhikr.transliteration}, ${state.count} of ${state.target}. Tap to increment.',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _handleTap(notifier, state),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: HubSpacing.xl),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),

                      // Arabic Zikr & Translation with smooth cross-fade on preset switch
                      AnimatedSwitcher(
                        duration: Platform.environment.containsKey('FLUTTER_TEST')
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(opacity: animation, child: child);
                        },
                        child: Column(
                          key: ValueKey<int>(state.selectedPresetIndex),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.currentDhikr.arabic,
                              style: HubTypography.arabic(
                                isDark: isDark,
                                fontSize: 32,
                                height: 1.35,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: HubSpacing.compact),
                            Text(
                              state.currentDhikr.transliteration,
                              style: HubTypography.bodySecondary(
                                isDark,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: HubSpacing.xxxs),
                            Text(
                              state.currentDhikr.englishMeaning,
                              style: HubTypography.caption(isDark),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const Spacer(flex: 2),

                      // Circular Progress Dial with ambient breathing and tap pop
                      RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _ambientBreatheAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _ambientBreatheAnimation.value,
                              child: child,
                            );
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Expanding Concentric Ripple on Every Tap
                              AnimatedBuilder(
                                animation: _rippleController,
                                builder: (context, _) {
                                  if (_rippleController.value == 0.0 ||
                                      _rippleController.isDismissed) {
                                    return const SizedBox.shrink();
                                  }
                                  final t = Curves.easeOutCubic
                                      .transform(_rippleController.value);
                                  final rippleColor = _isMilestoneRipple
                                      ? const Color(0xFFD4AF37)
                                      : HubColors.goldIcon(isDark);
                                  final opacity = (1.0 - t) *
                                      (_isMilestoneRipple ? 0.55 : 0.30);
                                  return Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Transform.scale(
                                        scale: 0.88 +
                                            (t *
                                                (_isMilestoneRipple
                                                    ? 0.48
                                                    : 0.34)),
                                        child: Container(
                                          width: dialSize,
                                          height: dialSize,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: rippleColor.withValues(
                                                alpha: opacity,
                                              ),
                                              width: (_isMilestoneRipple
                                                      ? 4.0
                                                      : 3.0) *
                                                  (1.0 - t * 0.6),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_isMilestoneRipple)
                                        Transform.scale(
                                          scale: 0.94 + (t * 0.28),
                                          child: Container(
                                            width: dialSize,
                                            height: dialSize,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: rippleColor.withValues(
                                                  alpha: opacity * 0.6,
                                                ),
                                                width: 1.8 * (1.0 - t * 0.5),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),

                              // Smoothly Sweeping Progress Arc
                              SizedBox(
                                width: dialSize,
                                height: dialSize,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: state.progress,
                                    end: state.progress,
                                  ),
                                  duration: _isTestBinding
                                      ? Duration.zero
                                      : const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, animatedProgress, _) =>
                                      CustomPaint(
                                    painter: _CircularProgressPainter(
                                      progress: animatedProgress,
                                      isDark: isDark,
                                    ),
                                  ),
                                ),
                              ),

                              // Center Numbers with Spring Bounce & Rolling Digit Transition
                              ScaleTransition(
                                scale: _tapBounceAnimation,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedSwitcher(
                                      duration: _isTestBinding
                                          ? Duration.zero
                                          : const Duration(milliseconds: 140),
                                      transitionBuilder: (child, animation) {
                                        final slide = Tween<Offset>(
                                          begin: const Offset(0, 0.22),
                                          end: Offset.zero,
                                        ).animate(animation);
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: slide,
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: Text(
                                        state.count.toString(),
                                        key: ValueKey<int>(state.count),
                                        style: HubTypography.tasbeehCounter(
                                            isDark),
                                      ),
                                    ),
                                    const SizedBox(height: HubSpacing.xxs),
                                    Text(
                                      isUrdu
                                          ? 'ہدف ${state.target}'
                                          : 'Target ${state.target}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: HubColors.textSecondary(isDark),
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(flex: 2),

                      // Tap Instruction Hint
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: HubSpacing.mdCompact,
                          vertical: HubSpacing.compact,
                        ),
                        decoration: BoxDecoration(
                          color: HubColors.surfaceElevated(isDark),
                          borderRadius:
                              BorderRadius.circular(HubSpacing.radiusCard),
                          border: Border.all(
                            color: HubColors.borderSubtle(isDark),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PhosphorIcon(
                              PhosphorIcons.handTap,
                              size: 14,
                              color: HubColors.goldIcon(isDark),
                            ),
                            const SizedBox(width: HubSpacing.compact),
                            Text(
                              isUrdu
                                  ? 'شمار کرنے کے لیے کہیں بھی ٹیپ کریں'
                                  : 'Tap anywhere to count',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: HubColors.textSecondary(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(flex: 3),
                    ],
                  ),
                ),
                ),
              );
            },
          ),
        ),

        // Bottom Controls Row with safe clearance above Bottom Navigation Bar
        Padding(
          padding: EdgeInsets.fromLTRB(
            HubSpacing.xl,
            0,
            HubSpacing.xl,
            playerVisible ? HubSpacing.sm : (68.0 + HubSpacing.sm),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Reset Button
              IconButton(
                onPressed: state.count == 0 ? null : notifier.reset,
                icon: PhosphorIcon(
                  PhosphorIcons.arrowsCounterClockwise,
                  size: 22,
                  color: state.count == 0
                      ? HubColors.textMuted(isDark)
                      : HubColors.textPrimary(isDark),
                ),
                tooltip: 'Reset Counter',
              ),

              // Today's Total Pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: HubSpacing.md,
                  vertical: HubSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: HubColors.surface(isDark),
                  borderRadius: BorderRadius.circular(HubSpacing.radiusPill),
                  border: Border.all(
                    color: HubColors.border(isDark),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      PhosphorIcons.flameFill,
                      size: 16,
                      color: HubColors.goldAccent,
                    ),
                    const SizedBox(width: HubSpacing.compact),
                    Text(
                      "Today: ${state.todayTotal}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                  ],
                ),
              ),

              // Haptic Toggle Button
              IconButton(
                onPressed: notifier.toggleHaptics,
                icon: PhosphorIcon(
                  state.isHapticEnabled
                      ? PhosphorIcons.vibrateFill
                      : PhosphorIcons.vibrate,
                  size: 22,
                  color: state.isHapticEnabled
                      ? HubColors.goldIcon(isDark)
                      : HubColors.textMuted(isDark),
                ),
                tooltip: 'Haptics Feedback',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _CircularProgressPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 16) / 2;

    // Track Background
    final trackPaint = Paint()
      ..color = HubColors.borderSubtle(isDark)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    canvas.drawCircle(center, radius, trackPaint);

    // Active Progress Arc
    final progressPaint = Paint()
      ..color = HubColors.goldIcon(isDark)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
