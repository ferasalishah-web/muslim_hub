import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/prayer_times/application/monthly_timetable_logic.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

/// Horizontal prayer tabs row reusing the canonical [HubSegmentedTabBar].
class MonthlyPrayerFilterBar extends StatelessWidget {
  final Prayer? selectedPrayer;
  final ValueChanged<Prayer?> onSelectPrayer;
  final bool isDark;
  final bool isUrdu;
  final SettingsPalette palette;

  const MonthlyPrayerFilterBar({
    super.key,
    required this.selectedPrayer,
    required this.onSelectPrayer,
    required this.isDark,
    required this.isUrdu,
    required this.palette,
  });

  static const List<Prayer?> filterPillOptions = [
    Prayer.fajr,
    Prayer.sunrise,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
    null, // All prayers
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = filterPillOptions.indexOf(selectedPrayer);

    final tabItems = filterPillOptions
        .map(
          (prayerOption) => HubTabItem(
            label: MonthlyTimetableLogic.getPrayerName(prayerOption, isUrdu),
            icon: MonthlyTimetableLogic.getPrayerIcon(prayerOption),
          ),
        )
        .toList(growable: false);

    return HubSegmentedTabBar(
      richItems: tabItems,
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      isScrollable: true,
      margin: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.xxxs,
        HubSpacing.lg,
        HubSpacing.sm,
      ),
      onTabSelected: (index) => onSelectPrayer(filterPillOptions[index]),
    );
  }
}
