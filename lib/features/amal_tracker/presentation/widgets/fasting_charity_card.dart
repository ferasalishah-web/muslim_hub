import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class FastingCharityCard extends StatelessWidget {
  const FastingCharityCard({
    super.key,
    required this.fasting,
    required this.gaveSadaqah,
    required this.helpedSomeone,
    required this.onFastingChanged,
    required this.onToggleSadaqah,
    required this.onToggleHelpedSomeone,
  });

  final FastingType fasting;
  final bool gaveSadaqah;
  final bool helpedSomeone;
  final ValueChanged<FastingType> onFastingChanged;
  final VoidCallback onToggleSadaqah;
  final VoidCallback onToggleHelpedSomeone;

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
                  'Sawm (Fasting) & Sadaqah',
                  style: HubTypography.cardTitle(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              PhosphorIcon(
                PhosphorIcons.heartFill,
                size: 18,
                color: HubColors.sageAccent,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Fasting Mode Chips
          Text(
            'Fasting Status Today',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: HubColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _FastChip(
                label: 'Not Fasting',
                isSelected: fasting == FastingType.none,
                isDark: isDark,
                onSelected: () => onFastingChanged(FastingType.none),
              ),
              _FastChip(
                label: 'Mon / Thu Sunnah',
                isSelected: fasting == FastingType.sunnahMonThu,
                isDark: isDark,
                onSelected: () => onFastingChanged(FastingType.sunnahMonThu),
              ),
              _FastChip(
                label: 'White Days (13-15)',
                isSelected: fasting == FastingType.ayyamAlBeed,
                isDark: isDark,
                onSelected: () => onFastingChanged(FastingType.ayyamAlBeed),
              ),
              _FastChip(
                label: 'Ramadan / Qadha',
                isSelected: fasting == FastingType.ramadan,
                isDark: isDark,
                onSelected: () => onFastingChanged(FastingType.ramadan),
              ),
              _FastChip(
                label: 'Voluntary (Nafl)',
                isSelected: fasting == FastingType.voluntary,
                isDark: isDark,
                onSelected: () => onFastingChanged(FastingType.voluntary),
              ),
            ],
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 20),

          // Sadaqah Check
          _CharityRow(
            icon: PhosphorIcons.coins,
            title: 'Daily Sadaqah (Charity)',
            subtitle: 'Gave money or food to someone in need',
            isChecked: gaveSadaqah,
            isDark: isDark,
            onTap: onToggleSadaqah,
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 14),

          // Kind Deed Check
          _CharityRow(
            icon: PhosphorIcons.handshake,
            title: 'Act of Kindness / Good Word',
            subtitle: 'Helped family, smiled, or visited the sick',
            isChecked: helpedSomeone,
            isDark: isDark,
            onTap: onToggleHelpedSomeone,
          ),
        ],
      ),
    );
  }
}

class _FastChip extends StatelessWidget {
  const _FastChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: HubColors.goldAccent.withValues(alpha: 0.15),
      backgroundColor: HubColors.surfaceElevated(isDark),
      labelStyle: TextStyle(
        fontSize: 11,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected
            ? HubColors.goldAccent
            : HubColors.textSecondary(isDark),
      ),
      side: BorderSide(
        color: isSelected
            ? HubColors.goldAccent
            : HubColors.borderSubtle(isDark),
        width: 0.8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }
}

class _CharityRow extends StatelessWidget {
  const _CharityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isChecked,
    required this.isDark,
    required this.onTap,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final bool isChecked;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isChecked
                    ? HubColors.accentText(isDark).withValues(alpha: 0.15)
                    : HubColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(8),
              ),
              child: PhosphorIcon(
                icon,
                size: 16,
                color: isChecked
                    ? HubColors.accentText(isDark)
                    : HubColors.textSecondary(isDark),
              ),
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
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ],
              ),
            ),
            PhosphorIcon(
              isChecked
                  ? PhosphorIcons.checkSquareFill
                  : PhosphorIcons.square,
              size: 20,
              color: isChecked
                  ? HubColors.accentText(isDark)
                  : HubColors.textMuted(isDark),
            ),
          ],
        ),
      ),
    );
  }
}

