import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class NawafilTrackerCard extends StatelessWidget {
  const NawafilTrackerCard({
    super.key,
    required this.nawafil,
    required this.onChanged,
  });

  final NawafilState nawafil;
  final ValueChanged<NawafilState> onChanged;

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
                  'Nawafil & Night Prayers',
                  style: HubTypography.cardTitle(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              PhosphorIcon(
                PhosphorIcons.moonStarsFill,
                size: 18,
                color: HubColors.goldAccent,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Tahajjud
          _NawafilRakatSelector(
            title: 'Tahajjud (Qiyam al-Layl)',
            subtitle: 'Voluntary night prayer before Fajr',
            options: const [0, 2, 4, 8, 12],
            selected: nawafil.tahajjudRakats,
            isDark: isDark,
            onSelected: (rakats) =>
                onChanged(nawafil.copyWith(tahajjudRakats: rakats)),
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 18),

          // Ishraq / Duha
          _NawafilRakatSelector(
            title: 'Ishraq / Chasht (Duha)',
            subtitle: 'Mid-morning voluntary prayer',
            options: const [0, 2, 4, 8],
            selected: nawafil.ishraqDuhaRakats,
            isDark: isDark,
            onSelected: (rakats) =>
                onChanged(nawafil.copyWith(ishraqDuhaRakats: rakats)),
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 18),

          // Witr
          _NawafilRakatSelector(
            title: 'Salat al-Witr',
            subtitle: 'Odd-number prayer after Isha',
            options: const [0, 1, 3],
            selected: nawafil.witrRakats,
            isDark: isDark,
            onSelected: (rakats) =>
                onChanged(nawafil.copyWith(witrRakats: rakats)),
          ),
        ],
      ),
    );
  }
}

class _NawafilRakatSelector extends StatelessWidget {
  const _NawafilRakatSelector({
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.isDark,
    required this.onSelected,
  });

  final String title;
  final String subtitle;
  final List<int> options;
  final int selected;
  final bool isDark;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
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
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: HubColors.textMuted(isDark),
                  ),
                ),
              ],
            ),
            if (selected > 0)
              Text(
                '$selected Rakat',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: HubColors.accentText(isDark),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (final opt in options)
              ChoiceChip(
                label: Text(opt == 0 ? 'None' : '$opt Rakat'),
                selected: selected == opt,
                onSelected: (_) => onSelected(opt),
                selectedColor: HubColors.accentText(isDark).withValues(alpha: 0.15),
                backgroundColor: HubColors.surfaceElevated(isDark),
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: selected == opt ? FontWeight.w700 : FontWeight.w500,
                  color: selected == opt
                      ? HubColors.accentText(isDark)
                      : HubColors.textSecondary(isDark),
                ),
                side: BorderSide(
                  color: selected == opt
                      ? HubColors.accentText(isDark)
                      : HubColors.borderSubtle(isDark),
                  width: 0.8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                showCheckmark: false,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              ),
          ],
        ),
      ],
    );
  }
}

