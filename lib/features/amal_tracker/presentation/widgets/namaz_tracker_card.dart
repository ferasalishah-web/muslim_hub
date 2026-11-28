import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class NamazTrackerCard extends StatelessWidget {
  const NamazTrackerCard({
    super.key,
    required this.farzPrayers,
    required this.onStatusChange,
  });

  final Map<String, PrayerLogStatus> farzPrayers;
  final void Function(String prayerName, PrayerLogStatus status) onStatusChange;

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
                  'Five Obligatory Prayers',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HubTypography.cardTitle(isDark),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${farzPrayers.values.where((s) => s != PrayerLogStatus.none).length}/5 Logged',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: HubColors.accentText(isDark),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          for (final name in AmalLogics.prayerNames) ...[
            _PrayerItemRow(
              name: name,
              arabicName: AmalLogics.prayerArabicNames[name] ?? '',
              status: farzPrayers[name] ?? PrayerLogStatus.none,
              isDark: isDark,
              onStatusSelected: (status) => onStatusChange(name, status),
            ),
            if (name != AmalLogics.prayerNames.last)
              Divider(
                color: HubColors.borderSubtle(isDark),
                height: 16,
              ),
          ],
        ],
      ),
    );
  }
}

class _PrayerItemRow extends StatelessWidget {
  const _PrayerItemRow({
    required this.name,
    required this.arabicName,
    required this.status,
    required this.isDark,
    required this.onStatusSelected,
  });

  final String name;
  final String arabicName;
  final PrayerLogStatus status;
  final bool isDark;
  final ValueChanged<PrayerLogStatus> onStatusSelected;

  void _showModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: HubColors.surface(isDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(HubSpacing.radiusCard)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg, vertical: HubSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: HubColors.border(isDark),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Log $name ($arabicName) Prayer',
                  style: HubTypography.cardTitle(isDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                _OptionTile(
                  icon: PhosphorIcons.usersFill,
                  title: 'In Congregation (Masjid)',
                  subtitle: 'Earned 27x reward',
                  color: HubColors.accentText(isDark),
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    onStatusSelected(PrayerLogStatus.jamaat);
                  },
                ),
                _OptionTile(
                  icon: PhosphorIcons.houseFill,
                  title: 'Prayed on Time (Home)',
                  subtitle: 'Fulfilled on time',
                  color: HubColors.sageAccent,
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    onStatusSelected(PrayerLogStatus.alone);
                  },
                ),
                _OptionTile(
                  icon: PhosphorIcons.clockCounterClockwiseFill,
                  title: 'Late / Qadha',
                  subtitle: 'Prayed after prescribed time',
                  color: HubColors.goldAccent,
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    onStatusSelected(PrayerLogStatus.qadha);
                  },
                ),
                if (status != PrayerLogStatus.none)
                  _OptionTile(
                    icon: PhosphorIcons.xCircle,
                    title: 'Clear Status',
                    subtitle: 'Reset this prayer',
                    color: HubColors.error,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(bottomSheetContext);
                      onStatusSelected(PrayerLogStatus.none);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final (String? badgeLabel, badgeType, icon) = switch (status) {
      PrayerLogStatus.jamaat => (
          'In Masjid',
          HubBadgeType.success,
          PhosphorIcons.usersFill
        ),
      PrayerLogStatus.alone => (
          'On Time',
          HubBadgeType.success,
          PhosphorIcons.houseFill
        ),
      PrayerLogStatus.qadha => (
          'Qadha',
          HubBadgeType.warning,
          PhosphorIcons.clockCounterClockwise
        ),
      PrayerLogStatus.none => (
          null,
          HubBadgeType.neutral,
          PhosphorIcons.circle
        ),
    };

    return InkWell(
      onTap: () => _showModal(context),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            PhosphorIcon(
              icon,
              size: 20,
              color: status == PrayerLogStatus.none
                  ? HubColors.textMuted(isDark)
                  : badgeType == HubBadgeType.warning
                      ? (isDark ? const Color(0xFFFBBF24) : HubColors.goldAccent)
                      : HubColors.accentText(isDark),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Text(
              arabicName,
              style: TextStyle(
                fontFamily: HubTypography.arabicFontFamily,
                fontSize: 14,
                color: HubColors.textMuted(isDark),
              ),
            ),
            const Spacer(),
            if (badgeLabel != null)
              HubBadge(
                label: badgeLabel,
                type: badgeType,
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: PhosphorIcon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: HubColors.textPrimary(isDark),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 11,
          color: HubColors.textSecondary(isDark),
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

