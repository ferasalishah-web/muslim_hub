import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Always-open Prohibited Prayer Times card (Sunrise · Noon · Sunset) built on
/// Muslim Hub's unified Design System with zero collapse arrows or text cutouts.
class HomeForbiddenTimesCard extends ConsumerWidget {
  const HomeForbiddenTimesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final windows = ref.watch(homeForbiddenWindowsProvider);
    final activeForbidden = ref.watch(homeCurrentForbiddenWindowProvider);
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((v) => v.timeFormat),
    );

    if (windows.isEmpty) return const SizedBox.shrink();

    String formatTime(DateTime time) {
      return timeFormat == TimeFormatOption.twentyFourHour
          ? DateFormat('HH:mm').format(time)
          : DateFormat('h:mm a').format(time);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubCard(
        key: const ValueKey('home-forbidden-times-card'),
        borderRadius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        borderColor: activeForbidden != null
            ? HubColors.warning.withValues(alpha: 0.55)
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HubIconBadge(
                  icon: activeForbidden != null
                      ? PhosphorIcons.warningFill
                      : HubIcons.timings,
                  size: 36,
                  iconSize: 18,
                  color: activeForbidden != null ? HubColors.warning : null,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              isUrdu
                                  ? 'ممنوعہ اوقاتِ نماز'
                                  : 'Prohibited Times',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                height: isUrdu ? 1.45 : 1.2,
                                color: HubColors.textPrimary(isDark),
                              ),
                            ),
                          ),
                          if (activeForbidden != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: HubColors.warning.withValues(
                                  alpha: isDark ? 0.22 : 0.14,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isUrdu ? 'ابھی جاری ہے' : 'Active Now',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: HubColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        isUrdu
                            ? 'طلوع · زوال · غروب'
                            : 'Sunrise · Noon · Sunset',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 11.5,
                          height: isUrdu ? 1.35 : 1.2,
                          color: HubColors.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: isUrdu ? 'تفصیل دیکھیں' : 'Prayer Times Details',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  icon: Icon(
                    HubIcons.version,
                    size: 17,
                    color: HubColors.textMuted(isDark),
                  ),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              height: 1,
              thickness: 0.8,
              color: HubColors.borderSubtle(isDark),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < windows.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 14,
                  thickness: 0.8,
                  color: HubColors.borderSubtle(isDark),
                ),
              _ForbiddenWindowRow(
                window: windows[i],
                windowIndex: i,
                timeStr:
                    '${formatTime(windows[i].start)} – ${formatTime(windows[i].end)}',
                isActive: windows[i] == activeForbidden,
                isDark: isDark,
                isUrdu: isUrdu,
                fontFamily: fontFamily,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ForbiddenWindowRow extends StatelessWidget {
  final ForbiddenTimeWindow window;
  final int windowIndex;
  final String timeStr;
  final bool isActive;
  final bool isDark;
  final bool isUrdu;
  final String fontFamily;

  const _ForbiddenWindowRow({
    required this.window,
    required this.windowIndex,
    required this.timeStr,
    required this.isActive,
    required this.isDark,
    required this.isUrdu,
    required this.fontFamily,
  });

  PhosphorIconData get _solarIcon => switch (windowIndex) {
        0 => PhosphorIcons.sunHorizon,
        1 => PhosphorIcons.sun,
        _ => PhosphorIcons.sunDim,
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isActive
                ? HubColors.warning.withValues(alpha: isDark ? 0.25 : 0.15)
                : HubDesignTokens.iconSurface(isDark),
            shape: BoxShape.circle,
          ),
          child: PhosphorIcon(
            isActive ? PhosphorIcons.prohibitBold : _solarIcon,
            size: 13,
            color: isActive
                ? HubColors.warning
                : HubDesignTokens.iconForeground(isDark),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                window.localizedTitle(isUrdu),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  height: isUrdu ? 1.45 : 1.2,
                  color: isActive
                      ? HubColors.warning
                      : HubColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                window.localizedSubtitle(isUrdu),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  height: isUrdu ? 1.35 : 1.2,
                  color: HubColors.textMuted(isDark),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          timeStr,
          style: TextStyle(
            fontFamily: 'Urbanist',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isActive
                ? HubColors.warning
                : HubColors.textSecondary(isDark),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
