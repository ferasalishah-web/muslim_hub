import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

/// Unified Global App Bar for Muslim Hub.
/// Strict adherence to reference UI (Language / Sub-page specification):
/// - Back arrow (Icons.arrow_back_rounded, size 24, leadingWidth 56)
/// - Left-aligned title (centerTitle: false, titleSpacing: 0)
/// - Typography: Outfit (or Jameel Noori Nastaleeq for Urdu), size 19, bold FontWeight.w700
/// - Seamless background matching scaffold with zero harsh divider line
class HubAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HubAppBar({
    super.key,
    required this.title,
    this.palette,
    this.subtitle,
    this.titleWidget,
    this.showBackButton,
    this.onBack,
    this.actions,
    this.bottom,
    this.showBottomDivider = false,
  });

  final String title;
  final SettingsPalette? palette;
  final String? subtitle;
  final Widget? titleWidget;
  final bool? showBackButton;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showBottomDivider;

  @override
  Size get preferredSize => Size.fromHeight(
        (subtitle != null ? 72 : 58) + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final pal = palette ?? SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final bottomHeight = bottom?.preferredSize.height ?? 0;

    final bgBrightness = ThemeData.estimateBrightnessForColor(pal.background);
    final isBgDark = bgBrightness == Brightness.dark;
    final titleColor = palette != null ? pal.title : HubColors.textPrimary(isDark);
    final subtitleColor =
        palette != null ? pal.subtitle : HubColors.textSecondary(isDark);

    final canPop = Navigator.canPop(context);
    final effectiveShowBack = showBackButton ?? canPop;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: pal.background,
      foregroundColor: titleColor,
      iconTheme: IconThemeData(color: titleColor),
      actionsIconTheme: IconThemeData(color: titleColor),
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: isBgDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: pal.background,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: pal.background,
            ),
      toolbarHeight: subtitle != null ? 72 : 58,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: effectiveShowBack ? 56 : null,
      leading: effectiveShowBack
          ? IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: Icon(
                Icons.arrow_back_rounded,
                size: 24,
                color: titleColor,
              ),
            )
          : null,
      titleSpacing: effectiveShowBack ? 0 : HubSpacing.lg,
      centerTitle: false,
      title: titleWidget ??
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  title,
                  maxLines: 1,
                  style: TextStyle(
                    color: titleColor,
                    fontFamily: localizedFontFamily(context),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.5 : 1.2,
                    letterSpacing: isUrdu ? 0 : -0.2,
                  ),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 1),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subtitleColor,
                    fontFamily: localizedFontFamily(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: isUrdu ? 1.55 : 1.25,
                  ),
                ),
              ],
            ],
          ),
      actions: actions != null
          ? [
              ...actions!,
              const SizedBox(width: HubSpacing.xs),
            ]
          : null,
      bottom: showBottomDivider
          ? PreferredSize(
              preferredSize: Size.fromHeight(1 + bottomHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Divider(height: 1, color: pal.divider),
                  ?bottom,
                ],
              ),
            )
          : bottom,
    );
  }
}

typedef MuslimHubAppBar = HubAppBar;
