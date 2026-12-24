import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';

/// Thumb-zone Floating Recitation Bar (Fitts's Law) with Illuminated Antique
/// Gold liquid-fill progress, zero-blink micro-rolling counter, and Prev/Next
/// Dua navigation.
class DuaRecitationBar extends ConsumerWidget {
  const DuaRecitationBar({
    super.key,
    required this.dua,
    required this.isDark,
    required this.isUrdu,
    required this.hasPager,
    required this.canGoPrev,
    required this.canGoNext,
    required this.onPrev,
    required this.onNext,
  });

  final DuaItem dua;
  final bool isDark;
  final bool isUrdu;
  final bool hasPager;
  final bool canGoPrev;
  final bool canGoNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(duaCountProvider(dua.id));
    final target = dua.recommendedCount > 0 ? dua.recommendedCount : 1;
    final completed = count >= target;
    final fillRatio = (count / target).clamp(0.0, 1.0);

    final completedBg = HubDesignTokens.primaryButtonBg(isDark);
    final completedFg = HubDesignTokens.primaryButtonFg(isDark);
    final goldIcon = HubColors.goldIcon(isDark);
    final fgColor = completed ? completedFg : HubColors.textPrimary(isDark);
    final iconColor = completed ? completedFg : goldIcon;

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        border: Border(
          top: BorderSide(color: HubColors.borderSubtle(isDark), width: 0.9),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              if (hasPager) ...[
                _BarIconButton(
                  icon: isUrdu
                      ? PhosphorIcons.caretRight
                      : PhosphorIcons.caretLeft,
                  enabled: canGoPrev,
                  isDark: isDark,
                  onTap: onPrev,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: HubTouchFeedback(
                  key: const ValueKey('dua_recite_button'),
                  scaleFactor: 0.975,
                  onTap: () {
                    final next = count + 1;
                    if (next == target) {
                      HapticFeedback.mediumImpact();
                    } else {
                      HapticFeedback.selectionClick();
                    }
                    ref.read(duaCountersProvider.notifier).increment(dua.id);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutQuart,
                      height: 46,
                      decoration: BoxDecoration(
                        color: HubDesignTokens.parchmentSurface(isDark),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: completed
                              ? completedBg
                              : (count > 0
                                    ? HubColors.goldBorder(isDark)
                                    : HubDesignTokens.parchmentBorder(isDark)),
                          width: 1.0,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Smooth Antique Gold liquid-fill progress sweep
                          Positioned.fill(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(end: fillRatio),
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutQuart,
                              builder: (_, ratio, _) {
                                if (ratio <= 0) return const SizedBox.shrink();
                                return FractionallySizedBox(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: ratio,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutCubic,
                                    color: completed
                                        ? completedBg
                                        : HubColors.goldAccent.withValues(
                                            alpha: isDark ? 0.24 : 0.20,
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Steady foreground row — zero full-row blinking
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                        opacity: anim,
                                        child: ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.85,
                                            end: 1.0,
                                          ).animate(anim),
                                          child: child,
                                        ),
                                      ),
                                  child: Icon(
                                    completed
                                        ? PhosphorIcons.checkCircleFill
                                        : HubIcons.duas,
                                    key: ValueKey<bool>(completed),
                                    size: 18,
                                    color: iconColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  style: TextStyle(
                                    fontFamily: isUrdu
                                        ? urduFontFamily
                                        : 'Urbanist',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: fgColor,
                                  ),
                                  child: Text(
                                    completed
                                        ? (isUrdu ? 'مکمل · ' : 'Completed · ')
                                        : (isUrdu ? 'پڑھیں · ' : 'Recite · '),
                                  ),
                                ),
                                // Micro-rolling count digit only
                                ClipRect(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    switchInCurve: Curves.easeOutQuart,
                                    switchOutCurve: Curves.easeInQuart,
                                    layoutBuilder:
                                        (currentChild, previousChildren) =>
                                            Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                ...previousChildren,
                                                ?currentChild,
                                              ],
                                            ),
                                    transitionBuilder: (child, anim) =>
                                        FadeTransition(
                                          opacity: anim,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 0.35),
                                              end: Offset.zero,
                                            ).animate(anim),
                                            child: child,
                                          ),
                                        ),
                                    child: Text(
                                      '$count',
                                      key: ValueKey<int>(count),
                                      style: TextStyle(
                                        fontFamily: 'Urbanist',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: fgColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  '/$target',
                                  style: TextStyle(
                                    fontFamily: 'Urbanist',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: fgColor.withValues(alpha: 0.72),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutQuart,
                child: count > 0
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: _BarIconButton(
                          icon: HubIcons.reset,
                          enabled: true,
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(duaCountersProvider.notifier)
                                .reset(dua.id);
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if (hasPager) ...[
                const SizedBox(width: 10),
                _BarIconButton(
                  icon: isUrdu
                      ? PhosphorIcons.caretLeft
                      : PhosphorIcons.caretRight,
                  enabled: canGoNext,
                  isDark: isDark,
                  onTap: onNext,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BarIconButton extends StatelessWidget {
  const _BarIconButton({
    required this.icon,
    required this.enabled,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTouchFeedback(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 46,
        decoration: BoxDecoration(
          color: HubDesignTokens.parchmentSurface(isDark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: HubDesignTokens.parchmentBorder(isDark),
            width: 0.9,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 19,
          color: enabled
              ? HubColors.textPrimary(isDark)
              : HubColors.textMuted(isDark).withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
