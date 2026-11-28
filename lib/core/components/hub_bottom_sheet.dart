import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Canonical frosted glassmorphic bottom sheet for Muslim Hub.
/// Reused across all feature sheets with optional theme surface overrides.
class HubBottomSheet extends StatelessWidget {
  const HubBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.backgroundColor,
    this.borderColor,
    this.titleColor,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? titleColor;

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    String? subtitle,
    Widget? trailing,
    Color? backgroundColor,
    Color? borderColor,
    Color? titleColor,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: HubBottomSheet(
            title: title,
            subtitle: subtitle,
            trailing: trailing,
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final effectiveBg = backgroundColor ?? HubColors.surface(isDark);
    final effectiveBorder = borderColor ?? HubColors.borderSubtle(isDark);
    final effectiveTitleColor = titleColor ?? HubColors.textPrimary(isDark);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(HubSpacing.radiusHero + 4),
        ),
        border: Border.all(
          color: effectiveBorder,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.14),
            blurRadius: 28,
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
            const SizedBox(height: HubSpacing.smCompact),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: HubColors.textMuted(isDark).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HubSpacing.lg,
                  HubSpacing.sm,
                  HubSpacing.lg,
                  HubSpacing.smCompact,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title!,
                            style: TextStyle(
                              fontFamily: localizedFontFamily(context),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: effectiveTitleColor,
                              height: isUrdu ? 1.55 : 1.25,
                              letterSpacing: isUrdu ? 0 : -0.2,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: TextStyle(
                                fontFamily: localizedFontFamily(context),
                                fontSize: 12.5,
                                height: isUrdu ? 1.55 : 1.3,
                                color: effectiveTitleColor.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    ?trailing,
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
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
