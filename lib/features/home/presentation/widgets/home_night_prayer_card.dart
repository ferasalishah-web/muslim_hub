import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HomeNightPrayerCard extends ConsumerWidget {
  const HomeNightPrayerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final snapshot = ref.watch(homePrayerSnapshotProvider);
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((v) => v.timeFormat),
    );

    if (snapshot == null) return const SizedBox.shrink();

    String formatTime(DateTime? time) {
      if (time == null) return '--:--';
      return timeFormat == TimeFormatOption.twentyFourHour
          ? DateFormat('HH:mm').format(time)
          : DateFormat('h:mm a').format(time);
    }

    final suhoorEnd = snapshot.today.fajr.subtract(const Duration(minutes: 1));
    final iftarTime = snapshot.today.maghrib;
    final tahajjudTime = snapshot.tahajjudStart;

    final columns = [
      (
        title: isUrdu ? 'سحری' : 'Suhoor',
        timeStr: formatTime(suhoorEnd),
        icon: PhosphorIcons.moonStars,
      ),
      (
        title: isUrdu ? 'افطار' : 'Iftar',
        timeStr: formatTime(iftarTime),
        icon: PhosphorIcons.sunHorizon,
      ),
      (
        title: isUrdu ? 'تہجد' : 'Tahajjud',
        timeStr: formatTime(tahajjudTime),
        icon: PhosphorIcons.handsPraying,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubCard(
        borderRadius: HubSpacing.radiusHero,
        padding: const EdgeInsets.symmetric(
          horizontal: HubSpacing.xs,
          vertical: HubSpacing.sm,
        ),
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
        child: Row(
          children: [
            for (var i = 0; i < columns.length; i++) ...[
              if (i > 0)
                Container(
                  width: 1,
                  height: 34,
                  color: HubColors.borderSubtle(isDark),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: HubColors.surfaceElevated(isDark),
                          shape: BoxShape.circle,
                        ),
                        child: PhosphorIcon(
                          columns[i].icon,
                          size: 14,
                          color: HubColors.sagePrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                columns[i].title,
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  height: isUrdu ? 1.45 : 1.2,
                                  color: HubColors.textMuted(isDark),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                columns[i].timeStr,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: HubColors.textPrimary(isDark),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
