import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Unified adaptive bottom action bar for Hijri Calendar:
/// `Jump to Date` (secondary Warm Parchment pill) + `Ramadan` (primary Obsidian/Gold pill).
class HijriActionBar extends StatelessWidget {
  const HijriActionBar({
    super.key,
    required this.selectedGregorian,
    required this.onJumpToDate,
  });

  final DateTime selectedGregorian;
  final ValueChanged<DateTime> onJumpToDate;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedGregorian,
      firstDate: DateTime(1938, 1, 1),
      lastDate: DateTime(2076, 12, 31),
    );
    if (picked != null) {
      onJumpToDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = isUrduLocale(context);
    return Row(
      children: [
        Expanded(
          child: HubSheetSecondaryButton(
            icon: HubIcons.calendar,
            label: isUrdu ? 'تاریخ منتخب کریں' : 'Jump to Date',
            onTap: () => _pickDate(context),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: HubSheetPrimaryButton(
            icon: HubIcons.ramadan,
            label: isUrdu ? 'رمضان کیلنڈر' : 'Ramadan',
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.ramadanCalendar,
            ),
          ),
        ),
      ],
    );
  }
}

