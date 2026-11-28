import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/data/repositories/fasting_repository.dart';
import 'package:muslim_hub/data/models/ramadan_day_info.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/fasting_status_sheet.dart';

class RamadanCalendarView extends StatelessWidget {
  final List<RamadanDayInfo> ramadanDays;
  final DateTime today;
  final ColorScheme colorScheme;

  const RamadanCalendarView({
    super.key,
    required this.ramadanDays,
    required this.today,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    if (ramadanDays.isEmpty) {
      return const SizedBox.shrink();
    }

    final language = Localizations.localeOf(context).languageCode;
    final firstDay = ramadanDays.first.date;

    final weekDays = List.generate(7, (index) {
      final d = DateTime(2024, 1, 1).add(Duration(days: index));
      return DateFormat.E(language).format(d);
    });

    final startOffset = firstDay.weekday - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weekDays
                .map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8,
            ),
            itemCount: ramadanDays.length + startOffset,
            itemBuilder: (context, index) {
              if (index < startOffset) {
                return const SizedBox();
              }
              final dayIndex = index - startOffset;
              final info = ramadanDays[dayIndex];
              bool isToday =
                  info.date.year == today.year &&
                  info.date.month == today.month &&
                  info.date.day == today.day;

              return CalendarDayCell(
                info: info,
                isToday: isToday,
                colorScheme: colorScheme,
              );
            },
          ),
        ),
      ],
    );
  }
}

class CalendarDayCell extends ConsumerWidget {
  final RamadanDayInfo info;
  final bool isToday;
  final ColorScheme colorScheme;

  const CalendarDayCell({
    super.key,
    required this.info,
    required this.isToday,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final hDay = isUrdu
        ? info.hijriDate.hDay.toLocalizedNumber(context)
        : info.hijriDate.hDay.toString();

    final statusAsync = ref.watch(fastingStatusProvider(info.date));
    final status = statusAsync.value ?? FastingStatus.none;

    Color? bgColor;
    if (status == FastingStatus.missed) {
      bgColor = status.getColor(context).withValues(alpha: 0.2);
    } else if (status == FastingStatus.fasting) {
      bgColor = Colors.green.withValues(alpha: 0.15);
    } else if (isToday) {
      bgColor = colorScheme.primary;
    } else {
      bgColor = colorScheme.surfaceContainerHighest.withValues(alpha: 0.3);
    }

    return InkWell(
      onTap: () => showFastingStatusSheet(context, info.date),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: isToday
              ? Border.all(color: colorScheme.primary, width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              hDay,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: (isToday && status == FastingStatus.none)
                    ? colorScheme.onPrimary
                    : colorScheme.onSurface,
              ),
            ),
            if (status != FastingStatus.none)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  status.getIcon(),
                  size: 10,
                  color: status.getColor(context),
                ),
              )
            else
              Text(
                DateFormat('d', language).format(info.date),
                style: TextStyle(
                  fontSize: 9,
                  color: (isToday && status == FastingStatus.none)
                    ? colorScheme.onPrimary.withValues(alpha: 0.8)
                    : colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
