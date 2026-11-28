import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/notification_sound_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/adhan_status_hero_card.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_notification_shared_cards.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

export 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_notification_shared_cards.dart'
    show NotificationRow;

PrayerNotifKey _notifKeyForPrayer(Prayer prayer) {
  return switch (prayer) {
    Prayer.fajr => PrayerNotifKey.fajr,
    Prayer.sunrise => PrayerNotifKey.sunrise,
    Prayer.dhuhr => PrayerNotifKey.dhuhr,
    Prayer.asr => PrayerNotifKey.asr,
    Prayer.maghrib => PrayerNotifKey.maghrib,
    Prayer.isha => PrayerNotifKey.isha,
    Prayer.none => PrayerNotifKey.fajr,
  };
}

class PrayerNotificationSettingsScreen extends ConsumerWidget {
  const PrayerNotificationSettingsScreen({super.key});

  static const _keys = [
    PrayerNotifKey.suhoor,
    PrayerNotifKey.fajr,
    PrayerNotifKey.sunrise,
    PrayerNotifKey.dhuhr,
    PrayerNotifKey.asr,
    PrayerNotifKey.iftar,
    PrayerNotifKey.maghrib,
    PrayerNotifKey.isha,
    PrayerNotifKey.eid,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = SettingsPalette.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final labels = notificationLabels(context);
    final enabledCount = _keys
        .where((key) => settings.notificationSettings[key] == true)
        .length;
    final allEnabled = enabledCount == _keys.length;

    final snapshot = ref.watch(homePrayerSnapshotProvider);
    final nextKey = snapshot != null
        ? _notifKeyForPrayer(snapshot.nextPrayer)
        : PrayerNotifKey.fajr;
    final nextName = snapshot != null
        ? HomeLogics.getPrayerDisplayName(
            snapshot.nextPrayer,
            isFriday: DateTime.now().weekday == DateTime.friday,
          )
        : labels[nextKey]!;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(title: context.loc.notification, palette: palette),
      body: ListView(
        physics: kHubScrollPhysics,
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          quranPlayerAwareBottomPadding(context, playerVisible: playerVisible),
        ),
        children: [
          HubStaggeredEntrance(
            index: 0,
            child: AdhanStatusHeroCard(
              palette: palette,
              isUrdu: isUrdu,
            ),
          ),
          const SizedBox(height: 12),
          HubStaggeredEntrance(
            index: 1,
            child: SettingsCard(
              icon: Icons.notifications_active_outlined,
              title: context.loc.notificationEnabled,
              subtitle: context.loc.notificationPermissionDescription,
              palette: palette,
              switchValue: allEnabled,
              onSwitchChanged: (value) async {
                final ok = await ref
                    .read(prayerTimesSettingsNotifierProvider.notifier)
                    .setAllNotificationsEnabled(value, keys: _keys);
                if (!ok && context.mounted) {
                  showHubToast(
                    context,
                    isUrdu
                        ? 'براہ کرم نوٹیفکیشن کی اجازت دیں۔'
                        : 'Please allow notification permission in Settings.',
                    type: HubToastType.info,
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          HubStaggeredEntrance(
            index: 2,
            child: SettingsCard(
              icon: Icons.schedule_outlined,
              title: notificationTimingTitle(context),
              subtitle: settings.notificationTiming.getLabel(context),
              palette: palette,
              onTap: () => showNotificationTimingScreen(context),
            ),
          ),
          const SizedBox(height: 16),
          HubStaggeredEntrance(
            index: 3,
            child: PrayerNotificationSectionHeader(
              title: context.loc.prayerAndFastingReminders,
              palette: palette,
              badgeLabel: isUrdu
                  ? '$enabledCount/${_keys.length} فعال'
                  : '$enabledCount/${_keys.length} Active',
              badgeType: enabledCount > 0
                  ? HubBadgeType.success
                  : HubBadgeType.neutral,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _keys.length; i++)
            HubStaggeredEntrance(
              index: (4 + i).clamp(0, 7),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: NotificationRow(
                  key: ValueKey(_keys[i]),
                  title: labels[_keys[i]]!,
                  subtitle: settings.notificationSettings[_keys[i]] == true
                      ? settings
                            .getSound(_keys[i])
                            .getSummaryLabel(
                              context,
                              settings.getVolumeType(_keys[i]),
                            )
                      : context.loc.soundSilent,
                  palette: palette,
                  enabled: settings.notificationSettings[_keys[i]] == true,
                  onToggle: () async {
                    final ok = await ref
                        .read(prayerTimesSettingsNotifierProvider.notifier)
                        .toggleNotification(_keys[i]);
                    if (!ok && context.mounted) {
                      showHubToast(
                        context,
                        isUrdu
                            ? 'براہ کرم نوٹیفکیشن کی اجازت دیں۔'
                            : 'Please allow notification permission in Settings.',
                        type: HubToastType.info,
                      );
                    }
                  },
                  onTap: () => showPrayerNotificationEditorScreen(
                    context,
                    _keys[i],
                    labels[_keys[i]]!,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          PrayerNotificationSectionHeader(
            title: isUrdu ? 'جانچ اور حفاظتی نظام' : 'Diagnostics & Live Tools',
            palette: palette,
          ),
          const SizedBox(height: 8),
          PrayerTestAdhanCountdownCard(
            prayerKey: nextKey,
            prayerName: nextName,
            palette: palette,
            isUrdu: isUrdu,
          ),
          const SizedBox(height: 8),
          PrayerBackgroundReliabilityCard(palette: palette, isUrdu: isUrdu),
          const SizedBox(height: 8),
          PrayerLiveTrackerCard(palette: palette, isUrdu: isUrdu),
        ],
      ),
    );
  }
}

Map<PrayerNotifKey, String> notificationLabels(BuildContext context) => {
  PrayerNotifKey.suhoor: context.loc.suhoor,
  PrayerNotifKey.fajr: context.loc.prayerFajr,
  PrayerNotifKey.sunrise: context.loc.prayerSunrise,
  PrayerNotifKey.dhuhr: context.loc.prayerDhuhr,
  PrayerNotifKey.asr: context.loc.prayerAsr,
  PrayerNotifKey.iftar: context.loc.iftar,
  PrayerNotifKey.maghrib: context.loc.prayerMaghrib,
  PrayerNotifKey.isha: context.loc.prayerIsha,
  PrayerNotifKey.eid: context.loc.eidPrayer,
};

void showPrayerNotificationEditorScreen(
  BuildContext context,
  PrayerNotifKey key,
  String prayerName,
) {
  Navigator.of(context).push(
    HubPageRoute<void>(
      settings: const RouteSettings(
        name: AnalyticsScreenNames.prayerNotificationEditor,
      ),
      builder: (context) => PrayerNotificationEditorScreen(
        prayerKey: key,
        prayerName: prayerName,
      ),
    ),
  );
}

class PrayerNotificationEditorScreen extends ConsumerWidget {
  const PrayerNotificationEditorScreen({
    super.key,
    required this.prayerKey,
    required this.prayerName,
  });

  final PrayerNotifKey prayerKey;
  final String prayerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = SettingsPalette.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final enabled = settings.notificationSettings[prayerKey] == true;
    final currentSound = settings.getSound(prayerKey);
    final currentVolumeType = settings.getVolumeType(prayerKey);
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(title: prayerName, palette: palette),
      body: ListView(
        physics: kHubScrollPhysics,
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          quranPlayerAwareBottomPadding(context, playerVisible: playerVisible),
        ),
        children: [
          HubStaggeredEntrance(
            index: 0,
            child: SettingsCard(
              icon: Icons.notifications_active_outlined,
              title: context.loc.notificationEnabled,
              subtitle: enabled
                  ? context.loc.notificationEnabledOn
                  : context.loc.notificationEnabledOff,
              palette: palette,
              switchValue: enabled,
              onSwitchChanged: (_) async {
                final ok = await ref
                    .read(prayerTimesSettingsNotifierProvider.notifier)
                    .toggleNotification(prayerKey);
                if (!ok && context.mounted) {
                  showHubToast(
                    context,
                    isUrdu
                        ? 'براہ کرم نوٹیفکیشن کی اجازت دیں۔'
                        : 'Please allow notification permission in Settings.',
                    type: HubToastType.info,
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          HubStaggeredEntrance(
            index: 1,
            child: SettingsCard(
              icon: Icons.volume_up_outlined,
              title: soundTitle(context),
              subtitle: currentSound.getSummaryLabel(
                context,
                currentVolumeType,
              ),
              palette: palette,
              onTap: () => showNotificationSoundOptionsScreen(
                context,
                prayerKey,
                prayerName: prayerName,
              ),
            ),
          ),
          const SizedBox(height: 8),
          HubStaggeredEntrance(
            index: 2,
            child: SettingsCard(
              icon: Icons.schedule_outlined,
              title: notificationTimingTitle(context),
              subtitle: settings.notificationTiming.getLabel(context),
              palette: palette,
              onTap: () => showNotificationTimingScreen(context),
            ),
          ),
          if (enabled && currentSound != NotificationSound.silent) ...[
            const SizedBox(height: 12),
            HubStaggeredEntrance(
              index: 3,
              child: PrayerTestAdhanCountdownCard(
                prayerKey: prayerKey,
                prayerName: prayerName,
                palette: palette,
                isUrdu: isUrdu,
                requireEnabled: true,
              ),
            ),
          ],
          const SizedBox(height: 8),
          HubStaggeredEntrance(
            index: 4,
            child: PrayerBackgroundReliabilityCard(
              palette: palette,
              isUrdu: isUrdu,
            ),
          ),
          const SizedBox(height: 8),
          HubStaggeredEntrance(
            index: 5,
            child: PrayerLiveTrackerCard(palette: palette, isUrdu: isUrdu),
          ),
        ],
      ),
    );
  }
}

void showNotificationSoundOptionsScreen(
  BuildContext context,
  PrayerNotifKey key, {
  String? prayerName,
}) {
  showNotificationSoundScreen(
    context,
    key,
    prayerName ?? key.name,
  );
}

void showNotificationTimingScreen(BuildContext context) {
  Navigator.of(context).push(
    HubPageRoute<void>(
      settings: const RouteSettings(
        name: AnalyticsScreenNames.notificationTiming,
      ),
      builder: (context) => const NotificationTimingScreen(),
    ),
  );
}

class NotificationTimingScreen extends ConsumerWidget {
  const NotificationTimingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref
        .watch(prayerTimesSettingsNotifierProvider)
        .notificationTiming;
    final palette = SettingsPalette.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return SettingsPickerScaffold(
      title: notificationTimingTitle(context),
      header: HubCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: palette.accent,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isUrdu
                    ? 'اذان ہمیشہ عین نماز کے وقت پر ہی بجے گی۔ اگر آپ ۵، ۱۰ یا ۱۵ منٹ منتخب کریں تو وضو کی تیاری کیلئے اضافی یاددہانی بھی پہلے ملے گی۔'
                    : 'Exact Adhan always rings on time (:00). Choosing an earlier option adds an extra quiet Wudu preparation alert before each daily prayer.',
                style: TextStyle(
                  color: palette.subtitle,
                  fontFamily: localizedFontFamily(context),
                  fontSize: 12.5,
                  height: isUrdu ? 1.55 : 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
      itemCount: NotificationTiming.values.length,
      itemBuilder: (context, index, palette) {
        final timing = NotificationTiming.values[index];
        return SettingsPickerTile(
          title: timing.getLabel(context),
          selected: timing == current,
          palette: palette,
          onTap: () => ref
              .read(prayerTimesSettingsNotifierProvider.notifier)
              .setNotificationTiming(timing),
        );
      },
    );
  }
}

String soundTitle(BuildContext context) {
  return Localizations.localeOf(context).languageCode == 'ur'
      ? 'آواز'
      : 'Sound';
}

String notificationTimingTitle(BuildContext context) {
  return Localizations.localeOf(context).languageCode == 'ur'
      ? 'اطلاع کا وقت'
      : 'Notification Time';
}
