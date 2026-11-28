import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';

/// Reusable squircle card for Muslim Hub.
/// Follows quiet-luxury aesthetic with subtle borders and smooth paddings.
class HubCard extends StatelessWidget {
  const HubCard({
    super.key,
    required this.child,
    this.padding = HubSpacing.cardPadding,
    this.onTap,
    this.borderRadius = HubSpacing.radiusCard,
    this.isElevated = false,
    this.borderColor,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double borderRadius;
  final bool isElevated;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = backgroundColor ??
        (isElevated
            ? HubColors.surfaceElevated(isDark)
            : HubColors.surface(isDark));

    final border = Border.all(
      color: borderColor ?? HubColors.border(isDark),
      width: 0.8,
    );

    final radius = BorderRadius.circular(borderRadius);

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: border,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: child,
    );

    if (onTap != null) {
      return HubTouchFeedback(
        onTap: onTap,
        borderRadius: radius,
        child: content,
      );
    }

    return content;
  }
}

