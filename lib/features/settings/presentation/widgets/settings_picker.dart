import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class SettingsPickerScaffold extends ConsumerWidget {
  const SettingsPickerScaffold({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.header,
    this.bottomPadding,
  });

  final String title;
  final int itemCount;
  final Widget? header;
  final double? bottomPadding;
  final Widget Function(
    BuildContext context,
    int index,
    SettingsPalette palette,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = SettingsPalette.of(context);
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final effectiveBottomPadding =
        bottomPadding ??
        quranPlayerAwareBottomPadding(context, playerVisible: playerVisible);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(title: title, palette: palette),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView.separated(
                physics: kHubScrollPhysics,
                padding: EdgeInsets.fromLTRB(
                  HubSpacing.lg,
                  HubSpacing.sm,
                  HubSpacing.lg,
                  effectiveBottomPadding,
                ),
                itemCount: header != null ? itemCount + 1 : itemCount,
                separatorBuilder: (context, index) =>
                    SizedBox(height: (header != null && index == 0) ? 14 : 8),
                itemBuilder: (context, index) {
                  if (header != null && index == 0) {
                    return HubStaggeredEntrance(index: 0, child: header!);
                  }
                  final itemIndex = header != null ? index - 1 : index;
                  final item = itemBuilder(context, itemIndex, palette);
                  return itemIndex < 8
                      ? HubStaggeredEntrance(
                          index: header != null ? itemIndex + 1 : itemIndex,
                          child: item,
                        )
                      : item;
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class SettingsAppBar extends HubAppBar {
  const SettingsAppBar({
    super.key,
    required super.title,
    required super.palette,
    super.onBack,
    super.actions,
  }) : super(showBackButton: true);
}

class HomeLocationAction extends StatelessWidget {
  const HomeLocationAction({
    super.key,
    required this.location,
    required this.palette,
    required this.onTap,
  });

  final String location;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(HubSpacing.radiusPill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.location, color: palette.title, size: 16),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 145),
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.title,
                      fontFamily: 'Urbanist',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({
    super.key,
    required this.children,
    this.palette,
  });

  final List<Widget> children;
  final SettingsPalette? palette;

  @override
  Widget build(BuildContext context) {
    final pal = palette ?? SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.palette,
    this.subtitle,
    this.value,
    this.onTap,
    this.switchValue,
    this.onSwitchChanged,
    this.foregroundColor,
    this.disableSubtitleTextScaling = false,
    this.badge,
    this.showDivider = true,
  }) : assert(
         (switchValue == null) == (onSwitchChanged == null),
         'Switch value and callback must be supplied together.',
       );

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final Color? foregroundColor;
  final bool disableSubtitleTextScaling;
  final String? badge;
  final SettingsPalette palette;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final effectiveOnTap = onSwitchChanged == null
        ? onTap
        : () => onSwitchChanged!(!switchValue!);
    final titleColor = palette.title;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = foregroundColor ?? palette.accent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: effectiveOnTap,
            splashColor: palette.accent.withValues(alpha: 0.08),
            highlightColor: palette.accent.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: isDark ? 0.16 : 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: accentColor.withValues(alpha: isDark ? 0.28 : 0.14),
                        width: 0.8,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        color: accentColor,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: titleColor,
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 14.5,
                                  height: isUrduLocale(context) ? 1.55 : 1.25,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: HubColors.sagePrimary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  badge!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Urbanist',
                                    fontSize: 8.5,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          _OptionalNoTextScaling(
                            disabled: !disableSubtitleTextScaling,
                            child: Text(
                              subtitle!,
                              style: TextStyle(
                                color: palette.subtitle,
                                fontFamily: localizedFontFamily(context),
                                fontSize: 12,
                                height: isUrduLocale(context) ? 1.55 : 1.3,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (value != null) ...[
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: Text(
                        value!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.subtitle,
                          fontFamily: localizedFontFamily(context),
                          fontSize: 13,
                          height: isUrduLocale(context) ? 1.5 : 1.25,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  if (onSwitchChanged != null) ...[
                    const SizedBox(width: 10),
                    CupertinoSwitch(
                      value: switchValue!,
                      activeTrackColor: palette.accent,
                      onChanged: onSwitchChanged,
                    ),
                  ] else if (onTap != null) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: palette.subtitle.withValues(alpha: 0.35),
                      size: 20,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 0.7,
            indent: 62,
            endIndent: 14,
            color: palette.divider.withValues(alpha: isDark ? 0.35 : 0.6),
          ),
      ],
    );
  }
}

class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.icon,
    required this.title,
    required this.palette,
    this.leading,
    this.subtitle,
    this.value,
    this.supporting,
    this.trailing,
    this.onTap,
    this.switchValue,
    this.onSwitchChanged,
    this.foregroundColor,
    this.disableSubtitleTextScaling = false,
    this.badge,
  }) : assert(
         (switchValue == null) == (onSwitchChanged == null),
         'Switch value and callback must be supplied together.',
       );

  final IconData icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? supporting;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final Color? foregroundColor;
  final bool disableSubtitleTextScaling;
  final String? badge;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final effectiveOnTap = onSwitchChanged == null
        ? onTap
        : () => onSwitchChanged!(!switchValue!);
    final titleColor = palette.title;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = foregroundColor ?? palette.accent;

    final leadingWidget = leading ??
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Icon(
              icon,
              color: accentColor,
              size: 20,
            ),
          ),
        );

    Widget? effectiveTrailing;
    if (trailing != null) {
      effectiveTrailing = trailing;
    } else if (onSwitchChanged != null) {
      effectiveTrailing = CupertinoSwitch(
        value: switchValue!,
        activeTrackColor: palette.accent,
        onChanged: onSwitchChanged,
      );
    } else if (onTap != null) {
      effectiveTrailing = Icon(
        Icons.chevron_right_rounded,
        color: palette.subtitle.withValues(alpha: 0.35),
        size: 22,
      );
    }

    Widget cardWidget = Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: effectiveOnTap,
          borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
          splashColor: palette.accent.withValues(alpha: 0.08),
          highlightColor: palette.accent.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                leadingWidget,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: titleColor,
                                fontFamily: localizedFontFamily(context),
                                fontSize: 14.5,
                                height: isUrduLocale(context) ? 1.55 : 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: HubColors.sagePrimary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badge!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Urbanist',
                                  fontSize: 8.5,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        _OptionalNoTextScaling(
                          disabled: !disableSubtitleTextScaling,
                          child: Text(
                            subtitle!,
                            style: TextStyle(
                              color: palette.subtitle,
                              fontFamily: localizedFontFamily(context),
                              fontSize: 12.5,
                              height: isUrduLocale(context) ? 1.55 : 1.35,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                      if (supporting != null) ...[
                        const SizedBox(height: 8),
                        supporting!,
                      ],
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 13,
                        height: isUrduLocale(context) ? 1.5 : 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                if (effectiveTrailing != null) ...[
                  const SizedBox(width: 10),
                  effectiveTrailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (effectiveOnTap != null && onSwitchChanged == null) {
      return HubTouchFeedback(
        onTap: effectiveOnTap,
        borderRadius: BorderRadius.circular(16),
        child: cardWidget,
      );
    }

    return cardWidget;
  }
}

class _OptionalNoTextScaling extends StatelessWidget {
  const _OptionalNoTextScaling({required this.disabled, required this.child});

  final bool disabled;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      disabled ? child : MediaQuery.withNoTextScaling(child: child);
}

class SettingsPickerTile extends StatelessWidget {
  const SettingsPickerTile({
    super.key,
    required this.title,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.subtitle,
    this.supporting,
    this.subtitleFontFamily,
  });

  final String title;
  final String? subtitle;
  final Widget? supporting;
  final String? subtitleFontFamily;
  final bool selected;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: HubTouchFeedback(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        scaleFactor: 0.98,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? palette.selectedCard : palette.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? palette.accent.withValues(alpha: 0.35)
                  : Colors.transparent,
              width: 1.0,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? palette.selectedTitle
                            : palette.title,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 15,
                        height: isUrduLocale(context) ? 1.55 : 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? palette.selectedSubtitle
                              : palette.subtitle,
                          fontFamily:
                              subtitleFontFamily ?? localizedFontFamily(context),
                          fontSize: 14,
                          height: isUrduLocale(context) ? 1.55 : 1.2,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                    if (supporting != null) ...[
                      const SizedBox(height: 4),
                      supporting!,
                    ],
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: selected
                    ? Padding(
                        key: const ValueKey('selected-check'),
                        padding: const EdgeInsetsDirectional.only(start: 12),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: palette.selectedTitle,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            CupertinoIcons.check_mark,
                            size: 14,
                            color: palette.selectedCard,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('unselected-check')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
