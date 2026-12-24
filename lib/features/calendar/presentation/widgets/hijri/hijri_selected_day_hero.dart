import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';

/// Warm Parchment Focal Hero for the selected Hijri date.
///
/// Features zero text cutouts (`Wednesday, 23 December 2026` always renders in
/// full), clean wrapped lunar/event pills, and a pixel-uniform 3x2 Prayer Times
/// grid using `Outfit` tabular numerals.
class HijriSelectedDayHero extends ConsumerWidget {
  const HijriSelectedDayHero({
    super.key,
    required this.selectedGregorian,
    required this.selectedHijri,
  });

  final DateTime selectedGregorian;
  final HijriCalendar selectedHijri;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final font = localizedFontFamily(context);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    final daysInMonth = HijriCalendar().getDaysInMonth(
      selectedHijri.hYear,
      selectedHijri.hMonth,
    );
    final phase = lunarPhaseForHijriDay(selectedHijri.hDay, daysInMonth);
    final illuminationPct = (phase.illumination * 100).round();
    final majorEvent = majorEventForHijriDate(
      selectedHijri.hMonth,
      selectedHijri.hDay,
    );
    final whiteDay = isWhiteDay(selectedHijri.hDay);
    final sunnahFast = isSunnahMondayOrThursday(selectedGregorian);

    final hijriTitle = HijriDateFormatter.formatLong(context, selectedHijri);
    final gregorianFull = DateFormat(
      'EEEE, d MMMM yyyy',
      language,
    ).format(selectedGregorian);

    final location = ref.watch(userLocationNotifierProvider);
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((s) => s.timeFormat),
    );
    final prayerTimes = location != null
        ? ref.watch(prayerTimesForDateProvider((location, selectedGregorian)))
        : null;

    return HubEditorialCard(
      key: const ValueKey('hijri_selected_day_inspector'),
      tone: HubEditorialTone.parchment,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Sculpted Lunar Disc + Full Unclipped Hijri & Gregorian Date
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _LunarPhaseDisc(
                illumination: phase.illumination,
                isWaxing: phase.isWaxing,
                isDark: isDark,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hijriTitle,
                      style: TextStyle(
                        fontFamily: font,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: HubColors.textPrimary(isDark),
                        height: isUrdu ? 1.45 : 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      gregorianFull,
                      style: TextStyle(
                        fontFamily: font,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: HubColors.textSecondary(isDark),
                        height: isUrdu ? 1.45 : 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 2. Clean Wrapped Pills (Zero Cutouts on Any Screen Width)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoPill(
                label:
                    '${phase.label(isUrdu: isUrdu)} · ${illuminationPct.toLocalizedNumber(context)}%',
                isDark: isDark,
                highlighted: false,
              ),
              if (majorEvent != null)
                _InfoPill(
                  label: majorEvent.title(isUrdu: isUrdu),
                  isDark: isDark,
                  highlighted: true,
                ),
              if (whiteDay)
                _InfoPill(
                  label: isUrdu
                      ? 'ایامِ بیض کے روزے'
                      : 'Ayyam al-Beed (White Days)',
                  isDark: isDark,
                  highlighted: true,
                ),
              if (sunnahFast && !whiteDay)
                _InfoPill(
                  label: isUrdu ? 'سنت روزہ (پیر / جمعرات)' : 'Sunnah Fast Day',
                  isDark: isDark,
                  highlighted: false,
                ),
            ],
          ),

          if (majorEvent != null) ...[
            const SizedBox(height: 10),
            Text(
              majorEvent.description(isUrdu: isUrdu),
              style: TextStyle(
                fontFamily: font,
                fontSize: 12.5,
                color: HubColors.textSecondary(isDark),
                height: isUrdu ? 1.55 : 1.4,
              ),
            ),
          ],

          // 3. Pixel-Uniform 3x2 Prayer Times Grid
          if (prayerTimes != null) ...[
            const SizedBox(height: 14),
            Divider(
              height: 1,
              color: gold.withValues(alpha: isDark ? 0.18 : 0.16),
            ),
            const SizedBox(height: 12),
            Text(
              isUrdu
                  ? 'منتخب دن کے اوقاتِ نماز'
                  : 'Prayer Times on Selected Date',
              style: TextStyle(
                fontFamily: font,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: gold,
              ),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<bool>(
              valueListenable: RuntimeClockFontLoader.isLoaded,
              builder: (context, outfitReady, _) {
                final timeFamily = isUrdu
                    ? urduFontFamily
                    : (outfitReady
                          ? RuntimeClockFontLoader.family
                          : 'Urbanist');
                final entries = [
                  (
                    isUrdu ? 'فجر' : 'Fajr',
                    timeFormat.formatTimeWithContext(context, prayerTimes.fajr),
                  ),
                  (
                    isUrdu ? 'طلوع' : 'Sunrise',
                    timeFormat.formatTimeWithContext(
                      context,
                      prayerTimes.sunrise,
                    ),
                  ),
                  (
                    isUrdu ? 'ظہر' : 'Dhuhr',
                    timeFormat.formatTimeWithContext(
                      context,
                      prayerTimes.dhuhr,
                    ),
                  ),
                  (
                    isUrdu ? 'عصر' : 'Asr',
                    timeFormat.formatTimeWithContext(context, prayerTimes.asr),
                  ),
                  (
                    isUrdu ? 'مغرب' : 'Maghrib',
                    timeFormat.formatTimeWithContext(
                      context,
                      prayerTimes.maghrib,
                    ),
                  ),
                  (
                    isUrdu ? 'عشاء' : 'Isha',
                    timeFormat.formatTimeWithContext(context, prayerTimes.isha),
                  ),
                ];

                return GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: entries.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.9,
                  ),
                  itemBuilder: (context, index) {
                    final item = entries[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF161513)
                            : const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: HubColors.borderSubtle(isDark),
                          width: 0.8,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: font,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: HubColors.textSecondary(isDark),
                              height: isUrdu ? 1.35 : 1.15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.$2,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: timeFamily,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                fontVariations: (!isUrdu && outfitReady)
                                    ? const [FontVariation('wght', 700)]
                                    : null,
                                color: HubColors.textPrimary(isDark),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.isDark,
    required this.highlighted,
  });

  final String label;
  final bool isDark;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlighted
            ? gold.withValues(alpha: isDark ? 0.22 : 0.14)
            : (isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: highlighted
              ? gold.withValues(alpha: 0.42)
              : HubColors.borderSubtle(isDark),
          width: 0.85,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: localizedFontFamily(context),
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: highlighted ? gold : HubColors.textSecondary(isDark),
        ),
      ),
    );
  }
}

