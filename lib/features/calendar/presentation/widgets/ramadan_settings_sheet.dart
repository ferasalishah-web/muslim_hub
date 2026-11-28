import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

enum RamadanViewMode { list, grid, calendar }

void showRamadanSettingsSheet(BuildContext context) {
  HubBottomSheet.show<void>(
    context: context,
    title: context.loc.ramadanSettings,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Consumer(
        builder: (context, ref, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final viewModeIndex = ref.watch(
            appSettingsNotifierProvider.select((s) => s.ramadanViewMode),
          );
          final viewMode =
              RamadanViewMode.values[viewModeIndex.clamp(
                0,
                RamadanViewMode.values.length - 1,
              )];
          final hijriCorrection = ref.watch(
            appSettingsNotifierProvider.select((e) => e.hijriCorrection),
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HubCard(
                isElevated: true,
                padding: HubSpacing.cardPadding,
                onTap: () => showRamadanViewModeSheet(context),
                child: Row(
                  children: [
                    const Icon(
                      Icons.view_agenda_outlined,
                      color: HubColors.sagePrimary,
                    ),
                    const SizedBox(width: HubSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.loc.viewType,
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                          Text(
                            switch (viewMode) {
                              RamadanViewMode.list => context.loc.listView,
                              RamadanViewMode.grid => context.loc.gridView,
                              RamadanViewMode.calendar => context.loc.calendarView,
                            },
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 12.5,
                              color: HubColors.textSecondary(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: HubColors.textMuted(isDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HubSpacing.xs),
              HubCard(
                isElevated: true,
                padding: HubSpacing.cardPadding,
                onTap: () => showHijriCorrectionModalSheet(context),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: HubColors.goldAccent,
                    ),
                    const SizedBox(width: HubSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.loc.hijriCorrection,
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                          Text(
                            hijriCorrection.getLabel(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 12.5,
                              color: HubColors.textSecondary(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: HubColors.textMuted(isDark),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

void showRamadanViewModeSheet(BuildContext context) {
  HubBottomSheet.show<void>(
    context: context,
    title: context.loc.viewType,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Consumer(
        builder: (context, ref, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final viewModeIndex = ref.watch(
            appSettingsNotifierProvider.select((s) => s.ramadanViewMode),
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final mode in RamadanViewMode.values)
                HubSelectionCard(
                  title: switch (mode) {
                    RamadanViewMode.list => context.loc.listView,
                    RamadanViewMode.grid => context.loc.gridView,
                    RamadanViewMode.calendar => context.loc.calendarView,
                  },
                  isSelected: mode.index == viewModeIndex,
                  leading: Icon(
                    switch (mode) {
                      RamadanViewMode.list => Icons.view_list_rounded,
                      RamadanViewMode.grid => Icons.grid_view_rounded,
                      RamadanViewMode.calendar => Icons.calendar_month_rounded,
                    },
                    color: mode.index == viewModeIndex
                        ? HubColors.sagePrimary
                        : HubColors.textSecondary(isDark),
                  ),
                  onTap: () {
                    ref
                        .read(appSettingsNotifierProvider.notifier)
                        .setRamadanViewMode(mode.index);
                    Navigator.pop(context);
                  },
                ),
            ],
          );
        },
      ),
    ),
  );
}
