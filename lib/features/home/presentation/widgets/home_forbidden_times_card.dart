import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HomeForbiddenTimesCard extends ConsumerStatefulWidget {
  const HomeForbiddenTimesCard({super.key});

  @override
  ConsumerState<HomeForbiddenTimesCard> createState() =>
      _HomeForbiddenTimesCardState();
}

class _HomeForbiddenTimesCardState
    extends ConsumerState<HomeForbiddenTimesCard> {
  bool _manualExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final windows = ref.watch(homeForbiddenWindowsProvider);
    final activeForbidden = ref.watch(homeCurrentForbiddenWindowProvider);
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((v) => v.timeFormat),
    );

    if (windows.isEmpty) return const SizedBox.shrink();

    final isExpanded = activeForbidden != null || _manualExpanded;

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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderColor: activeForbidden != null
            ? HubColors.warning.withValues(alpha: 0.55)
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _manualExpanded = !_manualExpanded),
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: activeForbidden != null
                          ? HubColors.warning.withValues(
                              alpha: isDark ? 0.25 : 0.15,
                            )
                          : HubColors.surfaceElevated(isDark),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: PhosphorIcon(
                      activeForbidden != null
                          ? PhosphorIcons.warningFill
                          : PhosphorIcons.clockCountdown,
                      size: 17,
                      color: activeForbidden != null
                          ? HubColors.warning
                          : HubColors.accentText(isDark),
                    ),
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
                                    : 'Prohibited Prayer Times',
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
                              ? 'طلوع · زوال · غروب کے ۳ مکروہ اوقات'
                              : '3 makruh windows today (Tulu · Zawal · Ghurub)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 11,
                            height: isUrdu ? 1.35 : 1.2,
                            color: HubColors.textMuted(isDark),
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
                    icon: PhosphorIcon(
                      PhosphorIcons.info,
                      size: 16,
                      color: HubColors.textMuted(isDark),
                    ),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: HubColors.textMuted(isDark),
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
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
            ),
          ],
        ),
      ),
    );
  }
}

class _ForbiddenWindowRow extends StatelessWidget {
  final ForbiddenTimeWindow window;
  final String timeStr;
  final bool isActive;
  final bool isDark;
  final bool isUrdu;
  final String fontFamily;

  const _ForbiddenWindowRow({
    required this.window,
    required this.timeStr,
    required this.isActive,
    required this.isDark,
    required this.isUrdu,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isActive
                ? HubColors.warning.withValues(alpha: isDark ? 0.25 : 0.15)
                : HubColors.surfaceElevated(isDark),
            shape: BoxShape.circle,
          ),
          child: PhosphorIcon(
            isActive ? PhosphorIcons.prohibitBold : PhosphorIcons.circle,
            size: 13,
            color: isActive ? HubColors.warning : HubColors.textMuted(isDark),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                window.localizedTitle(isUrdu),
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
