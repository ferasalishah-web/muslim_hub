import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';

/// An item in [HubSegmentedTabBar].
class HubTabItem {
  const HubTabItem({
    required this.label,
    this.icon,
    this.badge,
  });

  final String label;
  final IconData? icon;
  final String? badge;
}

/// A quiet-luxury, brand-unified segmented tab bar for Muslim Hub.
///
/// Ensures visual consistency across screens (Amal Tracker, Dhikr & Tasbeeh,
/// and Prayer Schedule), featuring:
/// - Signature Deep Sage Green active indicator pill (`HubColors.sagePrimary`).
/// - Smooth 220ms fluid animated transition with [Curves.easeOutCubic].
/// - Optional [richItems] with icons/Arabic sub-labels and [isScrollable] mode
///   inside the exact same enclosed segmented track.
/// - Tactile [HapticFeedback.selectionClick] on selection.
/// - Full light / dark theme adaptation.
class HubSegmentedTabBar extends StatelessWidget {
  const HubSegmentedTabBar({
    super.key,
    this.items = const [],
    this.richItems,
    required this.selectedIndex,
    required this.onTabSelected,
    this.margin,
    this.height = HubSpacing.segmentedBarHeight,
    this.activeColor,
    this.activeTextColor,
    this.isScrollable = false,
  }) : assert(
         richItems != null || items.length > 0,
         'Provide either items or richItems to HubSegmentedTabBar.',
       );

  /// Plain string tab labels (for compact fixed-width bars).
  final List<String> items;

  /// Optional structured tabs with leading icon and subtle trailing text/Arabic script.
  final List<HubTabItem>? richItems;

  /// Index of the currently active tab.
  final int selectedIndex;

  /// Callback when a tab is selected.
  final ValueChanged<int> onTabSelected;

  /// Custom outer margin.
  final EdgeInsetsGeometry? margin;

  /// Overall height of the segmented bar (defaults to 44dp).
  final double height;

  /// Override active pill color (defaults to [HubDesignTokens.primaryButtonBg]).
  final Color? activeColor;

  /// Text color on the active pill (defaults to [HubDesignTokens.primaryButtonFg]).
  final Color? activeTextColor;

  /// Enables smooth horizontal scrolling inside the enclosed track for 5+ tabs.
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isDefaultDark = isDark && activeColor == null;
    final pillColor = activeColor ??
        (isDark
            ? const Color(0xFF28241E)
            : HubDesignTokens.primaryButtonBg(false));
    final pillBorder = isDefaultDark
        ? Border.all(
            color: HubColors.goldAccent.withValues(alpha: 0.45),
            width: 1.0,
          )
        : null;
    final resolvedActiveText = activeTextColor ??
        (isDark ? HubColors.goldSoft : HubDesignTokens.primaryButtonFg(false));
    final inactiveTextColor = isDark
        ? const Color(0xFFB8B2A6)
        : HubColors.textSecondary(false);
    final trayColor = isDark ? const Color(0xFF151412) : HubColors.surface(false);
    final trayBorderColor = isDark
        ? const Color(0xFF2A2722)
        : HubColors.border(false);

    final resolvedItems = richItems ??
        items.map((label) => HubTabItem(label: label)).toList(growable: false);

    Widget buildTab(int index, {bool showPillBackground = true}) {
      final item = resolvedItems[index];
      final isSelected = selectedIndex == index;

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!isSelected) {
            HapticFeedback.selectionClick();
            onTabSelected(index);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          padding: isScrollable
              ? const EdgeInsets.symmetric(horizontal: HubSpacing.sm)
              : null,
          decoration: showPillBackground
              ? BoxDecoration(
                  color: isSelected ? pillColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                  border: isSelected ? pillBorder : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.35)
                                : pillColor.withValues(alpha: 0.20),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                )
              : null,
          child: Row(
            mainAxisSize: isScrollable ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (item.icon != null) ...[
                Icon(
                  item.icon,
                  size: 14.5,
                  color: isSelected ? resolvedActiveText : inactiveTextColor,
                ),
                const SizedBox(width: HubSpacing.compact),
              ],
              Flexible(
                fit: isScrollable ? FlexFit.loose : FlexFit.loose,
                child: Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: isUrdu ? HubTypography.urduFontFamily : 'Urbanist',
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? resolvedActiveText : inactiveTextColor,
                    letterSpacing: isUrdu ? 0.0 : -0.15,
                    height: isUrdu ? 1.55 : 1.25,
                  ),
                ),
              ),
              if (item.badge != null && item.badge!.isNotEmpty) ...[
                const SizedBox(width: 5),
                Text(
                  item.badge!,
                  style: TextStyle(
                    fontFamily: HubTypography.arabicFontFamily,
                    fontSize: 11,
                    color: isSelected
                        ? resolvedActiveText.withValues(alpha: 0.85)
                        : HubColors.textMuted(isDark),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Container(
      height: height,
      margin: margin ?? EdgeInsets.zero,
      padding: const EdgeInsets.all(HubSpacing.xxs),
      decoration: BoxDecoration(
        color: trayColor,
        borderRadius: BorderRadius.circular(HubSpacing.radiusLg),
        border: Border.all(
          color: trayBorderColor,
          width: 1.0,
        ),
      ),
      child: isScrollable
          ? ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: kHubScrollPhysics,
              itemCount: resolvedItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: HubSpacing.xxs),
              itemBuilder: (_, index) => buildTab(index),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final count = resolvedItems.length;
                final tabWidth = count > 0 ? constraints.maxWidth / count : 0.0;
                final clampedIndex = selectedIndex.clamp(0, count - 1);

                return Stack(
                  children: [
                    AnimatedPositionedDirectional(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      start: clampedIndex * tabWidth,
                      top: 0,
                      bottom: 0,
                      width: tabWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: pillColor,
                          borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                          border: pillBorder,
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black.withValues(alpha: 0.35)
                                  : pillColor.withValues(alpha: 0.20),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(
                        count,
                        (index) => Expanded(
                          child: buildTab(index, showPillBackground: false),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
