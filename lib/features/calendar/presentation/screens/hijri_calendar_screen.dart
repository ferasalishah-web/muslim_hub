import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/hijri/hijri_action_bar.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/hijri/hijri_milestones_card.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/hijri/hijri_month_card.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/hijri/hijri_selected_day_hero.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class HijriCalendarScreen extends ConsumerStatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  ConsumerState<HijriCalendarScreen> createState() =>
      _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends ConsumerState<HijriCalendarScreen> {
  late HijriCalendar _displayedHijriMonth;
  late DateTime _selectedGregorian;

  @override
  void initState() {
    super.initState();
    final now = clock.now();
    _selectedGregorian = DateTime(now.year, now.month, now.day);
    final correction = ref.read(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
    );
    _displayedHijriMonth = correctedHijriForGregorian(
      _selectedGregorian,
      correction,
    );
    if (!isTestBinding) {
      RuntimeClockFontLoader.ensureLoaded();
    }
  }

  void _onDaySelected(DateTime gregorianDate) {
    setState(() {
      _selectedGregorian = DateTime(
        gregorianDate.year,
        gregorianDate.month,
        gregorianDate.day,
      );
    });
  }

  void _jumpToGregorianDate(DateTime gregorianDate, HijriCorrection correction) {
    final clean = DateTime(
      gregorianDate.year,
      gregorianDate.month,
      gregorianDate.day,
    );
    final hijri = correctedHijriForGregorian(clean, correction);
    setState(() {
      _selectedGregorian = clean;
      _displayedHijriMonth = hijri;
    });
  }

  void _stepMonth(int delta) {
    final next = stepHijriMonth(
      _displayedHijriMonth.hYear,
      _displayedHijriMonth.hMonth,
      delta,
    );
    if (next.year == _displayedHijriMonth.hYear &&
        next.month == _displayedHijriMonth.hMonth) {
      return;
    }
    final correction = ref.read(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
    );
    final firstGreg = gregorianForCorrectedHijri(
      next.year,
      next.month,
      1,
      correction,
    );
    setState(() {
      _displayedHijriMonth = correctedHijriForGregorian(firstGreg, correction);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<HijriCorrection>(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
      (previous, next) {
        if (previous != next) {
          setState(() {
            _displayedHijriMonth = correctedHijriForGregorian(
              _selectedGregorian,
              next,
            );
          });
        }
      },
    );

    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final correction = ref.watch(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
    );
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final now = clock.now();
    final todayGregorian = DateTime(now.year, now.month, now.day);
    final todayHijri = correctedHijriForGregorian(todayGregorian, correction);
    final selectedHijri = correctedHijriForGregorian(
      _selectedGregorian,
      correction,
    );

    final isViewingTodayMonth =
        _displayedHijriMonth.hYear == todayHijri.hYear &&
        _displayedHijriMonth.hMonth == todayHijri.hMonth;
    final isSelectingToday =
        _selectedGregorian.year == todayGregorian.year &&
        _selectedGregorian.month == todayGregorian.month &&
        _selectedGregorian.day == todayGregorian.day;
    final showTodayChip = !isViewingTodayMonth || !isSelectingToday;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: context.loc.hijriCalendarTitle,
        palette: palette,
        showBackButton: true,
        actions: [
          if (showTodayChip)
            Center(
              child: GestureDetector(
                key: const ValueKey('hijri_jump_today_button'),
                onTap: () => _jumpToGregorianDate(todayGregorian, correction),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF221F1A)
                        : const Color(0xFFF3EDE2),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: gold.withValues(alpha: 0.32),
                      width: 0.85,
                    ),
                  ),
                  child: Text(
                    context.loc.hijriToday,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: gold,
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: context.loc.hijriCorrection,
            icon: Icon(
              HubIcons.ramadan,
              size: 20,
              color: palette.title,
            ),
            onPressed: () => showHijriCorrectionModalSheet(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            physics: kHubScrollPhysics,
            padding: EdgeInsets.fromLTRB(
              14,
              10,
              14,
              quranPlayerAwareBottomPadding(
                context,
                playerVisible: playerVisible,
              ) +
                  16,
            ),
            children: [
              // 1. Unified Month Header + 7-Col Grid + Harmonized Distinct Legend
              HijriMonthCard(
                displayedMonth: _displayedHijriMonth,
                todayHijri: todayHijri,
                selectedGregorian: _selectedGregorian,
                hijriCorrection: correction,
                canGoPrevious: canStepHijriMonth(
                  _displayedHijriMonth.hYear,
                  _displayedHijriMonth.hMonth,
                  -1,
                ),
                canGoNext: canStepHijriMonth(
                  _displayedHijriMonth.hYear,
                  _displayedHijriMonth.hMonth,
                  1,
                ),
                onPreviousMonth: () => _stepMonth(-1),
                onNextMonth: () => _stepMonth(1),
                onDaySelected: _onDaySelected,
                onCorrectionTap: () => showHijriCorrectionModalSheet(context),
              ),

              const SizedBox(height: 12),

              // 2. Warm Parchment Selected Day Hero + 3x2 Uniform Prayer Times
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: HijriSelectedDayHero(
                  key: ValueKey(
                    'hijri_hero_${_selectedGregorian.year}_${_selectedGregorian.month}_${_selectedGregorian.day}',
                  ),
                  selectedGregorian: _selectedGregorian,
                  selectedHijri: selectedHijri,
                ),
              ),

              const SizedBox(height: 12),

              // 3. Upcoming Sacred Milestones (2-line safe, zero cutouts)
              HijriMilestonesCard(
                todayGregorian: todayGregorian,
                hijriCorrection: correction,
                onJumpToDate: (date) => _jumpToGregorianDate(date, correction),
              ),

              const SizedBox(height: 14),

              // 4. Unified Adaptive Bottom Action Bar
              HijriActionBar(
                selectedGregorian: _selectedGregorian,
                onJumpToDate: (date) => _jumpToGregorianDate(date, correction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
