import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/repositories/fasting_repository.dart';
import 'package:muslim_hub/data/models/ramadan_day_info.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/fasting_status_sheet.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class RamadanDayTile extends ConsumerWidget {
  final RamadanDayInfo info;
  final bool isToday;
  final TimeFormatOption timeFormat;
  final HubTheme theme;
  final ColorScheme colorScheme;

  const RamadanDayTile({
    super.key,
    required this.info,
    required this.isToday,
    required this.timeFormat,
    required this.theme,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';

    final statusAsync = ref.watch(fastingStatusProvider(info.date));
    final status = statusAsync.value ?? FastingStatus.none;

    final formattedDate = DateFormat('EEEE, MMM d, yyyy', language).format(info.date);

    final hDay = isUrdu
        ? info.hijriDate.hDay.toLocalizedNumber(context)
        : info.hijriDate.hDay.toString();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isToday
        ? HubDesignTokens.parchmentSurface(isDark)
        : HubColors.surface(isDark);
    final borderColor = isToday
        ? HubColors.goldBorder(isDark)
        : HubColors.border(isDark);
    final todayBg = HubDesignTokens.primaryButtonBg(isDark);
    final todayFg = HubDesignTokens.primaryButtonFg(isDark);

    return HubCard(
      onTap: () => showFastingStatusSheet(context, info.date),
      backgroundColor: background,
      borderColor: borderColor,
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.md,
        vertical: HubSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: isToday
                  ? todayBg
                  : HubColors.surfaceElevated(isDark),
              borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
            ),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  hDay,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isToday
                        ? todayFg
                        : HubColors.textPrimary(isDark),
                  ),
                ),
                Text(
                  context.loc.ramadanMubarak.split(' ')[0],
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isToday
                        ? todayFg.withValues(alpha: 0.85)
                        : HubColors.textMuted(isDark),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                      if (status != FastingStatus.none)
                        Icon(
                          status.getIcon(),
                          color: status.getColor(context),
                          size: 18,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _TimeItem(
                          label: context.loc.suhoor,
                          time: timeFormat.formatTime(info.suhoor),
                          icon: Icons.wb_twilight,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimeItem(
                          label: context.loc.iftar,
                          time: timeFormat.formatTime(info.iftar),
                          icon: Icons.brightness_3,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}

class _TimeItem extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final bool isDark;

  const _TimeItem({
    required this.label,
    required this.time,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = HubColors.textMuted(isDark);
    return Row(
      children: [
        Icon(icon, size: 14, color: HubColors.goldIcon(isDark)),
        const SizedBox(width: 5),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: mutedColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                time,
                textDirection: ui.TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
