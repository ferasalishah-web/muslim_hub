import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';

/// Single canonical section heading widget for the entire Muslim Hub app.
///
/// Enforces one fixed size (`14.5px`), weight (`w700`), color
/// (`HubColors.textSecondary`), and locale-adaptive font (`Urbanist` /
/// `IBM Plex Sans Arabic`) across all screens, card groups, and bottom sheets.
class HubSectionHeader extends StatelessWidget {
  const HubSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.badgeLabel,
    this.badgeType = HubBadgeType.neutral,
    this.padding = const EdgeInsets.symmetric(horizontal: 4),
  });

  final String title;
  final Widget? trailing;
  final String? badgeLabel;
  final HubBadgeType badgeType;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HubTypography.sectionHeading(context),
            ),
          ),
          if (badgeLabel != null) ...[
            const SizedBox(width: 8),
            HubBadge(
              label: badgeLabel!,
              type: badgeType,
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

