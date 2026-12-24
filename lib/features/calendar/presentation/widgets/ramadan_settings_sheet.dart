import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

enum RamadanViewMode { list, grid, calendar }

void showRamadanSettingsSheet(BuildContext context) {
  HubBottomSheet.show<void>(
    context: context,
    title: context.loc.ramadanSettings,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Consumer(
        builder: (context, ref, child) {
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

          final viewModeLabel = switch (viewMode) {
            RamadanViewMode.list => context.loc.listView,
            RamadanViewMode.grid => context.loc.gridView,
            RamadanViewMode.calendar => context.loc.calendarView,
          };

          return HubSheetGroupCard(
            children: [
              HubSheetActionTile(
                icon: PhosphorIcons.squaresFour,
                title: context.loc.viewType,
                trailingValue: viewModeLabel,
                onTap: () => showRamadanViewModeSheet(context),
              ),
              HubSheetActionTile(
                icon: PhosphorIcons.calendarBlank,
                title: context.loc.hijriCorrection,
                trailingValue: hijriCorrection.getLabel(context),
                onTap: () => showHijriCorrectionModalSheet(context),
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
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Consumer(
        builder: (context, ref, child) {
          final viewModeIndex = ref.watch(
            appSettingsNotifierProvider.select((s) => s.ramadanViewMode),
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < RamadanViewMode.values.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                HubSheetOptionTile(
                  title: switch (RamadanViewMode.values[i]) {
                    RamadanViewMode.list => context.loc.listView,
                    RamadanViewMode.grid => context.loc.gridView,
                    RamadanViewMode.calendar => context.loc.calendarView,
                  },
                  selected: i == viewModeIndex,
                  onTap: () {
                    ref
                        .read(appSettingsNotifierProvider.notifier)
                        .setRamadanViewMode(i);
                    Navigator.pop(context);
                  },
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}
