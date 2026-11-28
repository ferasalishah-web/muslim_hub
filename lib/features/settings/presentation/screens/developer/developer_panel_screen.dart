import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/services/in_app_update_service.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';

/// Debug-only tools for testing app states that are hard to reach naturally.
class DeveloperPanelScreen extends ConsumerWidget {
  const DeveloperPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = SettingsPalette.of(context);
    final previews = ref.watch(appSettingsNotifierProvider).eventPreviews;

    // Turning a preview on clears its "seen" mark, so home shows the dialog
    // again even if it was closed before.
    Future<void> setPreview(HomeEvent event, bool enabled) async {
      if (enabled) await ref.read(homeEventDialogTrackerProvider).reset(event);
      ref
          .read(appSettingsNotifierProvider.notifier)
          .setEventPreview(event, enabled);
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(title: 'Developer Panel', palette: palette),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SettingsCard(
            icon: Icons.bug_report_outlined,
            title: 'Test Update Notification',
            subtitle: 'Show the update downloaded luxury banner',
            palette: palette,
            onTap: () => InAppUpdateService.instance.showUpdateDownloadedSnackBar(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: Icons.data_object_rounded,
            title: 'Shared Preferences',
            subtitle: 'View and manage local keys',
            palette: palette,
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.developerSharedPrefs),
          ),
          const SizedBox(height: 8),
          for (final (event, icon, title) in const [
            (HomeEvent.friday, Icons.mosque_outlined, 'Friday'),
            (HomeEvent.ramadan, Icons.nightlight_outlined, 'Ramadan'),
            (HomeEvent.eid, Icons.celebration_outlined, 'Eid'),
          ]) ...[
            SettingsCard(
              key: Key('event-preview-${event.name}'),
              icon: icon,
              title: 'Preview $title Dialog',
              subtitle: 'Show the $title dialog on home as if it were today',
              palette: palette,
              switchValue: previews.contains(event),
              onSwitchChanged: (enabled) => setPreview(event, enabled),
            ),
            if (event != HomeEvent.eid) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
