import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HomePrayerTimeline extends ConsumerWidget {
  const HomePrayerTimeline({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final snapshot = ref.watch(homePrayerSnapshotProvider);
    final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((v) => v.timeFormat),
    );

    if (snapshot == null) return const SizedBox.shrink();

    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isFriday = now.weekday == DateTime.friday;

    String formatTime(DateTime? time) {
      if (time == null) return '--:--';
      return timeFormat == TimeFormatOption.twentyFourHour
          ? DateFormat('HH:mm').format(time)
          : DateFormat('h:mm a').format(time);
    }

    final prayers = [
      (
        prayer: Prayer.fajr,
        name: HomeLogics.getLocalizedPrayerName(context, Prayer.fajr),
        arabic: 'الفجر',
        time: snapshot.today.fajr,
      ),
      (
        prayer: Prayer.dhuhr,
        name: HomeLogics.getLocalizedPrayerName(
          context,
          Prayer.dhuhr,
          isFriday: isFriday,
        ),
        arabic: isFriday ? 'الجمعة' : 'الظهر',
        time: snapshot.today.dhuhr,
      ),
      (
        prayer: Prayer.asr,
        name: HomeLogics.getLocalizedPrayerName(context, Prayer.asr),
        arabic: 'العصر',
        time: snapshot.today.asr,
      ),
      (
        prayer: Prayer.maghrib,
        name: HomeLogics.getLocalizedPrayerName(context, Prayer.maghrib),
        arabic: 'المغرب',
        time: snapshot.today.maghrib,
      ),
      (
        prayer: Prayer.isha,
        name: HomeLogics.getLocalizedPrayerName(context, Prayer.isha),
        arabic: 'العشاء',
        time: snapshot.today.isha,
      ),
    ];

    final accentForeground = HubColors.accentText(isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'آج کی نمازیں' : 'Today Prayers',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: isUrdu ? 1.5 : 1.25,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
              InkWell(
                onTap:
                    () =>
                        Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Text(
                        isUrdu ? 'مکمل اوقات' : 'Full Times',
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: isUrdu ? 1.45 : 1.2,
                          color: accentForeground,
                        ),
                      ),
                      const SizedBox(width: 2),
                      PhosphorIcon(
                        isUrdu
                            ? PhosphorIcons.caretLeft
                            : PhosphorIcons.caretRight,
                        size: 12,
                        color: accentForeground,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: HubColors.surface(isDark),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: HubColors.borderSubtle(isDark),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                for (var i = 0; i < prayers.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _PrayerItemTile(
                      name: prayers[i].name,
                      arabic: prayers[i].arabic,
                      timeStr: formatTime(prayers[i].time),
                      isActive: snapshot.previousPrayer == prayers[i].prayer,
                      isNext: snapshot.nextPrayer == prayers[i].prayer,
                      isDark: isDark,
                      onTap:
                          () => Navigator.of(context).pushNamed(
                            AppRoutes.prayerSolace,
                            arguments: PrayerSolaceArgs(
                              prayer: prayers[i].prayer,
                              date: now,
                            ),
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerItemTile extends StatelessWidget {
  final String name;
  final String arabic;
  final String timeStr;
  final bool isActive;
  final bool isNext;
  final bool isDark;
  final VoidCallback onTap;

  const _PrayerItemTile({
    required this.name,
    required this.arabic,
    required this.timeStr,
    required this.isActive,
    required this.isNext,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isActive
            ? HubColors.sagePrimary.withValues(alpha: isDark ? 0.22 : 0.15)
            : Colors.transparent;

    final borderColor =
        isActive
            ? HubColors.sagePrimary.withValues(alpha: 0.7)
            : isNext
            ? HubColors.sagePrimary.withValues(alpha: 0.3)
            : Colors.transparent;

    return Semantics(
      button: true,
      selected: isActive,
      label: '$name $timeStr',
      excludeSemantics: true,
      child: HubTouchFeedback(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        scaleFactor: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isActive ? 1.2 : 0.8),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: HubColors.sagePrimary.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isActive) ...[
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: HubColors.sagePrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    name,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                      color:
                          isActive
                              ? HubColors.sagePrimary
                              : HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              arabic,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color:
                    isActive
                        ? HubColors.sagePrimary.withValues(alpha: 0.9)
                        : HubColors.textMuted(isDark),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              timeStr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                color:
                    isActive
                        ? HubColors.textPrimary(isDark)
                        : HubColors.textMuted(isDark),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
