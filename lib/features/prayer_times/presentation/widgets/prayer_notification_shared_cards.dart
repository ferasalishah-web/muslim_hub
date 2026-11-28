import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified section header combining a readable title with an optional [HubBadge] status count.
class PrayerNotificationSectionHeader extends StatelessWidget {
  const PrayerNotificationSectionHeader({
    super.key,
    required this.title,
    required this.palette,
    this.badgeLabel,
    this.badgeType = HubBadgeType.success,
  });

  final String title;
  final SettingsPalette palette;
  final String? badgeLabel;
  final HubBadgeType badgeType;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: palette.title,
              fontFamily: localizedFontFamily(context),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (badgeLabel != null)
          HubBadge(
            label: badgeLabel!,
            type: badgeType,
            fontSize: 10.5,
          ),
      ],
    );
  }
}

/// Reusable prayer notification row built directly atop [SettingsCard] so icon
/// containers, surface contrast, and press feedback match the Settings design system.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.title,
    required this.palette,
    required this.enabled,
    required this.onToggle,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final SettingsPalette palette;
  final bool enabled;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      icon: enabled
          ? Icons.notifications_active_rounded
          : Icons.notifications_none_outlined,
      title: title,
      subtitle: subtitle,
      palette: palette,
      foregroundColor: enabled ? palette.accent : palette.subtitle,
      onTap: onTap,
      trailing: CupertinoSwitch(
        value: enabled,
        activeTrackColor: palette.accent,
        onChanged: (_) => onToggle(),
      ),
    );
  }
}

/// Shared background Adhan safeguard card powered by [SettingsCard] & [HubBadge].
class PrayerBackgroundReliabilityCard extends ConsumerWidget {
  const PrayerBackgroundReliabilityCard({
    super.key,
    required this.palette,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isUrdu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reliability = ref.watch(adhanReliabilityProvider);

    return SettingsCard(
      icon: Icons.battery_charging_full_outlined,
      title: isUrdu
          ? 'قابل اعتماد بیک گراؤنڈ اذان'
          : 'Reliable Background Adhan',
      subtitle: reliability.allCorePassed
          ? (isUrdu
                ? 'بیٹری، عین وقت الارم اور لاک اسکرین اجازتیں مکمل محفوظ ہیں'
                : "Disable battery restrictions so your phone doesn't delay Adhan.")
          : (isUrdu
                ? 'کچھ اجازتیں (${reliability.passedCount}/4) درکار ہیں — درست کرنے کیلئے ٹیپ کریں'
                : "Disable battery restrictions so your phone doesn't delay Adhan."),
      palette: palette,
      trailing: reliability.allCorePassed
          ? const PhosphorIcon(
              PhosphorIcons.checkCircle,
              color: Color(0xFF047857),
              size: 20,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HubBadge(
                  label: '${reliability.passedCount}/4',
                  type: HubBadgeType.warning,
                  fontSize: 11,
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: palette.subtitle),
              ],
            ),
      onTap: () => showBatteryOptimizationGuideSheet(context),
    );
  }
}