class _LunarPhaseDisc extends StatelessWidget {
  const _LunarPhaseDisc({
    required this.illumination,
    required this.isWaxing,
    required this.isDark,
  });

  final double illumination;
  final bool isWaxing;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: CustomPaint(
        painter: _LunarDiscPainter(
          illumination: illumination,
          isWaxing: isWaxing,
          isDark: isDark,
        ),
      ),
    );
  }
}

class _LunarDiscPainter extends CustomPainter {
  const _LunarDiscPainter({
    required this.illumination,
    required this.isWaxing,
    required this.isDark,
  });

  final double illumination;
  final bool isWaxing;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: r);

    final darkFace =
        isDark ? const Color(0xFF141210) : const Color(0xFF2B2620);
    final litFace = isDark ? const Color(0xFFE7CE8E) : const Color(0xFFC59F4E);

    // Outer subtle gold halo
    canvas.drawCircle(
      center,
      r + 1.2,
      Paint()
        ..color = litFace.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    canvas.drawCircle(center, r, Paint()..color = darkFace);

    final litWidth = (illumination.clamp(0.05, 1.0) * size.width);
    final litLeft = isWaxing ? size.width - litWidth : 0.0;
    canvas.drawOval(
      Rect.fromLTWH(litLeft, 0, litWidth, size.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFFF6E3AC), litFace],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LunarDiscPainter oldDelegate) =>
      oldDelegate.illumination != illumination ||
      oldDelegate.isWaxing != isWaxing ||
      oldDelegate.isDark != isDark;
}

