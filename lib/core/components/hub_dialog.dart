import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Unified modal presentation for Muslim Hub.
///
/// Follows the app-wide Bottom-Sheet-First design language: [HubDialog.show]
/// slides up cleanly from the bottom via [HubBottomSheet] with Muslim Hub's
/// tactile spring-jump entrance, minimal title-only header (zero extra icon
/// clutter), and ergonomic bottom action buttons.
class HubDialog extends StatelessWidget {
  const HubDialog({
    super.key,
    required this.title,
    required this.content,
    this.subtitle,
    this.icon,
    this.actions,
    this.titleColor,
    this.backgroundColor,
  });

  final String title;
  final String? subtitle;
  final Widget content;

  /// Kept for backward-compatible callers; intentionally omitted for minimal
  /// clutter-free dialog headers across the entire app.
  final Widget? icon;
  final List<Widget>? actions;
  final Color? titleColor;
  final Color? backgroundColor;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    String? subtitle,
    Widget? icon,
    List<Widget>? actions,
    Color? titleColor,
    Color? backgroundColor,
    bool barrierDismissible = true,
  }) {
    return HubBottomSheet.show<T>(
      context: context,
      title: title,
      subtitle: subtitle,
      titleColor: titleColor,
      backgroundColor: backgroundColor,
      showCloseButton: barrierDismissible,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.md,
          HubSpacing.lg,
          HubSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            content,
            if (actions != null && actions.isNotEmpty) ...[
              const SizedBox(height: 22),
              Row(
                children: [
                  for (int i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: actions[i]),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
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
              color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor ?? HubColors.textPrimary(isDark),
                  fontFamily: localizedFontFamily(context),
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: isUrduLocale(context) ? 1.55 : 1.25,
                  letterSpacing: isUrduLocale(context) ? 0 : -0.3,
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
