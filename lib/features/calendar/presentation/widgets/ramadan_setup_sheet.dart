import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_settings_sheet.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Ramadan setup in one place.
///
/// Groups Suhoor/Iftar reminders, Ramadan calendar display settings, and Hijri
/// date correction into clean Warm Paper grouped cards using the unified
/// Muslim Hub sheet kit.
void showRamadanSetupSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  HubBottomSheet.show<void>(
    context: context,
    title: isUrdu ? 'رمضان کی تیاری' : 'Ramadan Setup',
    subtitle: isUrdu
        ? 'سحری، افطار اور کیلنڈر کی ترتیب'
        : 'Suhoor, Iftar, and calendar preferences',
    child: const _RamadanSetupBody(),
  );
}

class _RamadanSetupBody extends ConsumerWidget {
  const _RamadanSetupBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final appSettings = ref.watch(appSettingsNotifierProvider);

    final suhoorOn =
        settings.notificationSettings[PrayerNotifKey.suhoor] == true;
    final iftarOn = settings.notificationSettings[PrayerNotifKey.iftar] == true;

    final viewModeLabel = switch (appSettings.ramadanViewMode) {
      1 => context.loc.gridView,
      2 => context.loc.calendarView,
      _ => context.loc.listView,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HubSheetGroupCard(
            children: [
              HubSheetToggleTile(
                icon: PhosphorIcons.moonStars,
                title: isUrdu ? 'سحری کی یاددہانی' : 'Suhoor Reminder',
                subtitle: isUrdu
                    ? 'فجر سے پہلے آخری وقت پر اطلاع'
                    : 'Alert at the last moment before Fajr',
                value: suhoorOn,
                onChanged: (_) => ref
                    .read(prayerTimesSettingsNotifierProvider.notifier)
                    .toggleNotification(PrayerNotifKey.suhoor),
              ),
              HubSheetToggleTile(
                icon: PhosphorIcons.sunHorizon,
                title: isUrdu ? 'افطار کی یاددہانی' : 'Iftar Reminder',
                subtitle: isUrdu
                    ? 'مغرب کے وقت افطار کی اطلاع'
                    : 'Alert at Maghrib time',
                value: iftarOn,
                onChanged: (_) => ref
                    .read(prayerTimesSettingsNotifierProvider.notifier)
                    .toggleNotification(PrayerNotifKey.iftar),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HubSheetGroupCard(
            children: [
              HubSheetActionTile(
                icon: PhosphorIcons.calendarDots,
                title: context.loc.ramadanSettings,
                subtitle: isUrdu
                    ? 'رمضان کیلنڈر کا انداز منتخب کریں'
                    : 'Choose your calendar layout',
                trailingValue: viewModeLabel,
                onTap: () {
                  Navigator.pop(context);
                  showRamadanSettingsSheet(context);
                },
              ),
              HubSheetActionTile(
                icon: PhosphorIcons.calendarCheck,
                title: isUrdu ? 'رمضان کیلنڈر' : 'Ramadan Calendar',
                subtitle: isUrdu
                    ? 'پورے مہینے کے سحری و افطار اوقات'
                    : 'Suhoor and Iftar for the whole month',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(AppRoutes.ramadanCalendar);
                },
              ),
              HubSheetActionTile(
                icon: PhosphorIcons.calendarBlank,
                title: context.loc.hijriCorrection,
                subtitle: isUrdu
                    ? 'چاند کے مطابق ہجری تاریخ کی درستگی'
                    : 'Adjust Hijri date by moon sighting',
                trailingValue: appSettings.hijriCorrection.getLabel(context),
                onTap: () {
                  Navigator.pop(context);
                  showHijriCorrectionModalSheet(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
