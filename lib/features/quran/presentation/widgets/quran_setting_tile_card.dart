import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Quiet-luxury setting row card built cleanly on top of [HubCard] and [HubBadge].
class QuranSettingTileCard extends StatelessWidget {
  const QuranSettingTileCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.valueBadge,
    this.trailing,
    this.bottomControl,
    this.onTap,
    this.iconColor,
  });

  final PhosphorIconData icon;
  final String title;
  final String? subtitle;
  final String? valueBadge;
  final Widget? trailing;
  final Widget? bottomControl;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final effectiveIconColor = iconColor ?? HubColors.sagePrimary;

    return HubCard(
      onTap: onTap,
      borderRadius: HubSpacing.radiusCard,
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.md,
        vertical: HubSpacing.mdCompact,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: effectiveIconColor.withValues(
                    alpha: isDark ? 0.16 : 0.08,
                  ),
                  borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                  border: Border.all(
                    color: effectiveIconColor.withValues(
                      alpha: isDark ? 0.28 : 0.15,
                    ),
                    width: 0.8,
                  ),
                ),
                child: Center(
                  child: PhosphorIcon(
                    icon,
                    size: 19,
                    color: effectiveIconColor,
                  ),
                ),
              ),
              const SizedBox(width: HubSpacing.mdCompact),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: isUrdu
                                  ? 'Noto Nastaliq Urdu'
                                  : 'Urbanist',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                        ),
                        if (valueBadge != null) ...[
                          const SizedBox(width: HubSpacing.xs),
                          HubBadge(
                            label: valueBadge!,
                            type: HubBadgeType.success,
                          ),
                        ],
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: isUrdu
                              ? 'Noto Nastaliq Urdu'
                              : 'Urbanist',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          color: HubColors.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: HubSpacing.xs),
                trailing!,
              ],
            ],
          ),
          if (bottomControl != null) ...[
            const SizedBox(height: HubSpacing.sm),
            bottomControl!,
          ],
        ],
      ),
    );
  }
}
