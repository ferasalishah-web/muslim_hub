import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_notification_sheet.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_times_card_widgets.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class PrayerTimesContent extends ConsumerWidget {
  const PrayerTimesContent({
    super.key,
    required this.location,
    required this.selectedDate,
    required this.palette,
    required this.selectedPrayer,
    required this.onSelectPrayer,
    required this.prayerKeys,
  });

  final UserLocation location;
  final DateTime selectedDate;
  final SettingsPalette palette;
  final Prayer? selectedPrayer;
  final ValueChanged<Prayer> onSelectPrayer;
  final Map<Prayer, GlobalKey> prayerKeys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final times = ref.watch(
      prayerTimesForDateProvider((location, selectedDate)),
    );
    final nextTimes = ref.watch(
      prayerTimesForDateProvider((
        location,
        selectedDate.add(const Duration(days: 1)),
      )),
    );
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final activePrayer = PrayerTimesLogic.isToday(selectedDate)
        ? PrayerTimesLogic.activePrayer(times, nextTimes)
        : null;
    final prayerItems =
        PrayerTimesLogic.prayerItems(context, times, nextTimes, selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(title: context.loc.prayerTimes, palette: palette),
        const SizedBox(height: 8),
        for (final (cardIdx, item) in prayerItems.indexed) ...[
          HubStaggeredEntrance(
            index: cardIdx,
            child: PrayerTimeCard(
              key: prayerKeys[item.prayer],
              item: item,
              active: selectedPrayer != null
                  ? item.prayer == selectedPrayer
                  : item.prayer == activePrayer,
              palette: palette,
              onTap: () => onSelectPrayer(item.prayer),
              onNotificationTap: item.notifKey == null
                  ? null
                  : () => showPrayerNotificationSheet(
                      context,
                      item.notifKey!,
                      item.name,
                    ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        SectionLabel(
          title: Localizations.localeOf(context).languageCode == 'ur'
              ? 'ممنوعہ اوقات'
              : 'Forbidden Times',
          palette: palette,
        ),
        const SizedBox(height: 8),
        ForbiddenTimesSection(
          times: times,
          format: settings.timeFormat,
          palette: palette,
          onTap: (item) => PrayerTimesLogic.showForbiddenDialog(context, item),
        ),
        const SizedBox(height: 16),
        SectionLabel(title: context.loc.suhoor, palette: palette),
        const SizedBox(height: 8),
        NightTimesSection(
          times: times,
          nextTimes: nextTimes,
          format: settings.timeFormat,
          palette: palette,
          context: context,
        ),
      ],
    );
  }
}
