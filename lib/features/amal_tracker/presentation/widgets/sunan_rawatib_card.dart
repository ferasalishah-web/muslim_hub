import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class SunanRawatibCard extends StatelessWidget {
  const SunanRawatibCard({
    super.key,
    required this.rawatib,
    required this.onChanged,
  });

  final SunanRawatibState rawatib;
  final ValueChanged<SunanRawatibState> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return HubCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Sunan al-Rawatib (12 Rakats)',
                  style: HubTypography.cardTitle(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: rawatib.completedRakats == 12
                      ? HubColors.accentText(isDark).withValues(alpha: 0.15)
                      : HubColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${rawatib.completedRakats}/12 Rakats',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: rawatib.completedRakats == 12
                        ? HubColors.accentText(isDark)
                        : HubColors.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),
          Text(
            '“A house will be built in Paradise for whoever prays 12 rakats daily.” (Sahih Muslim)',
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: HubColors.textMuted(isDark),
            ),
          ),

          const SizedBox(height: 14),

          _RawatibCheckRow(
            title: 'Fajr Sunnah',
            rakatsText: '2 Rakats (Before Farz)',
            isChecked: rawatib.fajrPre,
            isDark: isDark,
            onChanged: (v) => onChanged(rawatib.copyWith(fajrPre: v)),
          ),
          Divider(color: HubColors.borderSubtle(isDark), height: 14),
          _RawatibCheckRow(
            title: 'Dhuhr Pre-Sunnah',
            rakatsText: '4 Rakats (Before Farz)',
            isChecked: rawatib.dhuhrPre,
            isDark: isDark,
            onChanged: (v) => onChanged(rawatib.copyWith(dhuhrPre: v)),
          ),
          Divider(color: HubColors.borderSubtle(isDark), height: 14),
          _RawatibCheckRow(
            title: 'Dhuhr Post-Sunnah',
            rakatsText: '2 Rakats (After Farz)',
            isChecked: rawatib.dhuhrPost,
            isDark: isDark,
            onChanged: (v) => onChanged(rawatib.copyWith(dhuhrPost: v)),
          ),
          Divider(color: HubColors.borderSubtle(isDark), height: 14),
          _RawatibCheckRow(
            title: 'Maghrib Sunnah',
            rakatsText: '2 Rakats (After Farz)',
            isChecked: rawatib.maghribPost,
            isDark: isDark,
            onChanged: (v) => onChanged(rawatib.copyWith(maghribPost: v)),
          ),
          Divider(color: HubColors.borderSubtle(isDark), height: 14),
          _RawatibCheckRow(
            title: 'Isha Sunnah',
            rakatsText: '2 Rakats (After Farz)',
            isChecked: rawatib.ishaPost,
            isDark: isDark,
            onChanged: (v) => onChanged(rawatib.copyWith(ishaPost: v)),
          ),
        ],
      ),
    );
  }
}

class _RawatibCheckRow extends StatelessWidget {
  const _RawatibCheckRow({
    required this.title,
    required this.rakatsText,
    required this.isChecked,
    required this.isDark,
    required this.onChanged,
  });

  final String title;
  final String rakatsText;
  final bool isChecked;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!isChecked),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            PhosphorIcon(
              isChecked
                  ? PhosphorIcons.checkSquareFill
                  : PhosphorIcons.square,
              size: 20,
              color: isChecked
                  ? HubColors.accentText(isDark)
                  : HubColors.textMuted(isDark),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  Text(
                    rakatsText,
                    style: TextStyle(
                      fontSize: 11,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

