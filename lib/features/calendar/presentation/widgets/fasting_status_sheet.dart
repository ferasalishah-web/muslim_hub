import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/repositories/fasting_repository.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

void showFastingStatusSheet(BuildContext context, DateTime date) {
  if (!context.mounted) return;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);
  if (dateOnly.isAfter(today)) return;

  final language = Localizations.localeOf(context).languageCode;
  final formattedDate = DateFormat('EEE, MMM d, yyyy', language).format(date);

  HubBottomSheet.show<void>(
    context: context,
    title: context.loc.fastingStatus,
    subtitle: formattedDate,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Consumer(
        builder: (context, ref, _) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final statusAsync = ref.watch(fastingStatusProvider(date));
          final currentStatus = statusAsync.value ?? FastingStatus.none;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FastingOptionCard(
                      label: context.loc.statusFasting,
                      icon: Icons.check_circle_rounded,
                      color: HubColors.sagePrimary,
                      isSelected: currentStatus == FastingStatus.fasting,
                      onTap: () {
                        final newStatus = currentStatus == FastingStatus.fasting
                            ? FastingStatus.none
                            : FastingStatus.fasting;
                        ref
                            .read(fastingRepositoryProvider)
                            .setStatus(date, newStatus);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: HubSpacing.sm),
                  Expanded(
                    child: FastingOptionCard(
                      label: context.loc.statusMissed,
                      icon: Icons.cancel_rounded,
                      color: HubColors.error,
                      isSelected: currentStatus == FastingStatus.missed,
                      onTap: () {
                        final newStatus = currentStatus == FastingStatus.missed
                            ? FastingStatus.none
                            : FastingStatus.missed;
                        ref
                            .read(fastingRepositoryProvider)
                            .setStatus(date, newStatus);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
              if (currentStatus != FastingStatus.none) ...[
                const SizedBox(height: HubSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      ref
                          .read(fastingRepositoryProvider)
                          .setStatus(date, FastingStatus.none);
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: HubColors.textPrimary(isDark),
                      side: BorderSide(color: HubColors.border(isDark)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                      ),
                    ),
                    child: Text(
                      context.loc.statusNone,
                      style: const TextStyle(fontFamily: 'Urbanist'),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}

class FastingOptionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const FastingOptionCard({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return HubCard(
      onTap: onTap,
      borderRadius: HubSpacing.radiusLg,
      backgroundColor: isSelected
          ? color.withValues(alpha: isDark ? 0.22 : 0.12)
          : HubColors.surfaceElevated(isDark),
      borderColor: isSelected ? color : HubColors.border(isDark),
      padding: const EdgeInsets.symmetric(
        vertical: HubSpacing.md,
        horizontal: HubSpacing.sm,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 32,
            color: isSelected ? color : HubColors.textMuted(isDark),
          ),
          const SizedBox(height: HubSpacing.xs),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isSelected ? color : HubColors.textPrimary(isDark),
            ),
          ),
        ],
      ),
    );
  }
}
