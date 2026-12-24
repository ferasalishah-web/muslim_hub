import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_dialog.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/services/in_app_update_service.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_setup_sheet.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_reading_preferences_sheet.dart';
import 'package:muslim_hub/features/home/application/day_light_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_notification_sheet.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker_sheets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Debug-only A-to-Z QA Workbench for visually testing every sheet, dialog,
/// toast, snackbar, and seasonal Home event (Friday, Ramadan, Eid) in 1 tap.
///
/// Hard-locked out in `kReleaseMode` both here and in `AppRoutes`.
class DeveloperPanelScreen extends ConsumerWidget {
  const DeveloperPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kReleaseMode) return const SizedBox.shrink();

    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final previews = ref.watch(appSettingsNotifierProvider).eventPreviews;
    final ramadanOverride = ref.watch(ramadanPreviewOverrideProvider);

    Future<void> setPreview(HomeEvent event, bool enabled) async {
      if (enabled) await ref.read(homeEventDialogTrackerProvider).reset(event);
      ref
          .read(appSettingsNotifierProvider.notifier)
          .setEventPreview(event, enabled);
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: 'Developer QA',
        subtitle: 'Debug-only A-to-Z sheets, dialogs, toasts & events',
        palette: palette,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // 1. SEASONAL HOME EVENTS (Friday · Ramadan · Eid)
          const HubSectionHeader(
            title: 'Seasonal Home Events',
            padding: EdgeInsets.only(left: 4, bottom: HubSpacing.sectionHeaderGap),
          ),
          for (final (event, icon, title, desc) in const [
            (
              HomeEvent.friday,
              HubIcons.kaaba,
              'Friday (Jumu\'ah Mubarak)',
              'Shows Surah Al-Kahf banner & Jumu\'ah dialog on Home',
            ),
            (
              HomeEvent.ramadan,
              HubIcons.ramadan,
              'Ramadan Mubarak',
              'Shows Ramadan banner, countdown & dialog on Home',
            ),
            (
              HomeEvent.eid,
              HubIcons.namesOfAllah,
              'Eid Mubarak',
              'Shows Eid al-Fitr / al-Adha banner & dialog on Home',
            ),
          ]) ...[
            SettingsCard(
              key: Key('event-preview-${event.name}'),
              icon: icon,
              title: title,
              subtitle: desc,
              palette: palette,
              switchValue: previews.contains(event),
              onSwitchChanged: (enabled) => setPreview(event, enabled),
            ),
            const SizedBox(height: 8),
          ],
          SettingsCard(
            icon: HubIcons.namesOfAllah,
            title: 'Preview Eid al-Fitr Page',
            subtitle: 'Open Eid al-Fitr Takbeerat & Sunnah sub-page',
            palette: palette,
            onTap: () => showEidCelebrationSheet(context, kind: EidKind.fitr),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.namesOfAllah,
            title: 'Preview Eid al-Adha Page',
            subtitle: 'Open Eid al-Adha Takbeerat & Qurbani sub-page',
            palette: palette,
            onTap: () => showEidCelebrationSheet(context, kind: EidKind.adha),
          ),
          const SizedBox(height: 8),
          const HubSectionHeader(
            title: 'Ramadan Card Live Preview (Home)',
            padding: EdgeInsets.only(
              left: 4,
              top: 8,
              bottom: HubSpacing.sectionHeaderGap,
            ),
          ),
          for (final (mode, title, desc) in const [
            (
              RamadanPreviewOverride.auto,
              'Auto (Real Hijri Date)',
              'Normal production behavior based on current Hijri date',
            ),
            (
              RamadanPreviewOverride.upcoming,
              'Upcoming Countdown Card',
              'Force-show Ramadan countdown (Days · Hr · Min) on Home',
            ),
            (
              RamadanPreviewOverride.duringRamadan,
              'During Ramadan (Day 12 of 30)',
              'Live Iftar/Suhoor countdown, 30-day progress & Fast toggle',
            ),
            (
              RamadanPreviewOverride.lastTenNights,
              'Last 10 Nights (Day 27 of 30)',
              'Elevated Laylatul Qadr golden glow & live companion card',
            ),
          ]) ...[
            SettingsCard(
              key: Key('ramadan-preview-${mode.name}'),
              icon: HubIcons.ramadan,
              title: title,
              subtitle: desc,
              palette: palette,
              switchValue: ramadanOverride == mode,
              onSwitchChanged: (enabled) {
                ref
                    .read(ramadanPreviewOverrideProvider.notifier)
                    .setOverride(enabled ? mode : RamadanPreviewOverride.auto);
                showHubToast(
                  context,
                  enabled
                      ? 'Home Ramadan card → $title'
                      : 'Home Ramadan card → Auto',
                );
              },
            ),
            const SizedBox(height: 8),
          ],
          SettingsCard(
            icon: HubIcons.reset,
            title: 'Reset All Event Previews',
            subtitle: 'Clear all active seasonal toggles & seen flags',
            palette: palette,
            onTap: () async {
              for (final e in HomeEvent.values) {
                await ref.read(homeEventDialogTrackerProvider).reset(e);
                ref
                    .read(appSettingsNotifierProvider.notifier)
                    .setEventPreview(e, false);
              }
              ref
                  .read(ramadanPreviewOverrideProvider.notifier)
                  .setOverride(RamadanPreviewOverride.auto);
              if (context.mounted) {
                showHubToast(context, 'All event previews reset');
              }
            },
          ),

          const SizedBox(height: HubSpacing.sectionGap),

          // 2. ALL BOTTOM SHEETS (A-Z)
          const HubSectionHeader(
            title: 'Bottom Sheets (A–Z)',
            padding: EdgeInsets.only(left: 4, bottom: HubSpacing.sectionHeaderGap),
          ),
          SettingsCard(
            icon: HubIcons.notifications,
            title: 'Battery Optimization Guide Sheet',
            subtitle: 'Background Adhan reliability checklist',
            palette: palette,
            onTap: () => showBatteryOptimizationGuideSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.calculationMethod,
            title: 'Calculation Method Sheet',
            subtitle: 'Prayer time calculation authorities',
            palette: palette,
            onTap: () => showCalculationMethodSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.clearCache,
            title: 'Clear Cache Sheet',
            subtitle: 'Audio cache confirmation sheet',
            palette: palette,
            onTap: () => showClearCacheSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.credits,
            title: 'Credits & Attribution Sheet',
            subtitle: 'Team Sazen (Rafeeq) & open-source fonts',
            palette: palette,
            onTap: () => showCreditsSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.duas,
            title: 'Dua Reading Preferences Sheet',
            subtitle: 'Dua Arabic size, transliteration & translation mode',
            palette: palette,
            onTap: () => showDuaReadingPreferencesSheet(context, isDark),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.calendar,
            title: 'Hijri Correction Sheet',
            subtitle: 'Moon sighting offset (-2 to +2 days)',
            palette: palette,
            onTap: () => showHijriCorrectionSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.kaaba,
            title: 'Juristic Method (Asr) Sheet',
            subtitle: 'Hanafi vs Shafi\'i / Standard Asr',
            palette: palette,
            onTap: () => showJuristicMethodSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.language,
            title: 'Language Picker Sheet',
            subtitle: 'English & Pure Urdu switcher',
            palette: palette,
            onTap: () => showLanguageSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.notifications,
            title: 'Prayer Notification Sheet (Fajr)',
            subtitle: 'Unified Adhan sound, timing & alert sheet',
            palette: palette,
            onTap: () => showPrayerNotificationSheet(
              context,
              PrayerNotifKey.fajr,
              'Fajr',
            ),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.ramadan,
            title: 'Ramadan Setup Sheet',
            subtitle: 'Suhoor, Iftar & Ramadan calendar preferences',
            palette: palette,
            onTap: () => showRamadanSetupSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.theme,
            title: 'Theme Picker Sheet',
            subtitle: 'System, Light & Dark Obsidian switcher',
            palette: palette,
            onTap: () => showThemeSheet(context),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.timings,
            title: 'Time Format Sheet',
            subtitle: '12-Hour vs 24-Hour clock format',
            palette: palette,
            onTap: () => showTimeFormatSheet(context),
          ),

          const SizedBox(height: HubSpacing.sectionGap),

          // 3. DIALOGS, TOASTS & SNACKBARS
          const HubSectionHeader(
            title: 'Dialogs, Toasts & Snackbars',
            padding: EdgeInsets.only(left: 4, bottom: HubSpacing.sectionHeaderGap),
          ),
          SettingsCard(
            icon: PhosphorIcons.checkCircle,
            title: 'Toast · Success',
            subtitle: 'Preview top success toast notification',
            palette: palette,
            onTap: () => showHubToast(
              context,
              'Prayer schedule updated successfully',
              type: HubToastType.success,
            ),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.version,
            title: 'Toast · Info',
            subtitle: 'Preview neutral info toast notification',
            palette: palette,
            onTap: () => showHubToast(
              context,
              'Location synced to Peshawar',
              type: HubToastType.info,
            ),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: PhosphorIcons.warningCircle,
            title: 'Toast · Warning',
            subtitle: 'Preview amber warning toast notification',
            palette: palette,
            onTap: () => showHubToast(
              context,
              'Enable exact alarms for timely Adhan',
              type: HubToastType.warning,
            ),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: PhosphorIcons.xCircle,
            title: 'Toast · Error',
            subtitle: 'Preview error toast notification',
            palette: palette,
            onTap: () => showHubToast(
              context,
              'No internet connection available',
              type: HubToastType.error,
            ),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: PhosphorIcons.chatCenteredText,
            title: 'HubDialog Preview',
            subtitle: 'Test unified slide-up confirmation dialog',
            palette: palette,
            onTap: () => HubDialog.show(
              context: context,
              title: 'Sample Confirmation',
              content: const Text(
                'This previews Muslim Hub\'s unified bottom-sheet confirmation dialog in Light and Dark mode.',
                textAlign: TextAlign.center,
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HubDesignTokens.primaryButtonBg(
                      Theme.of(context).brightness == Brightness.dark,
                    ),
                    foregroundColor: HubDesignTokens.primaryButtonFg(
                      Theme.of(context).brightness == Brightness.dark,
                    ),
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            icon: HubIcons.download,
            title: 'In-App Update Downloaded Banner',
            subtitle: 'Show the update downloaded luxury snackbar',
            palette: palette,
            onTap: () => InAppUpdateService.instance
                .showUpdateDownloadedSnackBar(context),
          ),

          const SizedBox(height: HubSpacing.sectionGap),

          // 4. DIAGNOSTICS & STORAGE
          const HubSectionHeader(
            title: 'Storage & Diagnostics',
            padding: EdgeInsets.only(left: 4, bottom: HubSpacing.sectionHeaderGap),
          ),
          SettingsCard(
            icon: PhosphorIcons.database,
            title: 'Shared Preferences Inspector',
            subtitle: 'View and manage local persistence keys',
            palette: palette,
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.developerSharedPrefs),
          ),
        ],
      ),
    );
  }
}
