import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';

/// Top header for all inner/detail/sub-pages:
/// Displays the unified sub-page top bar matching the official design specification:
/// - Back arrow (Icons.arrow_back_rounded, size 24, leadingWidth: 56)
/// - Left-aligned title (centerTitle: false, titleSpacing: 0)
/// - Typography: Outfit (or Urdu), size 19, bold FontWeight.w700
/// - Seamless background matching scaffold with zero harsh divider line
class HubSubPageBar extends StatelessWidget implements PreferredSizeWidget {
  const HubSubPageBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.bottom,
    this.subtitle,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final PreferredSizeWidget? bottom;
  final String? subtitle;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));

  @override
  Widget build(BuildContext context) {
    return HubAppBar(
      title: title,
      subtitle: subtitle,
      showBackButton: true,
      onBack: onBack,
      actions: trailing != null ? [trailing!] : null,
      bottom: bottom,
      showBottomDivider: false,
    );
  }
}
