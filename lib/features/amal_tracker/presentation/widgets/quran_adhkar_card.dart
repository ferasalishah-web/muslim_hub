import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_counter_field.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:muslim_hub/features/quran/presentation/screens/read_quran_home_screen.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class QuranAdhkarCard extends StatelessWidget {
  const QuranAdhkarCard({
    super.key,
    required this.quranAdhkar,
    required this.onChanged,
  });

  final QuranAdhkarState quranAdhkar;
  final ValueChanged<QuranAdhkarState> onChanged;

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
                  'Qur\'an & Daily Adhkar',
                  style: HubTypography.cardTitle(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              PhosphorIcon(
                PhosphorIcons.bookOpenTextFill,
                size: 18,
                color: HubColors.accentText(isDark),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Quran Pages Counter Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Qur\'an Tilawat',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      'Pages read today',
                      style: TextStyle(
                        fontSize: 11,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              HubCounterField(
                value: quranAdhkar.pagesReadToday,
                unit: 'pgs',
                onChanged: (count) =>
                    onChanged(quranAdhkar.copyWith(pagesReadToday: count)),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Shortcut to open Quran
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (ctx) => ReadQuranHomeScreen(
                      onBack: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                );
              },
              icon: PhosphorIcon(
                PhosphorIcons.arrowRight,
                size: 14,
                color: HubColors.accentText(isDark),
              ),
              label: Text(
                'Open Holy Qur\'an',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: HubColors.accentText(isDark),
                ),
              ),
            ),
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 16),

          // Morning Adhkar Check
          _CheckRow(
            icon: PhosphorIcons.sun,
            title: 'Morning Adhkar (Hisn al-Muslim)',
            subtitle: 'Protection and remembrance at dawn',
            isChecked: quranAdhkar.morningAdhkar,
            isDark: isDark,
            onChanged: (v) =>
                onChanged(quranAdhkar.copyWith(morningAdhkar: v)),
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 16),

          // Evening Adhkar Check
          _CheckRow(
            icon: PhosphorIcons.moon,
            title: 'Evening Adhkar (Hisn al-Muslim)',
            subtitle: 'Protection and praise at dusk',
            isChecked: quranAdhkar.eveningAdhkar,
            isDark: isDark,
            onChanged: (v) =>
                onChanged(quranAdhkar.copyWith(eveningAdhkar: v)),
          ),

          Divider(color: HubColors.borderSubtle(isDark), height: 16),

          // Surah Mulk Check
          _CheckRow(
            icon: PhosphorIcons.shieldCheck,
            title: 'Surah Al-Mulk',
            subtitle: 'Recited before sleep for grave protection',
            isChecked: quranAdhkar.surahMulk,
            isDark: isDark,
            onChanged: (v) => onChanged(quranAdhkar.copyWith(surahMulk: v)),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isChecked,
    required this.isDark,
    required this.onChanged,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final bool isChecked;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!isChecked),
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

