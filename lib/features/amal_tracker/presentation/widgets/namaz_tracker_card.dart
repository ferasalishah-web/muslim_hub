import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class NamazTrackerCard extends ConsumerWidget {
  const NamazTrackerCard({
    super.key,
    required this.farzPrayers,
    required this.onStatusChange,
  });

  final Map<String, PrayerLogStatus> farzPrayers;
  final void Function(String prayerName, PrayerLogStatus status) onStatusChange;

  DateTime? _scheduledTimeFor(PrayerTimes? times, String prayerName) {
    if (times == null) return null;
    return switch (prayerName) {
      'Fajr' => times.fajr,
      'Dhuhr' => times.dhuhr,
      'Asr' => times.asr,
      'Maghrib' => times.maghrib,
      'Isha' => times.isha,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final selectedDate = ref.watch(selectedAmalDateProvider);
    final location = ref.watch(userLocationNotifierProvider);
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((s) => s.timeFormat),
    );
    final dateOnly = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final prayerTimes = location != null
        ? ref.watch(prayerTimesForDateProvider((location, dateOnly)))
        : null;

    final completedCount =
        farzPrayers.values.where((s) => s != PrayerLogStatus.none).length;
    final allDone = completedCount == 5;
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    return HubCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu ? 'پانچ فرض نمازیں' : 'Five Obligatory Prayers',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HubTypography.cardTitle(isDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isUrdu
                          ? 'فوری لاگ کے لیے ٹیپ کریں · مزید کے لیے ⋯'
                          : 'Tap once to log · tap ⋯ for Masjid or Qadha',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 11.5,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: allDone
                      ? gold.withValues(alpha: isDark ? 0.20 : 0.14)
                      : (isDark
                            ? const Color(0xFF221F1A)
                            : const Color(0xFFF3EDE2)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isUrdu
                      ? '${completedCount.toLocalizedNumber(context)}/۵ مکمل'
                      : '$completedCount/5 Logged',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: gold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          for (var i = 0; i < AmalLogics.prayerNames.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            Builder(
              builder: (context) {
                final name = AmalLogics.prayerNames[i];
                final scheduled = _scheduledTimeFor(prayerTimes, name);
                final formattedTime = scheduled != null
                    ? timeFormat.formatTimeWithContext(context, scheduled)
                    : null;
                return _PrayerItemRow(
                  name: name,
                  arabicName: AmalLogics.prayerArabicNames[name] ?? '',
                  scheduledTime: formattedTime,
                  status: farzPrayers[name] ?? PrayerLogStatus.none,
                  isDark: isDark,
                  onQuickToggle: () {
                    final current = farzPrayers[name] ?? PrayerLogStatus.none;
                    final next = current == PrayerLogStatus.none
                        ? PrayerLogStatus.alone
                        : PrayerLogStatus.none;
                    if (!isTestBinding) HapticFeedback.lightImpact();
                    onStatusChange(name, next);
                  },
                  onStatusSelected: (status) => onStatusChange(name, status),
                );
              },
            ),
          ],

          // Serene 5/5 Completion Celebration Banner (Goal-Gradient Effect)
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: allDone
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF221F1A)
                            : const Color(0xFFF5EFE4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: gold.withValues(alpha: isDark ? 0.36 : 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: gold,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isUrdu
                                  ? 'ماشاءاللہ! آج کی پانچوں فرض نمازیں مکمل ہو گئیں۔'
                                  : 'MashaAllah! All 5 obligatory prayers fulfilled today.',
                              style: TextStyle(
                                fontFamily: localizedFontFamily(context),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: HubColors.textPrimary(isDark),
                                height: isUrdu ? 1.45 : 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _PrayerItemRow extends StatelessWidget {
  const _PrayerItemRow({
    required this.name,
    required this.arabicName,
    required this.scheduledTime,
    required this.status,
    required this.isDark,
    required this.onQuickToggle,
    required this.onStatusSelected,
  });

  final String name;
  final String arabicName;
  final String? scheduledTime;
  final PrayerLogStatus status;
  final bool isDark;
  final VoidCallback onQuickToggle;
  final ValueChanged<PrayerLogStatus> onStatusSelected;

  void _showModal(BuildContext context) {
    HubBottomSheet.show<void>(
      context: context,
      title: 'Log $name Prayer',
      subtitle: arabicName,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.md,
          HubSpacing.lg,
          HubSpacing.xl,
        ),
        child: HubSheetGroupCard(
          children: [
            HubSheetActionTile(
              icon: PhosphorIcons.users,
              title: 'In Congregation (Masjid)',
              subtitle: 'Earned 27x reward',
              selected: status == PrayerLogStatus.jamaat,
              onTap: () {
                Navigator.pop(context);
                onStatusSelected(PrayerLogStatus.jamaat);
              },
            ),
            HubSheetActionTile(
              icon: PhosphorIcons.house,
              title: 'Prayed on Time (Home)',
              subtitle: 'Fulfilled on time',
              selected: status == PrayerLogStatus.alone,
              onTap: () {
                Navigator.pop(context);
                onStatusSelected(PrayerLogStatus.alone);
              },
            ),
            HubSheetActionTile(
              icon: PhosphorIcons.clockCounterClockwise,
              title: 'Late / Qadha',
              subtitle: 'Prayed after prescribed time',
              selected: status == PrayerLogStatus.qadha,
              onTap: () {
                Navigator.pop(context);
                onStatusSelected(PrayerLogStatus.qadha);
              },
            ),
            if (status != PrayerLogStatus.none)
              HubSheetActionTile(
                icon: PhosphorIcons.xCircle,
                title: 'Clear Status',
                subtitle: 'Reset this prayer log',
                isDestructive: true,
                showChevron: false,
                onTap: () {
                  Navigator.pop(context);
                  onStatusSelected(PrayerLogStatus.none);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLogged = status != PrayerLogStatus.none;
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final checkFg = isDark ? const Color(0xFF161513) : Colors.white;

    String? badgeLabel;
    HubBadgeType badgeType = HubBadgeType.neutral;
    if (status == PrayerLogStatus.jamaat) {
      badgeLabel = 'Masjid';
      badgeType = HubBadgeType.success;
    } else if (status == PrayerLogStatus.alone) {
      badgeLabel = 'On Time';
      badgeType = HubBadgeType.success;
    } else if (status == PrayerLogStatus.qadha) {
      badgeLabel = 'Qadha';
      badgeType = HubBadgeType.warning;
    }

    return Material(
      color: isLogged
          ? (isDark ? const Color(0xFF221F1A) : const Color(0xFFF7F2E7))
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onQuickToggle,
        onLongPress: () => _showModal(context),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              // Animated Antique Gold Checkmark Circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isLogged ? gold : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isLogged
                        ? gold
                        : HubColors.textMuted(isDark).withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: isLogged
                    ? Icon(Icons.check_rounded, size: 15, color: checkFg)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          arabicName,
                          style: TextStyle(
                            fontFamily: HubTypography.arabicFontFamily,
                            fontFamilyFallback:
                                HubTypography.arabicFontFallback,
                            fontSize: 16,
                            height: 1.25,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                    if (scheduledTime != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        scheduledTime!,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (badgeLabel != null) ...[
                HubBadge(label: badgeLabel, type: badgeType),
                const SizedBox(width: 4),
              ],
              IconButton(
                tooltip: 'Prayer options',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                onPressed: () => _showModal(context),
                icon: Icon(
                  Icons.more_horiz_rounded,
                  size: 18,
                  color: HubColors.textMuted(isDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
