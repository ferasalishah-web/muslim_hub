import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class AmalDaySelector extends ConsumerWidget {
  const AmalDaySelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedAmalDateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    final isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    final isYesterday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day - 1;

    String dateLabel;
    if (isToday) {
      dateLabel = 'Today, ${DateFormat('d MMM').format(selectedDate)}';
    } else if (isYesterday) {
      dateLabel = 'Yesterday, ${DateFormat('d MMM').format(selectedDate)}';
    } else {
      dateLabel = DateFormat('EEE, d MMM yyyy').format(selectedDate);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Day Button
          IconButton(
            onPressed: () {
              final prev = selectedDate.subtract(const Duration(days: 1));
              ref.read(selectedAmalDateProvider.notifier).state = prev;
            },
            icon: PhosphorIcon(
              PhosphorIcons.caretLeft,
              size: 18,
              color: HubColors.textPrimary(isDark),
            ),
            tooltip: 'Previous Day',
          ),

          // Date Display
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dateLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isToday
                      ? HubColors.accentText(isDark)
                      : HubColors.textPrimary(isDark),
                ),
              ),
              if (!isToday) ...[
                const SizedBox(height: 2),
                InkWell(
                  onTap: () {
                    ref.read(selectedAmalDateProvider.notifier).state =
                        DateTime.now();
                  },
                  child: Text(
                    'Jump to Today',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: HubColors.goldAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Next Day Button (Disabled for future dates)
          IconButton(
            onPressed: isToday
                ? null
                : () {
                    final next = selectedDate.add(const Duration(days: 1));
                    ref.read(selectedAmalDateProvider.notifier).state = next;
                  },
            icon: PhosphorIcon(
              PhosphorIcons.caretRight,
              size: 18,
              color: isToday
                  ? HubColors.textMuted(isDark)
                  : HubColors.textPrimary(isDark),
            ),
            tooltip: 'Next Day',
          ),
        ],
      ),
    );
  }
}

