import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class SolacePrayerSwitcher extends StatelessWidget {
  const SolacePrayerSwitcher({
    super.key,
    required this.currentPrayer,
    required this.prayerTimes,
    required this.timeFormat,
    required this.isDark,
    required this.isUrdu,
    required this.onSelectPrayer,
  });

  final Prayer currentPrayer;
  final PrayerTimes? prayerTimes;
  final TimeFormatOption timeFormat;
  final bool isDark;
  final bool isUrdu;
  final ValueChanged<Prayer> onSelectPrayer;

  DateTime? _getPrayerStartTime(PrayerTimes? times, Prayer prayer) {
    if (times == null) return null;
    return switch (prayer) {
      Prayer.fajr => times.fajr,
      Prayer.sunrise => times.sunrise,
      Prayer.dhuhr => times.dhuhr,
      Prayer.asr => times.asr,
      Prayer.maghrib => times.maghrib,
      Prayer.isha => times.isha,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    const list = [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HubColors.borderSubtle(isDark), width: 0.8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: list.map((p) {
          final isSelected = p == currentPrayer;
          final time = _getPrayerStartTime(prayerTimes, p);

          return Expanded(
            child: InkWell(
              onTap: () => onSelectPrayer(p),
              borderRadius: BorderRadius.circular(13),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? HubColors.sagePrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      PrayerSolaceLogic.getPrayerIcon(p),
                      size: 16,
                      color: isSelected
                          ? Colors.white
                          : HubColors.textSecondary(isDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.name[0].toUpperCase() + p.name.substring(1),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 11.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : HubColors.textPrimary(isDark),
                      ),
                    ),
                    if (time != null) ...[
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          timeFormat.formatTimeWithContext(context, time),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 9.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.9)
                                : HubColors.textMuted(isDark),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SolaceHeroTimingBar extends StatelessWidget {
  const SolaceHeroTimingBar({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.endTarget,
    required this.now,
    required this.timeFormat,
    required this.isDark,
    required this.isUrdu,
  });

  final DateTime startTime;
  final DateTime? endTime;
  final String endTarget;
  final DateTime now;
  final TimeFormatOption timeFormat;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final fullFormatted = timeFormat.formatTimeWithContext(context, startTime);
    final parts = fullFormatted.split(' ');
    final timeStr = parts.first;
    final periodStr = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    final eTime = endTime;
    final isActive =
        eTime != null && now.isAfter(startTime) && now.isBefore(eTime);
    final isUpcoming = now.isBefore(startTime);
    final isPassed = eTime != null && now.isAfter(eTime);

    String statusText;
    Color statusColor;

    if (isActive) {
      statusText = isUrdu ? 'جاری وقت' : 'ACTIVE NOW';
      statusColor = HubColors.sagePrimary;
    } else if (isUpcoming) {
      final diff = startTime.difference(now);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      statusText = isUrdu
          ? '${h > 0 ? '$h گھنٹے ' : ''}$m منٹ بعد'
          : 'IN ${h > 0 ? '${h}H ' : ''}${m}M';
      statusColor = HubColors.goldAccent;
    } else if (isPassed) {
      statusText = isUrdu ? 'وقت مکمل' : 'CONCLUDED';
      statusColor = HubColors.textMuted(isDark);
    } else {
      statusText = isUrdu ? 'مقررہ وقت' : 'SCHEDULED';
      statusColor = HubColors.textMuted(isDark);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF131A17).withValues(alpha: 0.92)
            : HubColors.offWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? (isDark ? HubColors.sageAccent : HubColors.sagePrimary)
                  .withValues(alpha: 0.45)
              : (isDark ? const Color(0xFF283B32) : const Color(0xFFDFE7E2)),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: HubColors.textPrimary(isDark),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (periodStr.isNotEmpty) ...[
                    const SizedBox(width: 5),
                    Text(
                      periodStr,
                      style: const TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: HubColors.sagePrimary,
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: isDark ? 0.20 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.4),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Text(
                'Adhan: $fullFormatted',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: HubColors.textSecondary(isDark),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (endTime != null) ...[
                Text(
                  ' • ',
                  style: TextStyle(
                    color: HubColors.textMuted(isDark),
                    fontSize: 12,
                  ),
                ),
                Text(
                  isUrdu
                      ? '$endTarget تک: ${timeFormat.formatTimeWithContext(context, endTime!)}'
                      : 'Until: ${timeFormat.formatTimeWithContext(context, endTime!)} ($endTarget)',
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: HubColors.textSecondary(isDark),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
