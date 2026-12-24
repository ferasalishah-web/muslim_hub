import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_section_header.dart';
import 'package:muslim_hub/core/components/hub_status_beacon.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/prayer_thumbnail_artwork.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:flutter/cupertino.dart';

class PrayerRowData {
  const PrayerRowData(
    this.prayer,
    this.name,
    this.start,
    this.end,
    this.notifKey,
    this.icon,
  );

  final Prayer prayer;
  final String name;
  final DateTime? start;
  final DateTime end;
  final PrayerNotifKey? notifKey;
  final IconData icon;
}

class PrayerTimeCard extends ConsumerWidget {
  const PrayerTimeCard({
    super.key,
    required this.item,
    required this.active,
    required this.palette,
    required this.onTap,
    required this.onNotificationTap,
  });

  final PrayerRowData item;
  final bool active;
  final SettingsPalette palette;
  final VoidCallback? onTap;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled =
        item.notifKey != null &&
        settings.notificationSettings[item.notifKey!] == true;
    final format = settings.timeFormat;

    final gold = HubColors.goldIcon(isDark);
    final activeBorder = HubColors.goldBorder(isDark);
    final activeBg = isDark
        ? const Color(0xFF1F1C17)
        : const Color(0xFFF5EFE4);

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: active ? activeBg : palette.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? activeBorder
                : HubColors.borderSubtle(isDark),
            width: active ? 1.3 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              PrayerThumbnailArtwork.fromPrayerName(
                item.name,
                size: 48,
                borderRadius: 14,
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.name,
                          style: TextStyle(
                            color: active ? gold : palette.title,
                            fontFamily: localizedFontFamily(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (active) ...[
                          const SizedBox(width: 8),
                          HubStatusBeacon(
                            color: gold,
                            size: 7.5,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    MediaQuery.withNoTextScaling(
                      child: Text(
                        item.start == null
                            ? '--:-- --'
                            : format.formatTimeWithContext(
                                context,
                                item.start!,
                              ),
                        style: TextStyle(
                          color: active
                              ? HubColors.textPrimary(isDark)
                              : palette.subtitle,
                          fontFamily: 'Urbanist',
                          fontSize: 14,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w400,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onNotificationTap != null)
                IconButton(
                  onPressed: onNotificationTap,
                  tooltip: context.loc.notification,
                  icon: Icon(
                    enabled ? CupertinoIcons.bell_fill : CupertinoIcons.bell,
                    color: active ? gold : palette.title,
                    size: 20,
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 2, end: 6),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: palette.subtitle.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.title, required this.palette});
  final String title;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) => HubSectionHeader(
    title: title,
    padding: EdgeInsets.zero,
  );
}

class ForbiddenRowData {
  const ForbiddenRowData(this.label, this.start, this.end, this.icon);
  final String label;
  final String start;
  final String end;
  final IconData icon;
}

class ForbiddenTimesSection extends StatelessWidget {
  const ForbiddenTimesSection({
    super.key,
    required this.times,
    required this.format,
    required this.palette,
    required this.onTap,
  });

  final PrayerTimes times;
  final TimeFormatOption format;
  final SettingsPalette palette;
  final ValueChanged<ForbiddenRowData> onTap;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ForbiddenRowData(
        context.loc.prayerSunrise,
        format.formatTimeWithContext(context, times.sunrise),
        format.formatTimeWithContext(
          context,
          times.sunrise.add(const Duration(minutes: 15)),
        ),
        Icons.wb_twilight_outlined,
      ),
      ForbiddenRowData(
        context.loc.homeNoon,
        format.formatTimeWithContext(
          context,
          times.dhuhr.subtract(const Duration(minutes: 10)),
        ),
        format.formatTimeWithContext(context, times.dhuhr),
        Icons.wb_sunny_outlined,
      ),
      ForbiddenRowData(
        context.loc.homeSunset,
        format.formatTimeWithContext(
          context,
          times.maghrib.subtract(const Duration(minutes: 15)),
        ),
        format.formatTimeWithContext(context, times.maghrib),
        Icons.wb_twilight_outlined,
      ),
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          HubTouchFeedback(
            onTap: () => onTap(rows[i]),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: HubColors.borderSubtle(isDark),
                  width: 0.8,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    PrayerThumbnailArtwork.fromPrayerName(
                      rows[i].label,
                      size: 40,
                      borderRadius: 10,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows[i].label,
                            style: TextStyle(
                              color: palette.title,
                              fontFamily: localizedFontFamily(context),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          MediaQuery.withNoTextScaling(
                            child: Text(
                              '${rows[i].start} – ${rows[i].end}',
                              style: TextStyle(
                                color: palette.subtitle,
                                fontFamily: 'Urbanist',
                                fontSize: 14,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () => onTap(rows[i]),
                      tooltip: context.loc.notification,
                      icon: Icon(
                        CupertinoIcons.info_circle,
                        color: palette.title,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (i != rows.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class NightTimesSection extends StatelessWidget {
  const NightTimesSection({
    super.key,
    required this.times,
    required this.nextTimes,
    required this.format,
    required this.palette,
    required this.context,
  });

  final PrayerTimes times;
  final PrayerTimes nextTimes;
  final TimeFormatOption format;
  final SettingsPalette palette;
  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tahajjud = times.maghrib.add(
      Duration(
        milliseconds:
            (nextTimes.fajr.difference(times.maghrib).inMilliseconds * 2 / 3)
                .round(),
      ),
    );
    final rows = [
      (
        context.loc.homeSuhurEnd,
        times.fajr.subtract(const Duration(minutes: 1)),
        Icons.wb_twilight_outlined,
      ),
      (context.loc.iftar, times.maghrib, Icons.wb_sunny_outlined),
      (context.loc.homeTahajjud, tahajjud, Icons.nightlight_outlined),
    ];
    return Row(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: HubColors.borderSubtle(isDark),
                  width: 0.8,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(rows[i].$3, color: palette.accent, size: 23),
                    const SizedBox(height: 12),
                    Text(
                      rows[i].$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: MediaQuery.withNoTextScaling(
                        child: Text(
                          format.formatTimeWithContext(context, rows[i].$2),
                          style: TextStyle(
                            color: palette.title,
                            fontFamily: 'Urbanist',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (i != rows.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
