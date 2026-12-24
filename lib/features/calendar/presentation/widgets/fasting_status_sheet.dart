import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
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
        HubSpacing.xl,
      ),
      child: Consumer(
        builder: (context, ref, _) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final statusAsync = ref.watch(fastingStatusProvider(date));
          final currentStatus = statusAsync.value ?? FastingStatus.none;
          final goldAccent = isDark
              ? const Color(0xFFE7CE8E)
              : const Color(0xFF9A762A);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FastingOptionCard(
                      label: context.loc.statusFasting,
                      icon: Icons.check_circle_rounded,
                      color: goldAccent,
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
                HubSheetSecondaryButton(
                  label: context.loc.statusNone,
                  onTap: () {
                    ref
                        .read(fastingRepositoryProvider)
                        .setStatus(date, FastingStatus.none);
                    Navigator.pop(context);
                  },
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
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final bg = isSelected
        ? color.withValues(alpha: isDark ? 0.16 : 0.10)
        : (isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF));

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          vertical: HubSpacing.md,
          horizontal: HubSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: isDark ? 0.50 : 0.42)
                : HubColors.borderSubtle(isDark),
            width: isSelected ? 1.2 : 0.9,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: isSelected ? color : HubColors.textMuted(isDark),
            ),
            const SizedBox(height: HubSpacing.xs),
            Text(
              label,
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: isUrdu ? 1.5 : 1.25,
                color: isSelected ? color : HubColors.textPrimary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
