import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// World-class glassmorphic modal dialog with frosted blur backdrop and
/// smooth spring animations. Proprietary to Muslim Hub.
class HubDialog extends StatelessWidget {
  const HubDialog({
    super.key,
    required this.title,
    required this.content,
    this.icon,
    this.actions,
    this.titleColor,
    this.backgroundColor,
  });

  final String title;
  final Widget content;
  final Widget? icon;
  final List<Widget>? actions;
  final Color? titleColor;
  final Color? backgroundColor;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    Widget? icon,
    List<Widget>? actions,
    Color? titleColor,
    Color? backgroundColor,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: HubDialog(
                title: title,
                content: content,
                icon: icon,
                actions: actions,
                titleColor: titleColor,
                backgroundColor: backgroundColor,
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.90, end: 1.0).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.lg,
        vertical: HubSpacing.xl,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? HubColors.surface(isDark),
          borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
          border: Border.all(
            color: HubColors.borderSubtle(isDark),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icon != null) ...[
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: HubColors.sagePrimary.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: icon,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: titleColor ?? HubColors.textPrimary(isDark),
                  fontFamily: localizedFontFamily(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: isUrduLocale(context) ? 1.55 : 1.25,
                  letterSpacing: isUrduLocale(context) ? 0 : -0.2,
                ),
              ),
              const SizedBox(height: 12),
              content,
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(height: 22),
                Row(
                  children: [
                    for (int i = 0; i < actions!.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(child: actions![i]),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

