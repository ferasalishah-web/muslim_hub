import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_icon_badge.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Lightweight scope marker placed around [HubBottomSheet] content so
/// descendant [HubStaggeredEntrance] widgets animate exclusively inside
/// intentionally summoned sheets while main tabs & sub-pages stay instant.
class HubSheetMotionScope extends InheritedWidget {
  const HubSheetMotionScope({super.key, required super.child});

  static bool isInsideSheet(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<HubSheetMotionScope>() !=
        null;
  }

  @override
  bool updateShouldNotify(covariant HubSheetMotionScope oldWidget) => false;
}

/// Canonical minimal animated bottom sheet for Muslim Hub.
///
/// Features a signature physical spring-pop rise ("subtle tactile jump") with
/// expanding pill handle, zero clutter (clean title-only header without extra
/// icon boxes or subheadings), and reusable [HubSheetOptionTile] rows.
class HubBottomSheet extends StatefulWidget {
  const HubBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.headerIcon,
    this.trailing,
    this.showCloseButton = true,
    this.backgroundColor,
    this.borderColor,
    this.titleColor,
  });

  final Widget child;
  final String? title;
  final String? subtitle;

  /// Kept for backward-compatible callers; intentionally omitted from the
  /// minimal sheet header.
  final IconData? headerIcon;
  final Widget? trailing;
  final bool showCloseButton;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? titleColor;

  static const AnimationStyle _sheetMotionStyle = AnimationStyle(
    duration: Duration(milliseconds: 340),
    reverseDuration: Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    String? subtitle,
    IconData? headerIcon,
    Widget? trailing,
    bool showCloseButton = true,
    Color? backgroundColor,
    Color? borderColor,
    Color? titleColor,
    bool isScrollControlled = true,
  }) {
    if (!isTestBinding) {
      HapticFeedback.lightImpact();
    }
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: Colors.black.withValues(alpha: 0.48),
      sheetAnimationStyle: _sheetMotionStyle,
      builder: (context) => RepaintBoundary(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: HubBottomSheet(
            title: title,
            subtitle: subtitle,
            headerIcon: headerIcon,
            trailing: trailing,
            showCloseButton: showCloseButton,
            backgroundColor: backgroundColor,
            borderColor: borderColor,
            titleColor: titleColor,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  State<HubBottomSheet> createState() => _HubBottomSheetState();
}

class _HubBottomSheetState extends State<HubBottomSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _jumpOffset;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _handleWidth;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    // Calm Apple-like micro-jump settle: rises slightly past target (-5px)
    // then lands cleanly at 0px without feeling bouncy or heavy.
    _jumpOffset = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 24.0,
          end: -5.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -5.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 40,
      ),
    ]).animate(_controller);

    _scaleAnim = Tween<double>(
      begin: 0.965,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _handleWidth = Tween<double>(
      begin: 20.0,
      end: 44.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    if (isTestBinding) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final effectiveBg = widget.backgroundColor ?? HubColors.surface(isDark);
    final effectiveBorder = widget.borderColor ?? HubColors.borderSubtle(isDark);
    final effectiveTitleColor =
        widget.titleColor ?? HubColors.textPrimary(isDark);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _jumpOffset.value),
          child: Transform.scale(
            scale: _scaleAnim.value,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
      },
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(HubSpacing.radiusHero + 6),
          ),
          border: Border.all(
            color: effectiveBorder,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 11),
              Center(
                child: AnimatedBuilder(
                  animation: _handleWidth,
                  builder: (context, _) => Container(
                    width: _handleWidth.value,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFE7CE8E).withValues(alpha: 0.26)
                          : const Color(0xFF9A762A).withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              if (widget.title != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    HubSpacing.lg,
                    HubSpacing.md,
                    HubSpacing.md,
                    HubSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title!,
                              style: TextStyle(
                                fontFamily: localizedFontFamily(context),
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: effectiveTitleColor,
                                height: isUrdu ? 1.55 : 1.25,
                                letterSpacing: isUrdu ? 0 : -0.3,
                              ),
                            ),
                            if (widget.subtitle != null &&
                                widget.subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  height: isUrdu ? 1.5 : 1.3,
                                  color: effectiveTitleColor.withValues(
                                    alpha: 0.62,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (widget.trailing != null) widget.trailing!,
                      if (widget.trailing == null && widget.showCloseButton)
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onPressed: () {
                            if (!isTestBinding) {
                              HapticFeedback.selectionClick();
                            }
                            Navigator.of(context).maybePop();
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF221F1A)
                                : const Color(0xFFF3EDE2),
                            minimumSize: const Size(34, 34),
                            padding: EdgeInsets.zero,
                          ),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: effectiveTitleColor.withValues(alpha: 0.72),
                          ),
                        ),
                    ],
                  ),
                ),
                Divider(
                  color: effectiveBorder,
                  height: 1,
                ),
              ],
              Flexible(
                child: SingleChildScrollView(
                  physics: kHubScrollPhysics,
                  child: HubSheetMotionScope(child: widget.child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable tactile option tile designed for [HubBottomSheet] pickers.
/// Features clean minimal typography (no leading icon clutter), animated
/// emerald selection state, and spring-pop checkmark.
class HubSheetOptionTile extends StatelessWidget {
  const HubSheetOptionTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.icon,
    this.trailingLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// Kept for backward compatibility; omitted for ultra-minimal sheet rows.
  final IconData? icon;
  final String? trailingLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final bgColor = selected
        ? (isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4))
        : (isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF));
    final borderColor = selected
        ? HubColors.goldAccent.withValues(alpha: isDark ? 0.42 : 0.38)
        : HubColors.borderSubtle(isDark);
    final checkBg = isDark ? const Color(0xFFE2C67E) : const Color(0xFF9A762A);
    final checkFg = isDark ? const Color(0xFF161513) : Colors.white;

    return HubTouchFeedback(
      onTap: () {
        if (!isTestBinding) {
          HapticFeedback.selectionClick();
        }
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      scaleFactor: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: selected ? 1.0 : 0.85,
          ),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: HubColors.textPrimary(isDark),
                      height: isUrdu ? 1.55 : 1.25,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12.5,
                        color: HubColors.textSecondary(isDark),
                        height: isUrdu ? 1.55 : 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingLabel != null) ...[
              const SizedBox(width: 8),
              Text(
                trailingLabel!,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
            ],
            const SizedBox(width: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: selected
                  ? Container(
                      key: const ValueKey('selected'),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: checkBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 14.5,
                        color: checkFg,
                      ),
                    )
                  : Container(
                      key: const ValueKey('unselected'),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: HubColors.textMuted(
                            isDark,
                          ).withValues(alpha: 0.35),
                          width: 1.3,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clean grouped Warm Paper container for rows inside [HubBottomSheet].
///
/// Mirrors Settings' Dribbble-inspired card grammar: `1px` subtle hairline
/// border, zero drop shadow, and zero harsh M3 divider lines between items.
class HubSheetGroupCard extends StatelessWidget {
  const HubSheetGroupCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: HubDesignTokens.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Canonical unified action row for [HubBottomSheet].
///
/// Uses [HubIconBadge] (Illuminated Antique Gold on Warm Parchment), clean
/// 2-line-safe subtitles (zero text cutouts), optional trailing value pill,
/// and directional chevron. Pass [isDestructive] for clear/reset actions.
class HubSheetActionTile extends StatelessWidget {
  const HubSheetActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailingValue,
    this.showChevron = true,
    this.isDestructive = false,
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final bool showChevron;
  final bool isDestructive;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final destructiveColor = HubColors.error;
    final titleColor = isDestructive
        ? destructiveColor
        : HubColors.textPrimary(isDark);

    return Material(
      color: selected
          ? (isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4))
          : Colors.transparent,
      child: InkWell(
        onTap: () {
          if (!isTestBinding) {
            HapticFeedback.selectionClick();
          }
          onTap();
        },
        splashColor: HubColors.goldAccent.withValues(alpha: 0.08),
        highlightColor: HubColors.goldAccent.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              HubIconBadge(
                icon: icon,
                size: 38,
                iconSize: 19,
                borderRadius: 12,
                color: isDestructive ? destructiveColor : null,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                        height: isUrdu ? 1.5 : 1.25,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 12,
                          color: HubColors.textSecondary(isDark),
                          height: isUrdu ? 1.45 : 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingValue != null && trailingValue!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF221F1A)
                        : const Color(0xFFF3EDE2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trailingValue!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ),
              ],
              if (showChevron) ...[
                const SizedBox(width: 6),
                Icon(
                  isUrdu
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 19,
                  color: HubColors.textMuted(isDark),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Canonical unified toggle row for [HubBottomSheet].
///
/// Matches Settings' compact `0.84x` scaled Illuminated Antique Gold
/// [CupertinoSwitch] with [HubIconBadge] and 2-line-safe subtitles.
class HubSheetToggleTile extends StatelessWidget {
  const HubSheetToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final goldTrack =
        isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final inactiveTrack = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFFE5DFD4);

    return Semantics(
      toggled: value,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (!isTestBinding) {
              HapticFeedback.selectionClick();
            }
            onChanged(!value);
          },
          splashColor: HubColors.goldAccent.withValues(alpha: 0.08),
          highlightColor: HubColors.goldAccent.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                HubIconBadge(
                  icon: icon,
                  size: 38,
                  iconSize: 19,
                  borderRadius: 12,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: HubColors.textPrimary(isDark),
                          height: isUrdu ? 1.5 : 1.25,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 12,
                            color: HubColors.textSecondary(isDark),
                            height: isUrdu ? 1.45 : 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Transform.scale(
                  scale: 0.84,
                  alignment: AlignmentDirectional.centerEnd,
                  child: CupertinoSwitch(
                    value: value,
                    activeTrackColor: goldTrack,
                    inactiveTrackColor: inactiveTrack,
                    onChanged: (next) {
                      if (!isTestBinding) {
                        HapticFeedback.selectionClick();
                      }
                      onChanged(next);
                    },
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

/// Adaptive full-width primary pill button for [HubBottomSheet] & [HubDialog].
///
/// Warm Obsidian Ink in Light Mode, Illuminated Champagne Gold in Dark Mode,
/// with zero drop shadow.
class HubSheetPrimaryButton extends StatelessWidget {
  const HubSheetPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final bg = HubDesignTokens.primaryButtonBg(isDark);
    final fg = HubDesignTokens.primaryButtonFg(isDark);

    return HubTouchFeedback(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      scaleFactor: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: enabled ? bg : bg.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                  height: isUrdu ? 1.45 : 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Adaptive secondary pill button (Warm Parchment fill + hairline border) for
/// [HubBottomSheet] & [HubDialog].
class HubSheetSecondaryButton extends StatelessWidget {
  const HubSheetSecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fg = isDestructive
        ? HubColors.error
        : HubColors.textPrimary(isDark);
    final bg = isDestructive
        ? HubColors.error.withValues(alpha: isDark ? 0.14 : 0.08)
        : (isDark ? const Color(0xFF221F1A) : const Color(0xFFF3EDE2));
    final border = isDestructive
        ? HubColors.error.withValues(alpha: 0.28)
        : HubColors.borderSubtle(isDark);

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      scaleFactor: 0.98,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: border,
            width: HubDesignTokens.borderWidth,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  height: isUrdu ? 1.45 : 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