/// Shared persistent status-bar tracker switch built directly atop [SettingsCard].
class PrayerLiveTrackerCard extends ConsumerWidget {
  const PrayerLiveTrackerCard({
    super.key,
    required this.palette,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isUrdu;

  Future<void> _onToggle(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final ok = await ref
        .read(prayerTimesSettingsNotifierProvider.notifier)
        .setShowOngoingPrayerNotification(value);
    if (!ok && context.mounted) {
      showHubToast(
        context,
        isUrdu
            ? 'لائیو ٹریکر چلانے کیلئے براہ کرم نوٹیفکیشن کی اجازت دیں۔'
            : 'Allow notification permission to show Live Prayer Tracker.',
        type: HubToastType.info,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showOngoing = ref.watch(
      prayerTimesSettingsNotifierProvider.select(
        (s) => s.showOngoingPrayerNotification,
      ),
    );
    return SettingsCard(
      icon: Icons.notifications_active_outlined,
      title: isUrdu
          ? 'اسٹیٹس بار میں مستقل نماز کا وقت'
          : 'Live Status Bar Prayer Tracker',
      subtitle: isUrdu
          ? 'اگلی نماز اور باقی وقت کا کارڈ دکھائیں، اس سے سسٹم الارم بند نہیں کرتا۔'
          : 'Show upcoming prayer & countdown in status bar. Keeps alarms awake.',
      palette: palette,
      trailing: CupertinoSwitch(
        value: showOngoing,
        activeTrackColor: palette.accent,
        onChanged: (val) => _onToggle(context, ref, val),
      ),
      onTap: () => _onToggle(context, ref, !showOngoing),
    );
  }
}

/// Shared 5-second lock-screen Adhan verification card reused across both
/// [PrayerNotificationSettingsScreen] and [PrayerNotificationEditorScreen].
class PrayerTestAdhanCountdownCard extends ConsumerStatefulWidget {
  const PrayerTestAdhanCountdownCard({
    super.key,
    required this.prayerKey,
    required this.prayerName,
    required this.palette,
    required this.isUrdu,
    this.requireEnabled = false,
  });

  final PrayerNotifKey prayerKey;
  final String prayerName;
  final SettingsPalette palette;
  final bool isUrdu;
  final bool requireEnabled;

  @override
  ConsumerState<PrayerTestAdhanCountdownCard> createState() =>
      _PrayerTestAdhanCountdownCardState();
}

class _PrayerTestAdhanCountdownCardState
    extends ConsumerState<PrayerTestAdhanCountdownCard> {
  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _startTest(PrayerTimesSettings settings) async {
    final isEnabled = settings.notificationSettings[widget.prayerKey] == true;
    final configuredSound = settings.getSound(widget.prayerKey);

    if (widget.requireEnabled && !isEnabled) {
      showHubToast(
        context,
        widget.isUrdu
            ? 'ٹیسٹ کرنے کیلئے پہلے ${widget.prayerName} کی اطلاع فعال کریں۔'
            : 'Enable ${widget.prayerName} notifications first to test.',
        type: HubToastType.info,
      );
      return;
    }

    if (widget.requireEnabled && configuredSound == NotificationSound.silent) {
      showHubToast(
        context,
        widget.isUrdu
            ? 'آواز خاموش پر سیٹ ہے، ٹیسٹ کیلئے آواز منتخب کریں۔'
            : 'Sound is set to Silent. Choose Default or Salah Sound to test.',
        type: HubToastType.info,
      );
      return;
    }

    final effectiveSound = configuredSound == NotificationSound.silent
        ? NotificationSound.falahSound
        : configuredSound;
    final effectiveVolume = effectiveSound == NotificationSound.falahSound
        ? settings.getVolumeType(widget.prayerKey).name
        : NotificationVolumeType.notification.name;

    final service = ref.read(notificationServiceProvider);
    final hasPerm = await service.hasPermission();
    if (!hasPerm) {
      final granted = await service.requestPermissions();
      await ref.read(adhanReliabilityProvider.notifier).refresh();
      if (granted != true) {
        if (mounted) {
          showHubToast(
            context,
            widget.isUrdu
                ? 'ٹیسٹ کیلئے براہ کرم نوٹیفکیشن کی اجازت دیں۔'
                : 'Please allow notification permission to test Adhan.',
            type: HubToastType.info,
          );
        }
        return;
      }
    }

    await service.scheduleTestNotification(
      prayerName: widget.prayerName,
      soundAsset: effectiveSound.getTestSoundAsset(),
      volumeType: effectiveVolume,
      delaySeconds: 5,
    );

    _timer?.cancel();
    if (!mounted) return;
    setState(() => _secondsLeft = 5);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
    showHubToast(
      context,
      widget.isUrdu
          ? '5 سیکنڈ میں اذان چلے گی، فون لاک کر کے ٹیسٹ کریں!'
          : 'Adhan will ring in 5 seconds. Lock your phone now to test!',
      type: HubToastType.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final configuredSound = settings.getSound(widget.prayerKey);
    final isDailyOrAdhan =
        configuredSound == NotificationSound.falahSound || !widget.requireEnabled;

    final subtitle = _secondsLeft > 0
        ? (widget.isUrdu
              ? '${widget.prayerName} کی اطلاع $_secondsLeft سیکنڈ میں چلے گی...'
              : 'Ringing for ${widget.prayerName} in ${_secondsLeft}s...')
        : (widget.isUrdu
              ? '5 سیکنڈ بعد ${widget.prayerName} کی اطلاع اور منتخب آواز چلے گی۔'
              : 'Schedules a test ${isDailyOrAdhan ? 'Adhan' : 'alert'} for ${widget.prayerName} in 5 seconds.');

    return SettingsCard(
      icon: Icons.play_circle_outline_rounded,
      title: widget.isUrdu
          ? 'اذان ٹیسٹ کریں (5 سیکنڈ)'
          : 'Test Adhan Notification (5s)',
      subtitle: subtitle,
      palette: widget.palette,
      trailing: _secondsLeft > 0
          ? HubBadge(
              label: '${_secondsLeft}s',
              type: HubBadgeType.success,
              fontSize: 12,
            )
          : null,
      onTap: () => _startTest(settings),
    );
  }
}

