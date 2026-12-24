import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/app_shell/application/app_shell_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Modern solid opaque bottom navigation bar with Phosphor Icons.
class HubBottomNavBar extends StatelessWidget {
  const HubBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final navItems = [
      _NavDestination(
        icon: PhosphorIcons.house,
        selectedIcon: PhosphorIcons.houseFill,
        label: isUrdu ? 'ہوم' : 'Home',
      ),
      _NavDestination(
        icon: PhosphorIcons.bookOpenText,
        selectedIcon: PhosphorIcons.bookOpenTextFill,
        label: isUrdu ? 'قرآن' : 'Quran',
      ),
      _NavDestination(
        icon: PhosphorIcons.checkCircle,
        selectedIcon: PhosphorIcons.checkCircleFill,
        label: isUrdu ? 'اعمال' : 'Amal',
      ),
      _NavDestination(
        icon: PhosphorIcons.gearSix,
        selectedIcon: PhosphorIcons.gearSixFill,
        label: isUrdu ? 'ترتیبات' : 'Settings',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        border: Border(
          top: BorderSide(
            color: HubColors.border(isDark),
            width: 0.8,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotWidth = constraints.maxWidth / navItems.length;
              const pillWidth = 56.0;
              final pillStart =
                  (currentIndex.clamp(0, navItems.length - 1) * slotWidth) +
                  ((slotWidth - pillWidth) / 2);
              final activeColor = HubColors.accentText(isDark);

              return Stack(
                children: [
                  AnimatedPositionedDirectional(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    start: pillStart,
                    top: 8,
                    width: pillWidth,
                    height: 32,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: activeColor.withValues(
                          alpha: isDark ? 0.16 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (int i = 0; i < navItems.length; i++)
                        Expanded(
                          child: _NavItem(
                            destination: navItems[i],
                            isSelected: currentIndex == i,
                            isDark: isDark,
                            onTap: () {
                              if (currentIndex != i) {
                                AppShellLogics.onTabSwitch();
                                onDestinationSelected(i);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
        );
  }
}

class _NavDestination {
  final PhosphorIconData icon;
  final PhosphorIconData selectedIcon;
  final String label;

  const _NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = HubColors.accentText(isDark);
    final inactiveColor = HubColors.textMuted(isDark);
    final isUrdu = isUrduLocale(context);

    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 32,
            child: Center(
              child: AnimatedScale(
                scale: isSelected ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: PhosphorIcon(
                    isSelected ? destination.selectedIcon : destination.icon,
                    key: ValueKey<bool>(isSelected),
                    size: 24,
                    color: isSelected ? activeColor : inactiveColor,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: localizedFontFamily(context),
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? activeColor : inactiveColor,
              height: isUrdu ? 1.4 : 1.2,
              letterSpacing: isUrdu ? 0 : -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

