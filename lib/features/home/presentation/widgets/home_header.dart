import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final location = ref.watch(userLocationNotifierProvider);
    final now = DateTime.now();
    final hijriDate = HijriCalendar.fromDate(now);

    final locationText = location != null
        ? '${location.city}, ${location.country}'
        : (isUrdu ? 'مقام منتخب کریں' : 'Set Location');
    final hijriYearStr = isUrdu
        ? '${hijriDate.hYear.toLocalizedNumber(context)} ھ'
        : '${hijriDate.hYear} AH';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Start side: Greeting + Full Hijri Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isUrdu ? 'السلام علیکم' : 'Assalamu Alaikum',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: isUrdu ? 1.45 : 1.2,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  HijriDateFormatter.formatLong(context, hijriDate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: isUrdu ? 1.4 : 1.25,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: HubSpacing.md),

          // End side: Location Pill + Hijri Year Badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LocationScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 165),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.surface(isDark),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: HubColors.borderSubtle(isDark),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PhosphorIcon(
                        PhosphorIcons.mapPinFill,
                        size: 13,
                        color: HubColors.accentText(isDark),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          locationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            height: isUrdu ? 1.35 : 1.2,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      PhosphorIcon(
                        PhosphorIcons.caretDown,
                        size: 11,
                        color: HubColors.textMuted(isDark),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: HubColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  hijriYearStr,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    height: isUrdu ? 1.3 : 1.2,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
