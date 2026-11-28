import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

void showTimeFormatScreen(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: AnalyticsScreenNames.timeFormat),
      builder: (context) => const TimeFormatScreen(),
    ),
  );
}

class TimeFormatScreen extends ConsumerWidget {
  const TimeFormatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(prayerTimesSettingsNotifierProvider).timeFormat;
    return SettingsPickerScaffold(
      title: context.loc.timeFormat,
      itemCount: TimeFormatOption.values.length,
      itemBuilder: (context, index, palette) {
        final format = TimeFormatOption.values[index];
        return SettingsPickerTile(
          title: format.getLabel(context),
          selected: format == current,
          palette: palette,
          onTap: () => ref
              .read(prayerTimesSettingsNotifierProvider.notifier)
              .setTimeFormat(format),
        );
      },
    );
  }
}

