import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/hijri_calendar_sections.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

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
            TextButton(
              key: const ValueKey('hijri_jump_today_button'),
              onPressed: () => _jumpToGregorianDate(todayGregorian, correction),
              style: TextButton.styleFrom(
                foregroundColor: HubColors.sagePrimary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 36),
              ),
              child: Text(
                context.loc.hijriToday,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          IconButton(
            tooltip: context.loc.hijriCorrection,
            icon: PhosphorIcon(
              PhosphorIcons.moonStarsBold,
              size: 20,
              color: palette.title,
            ),
            onPressed: () => showHijriCorrectionModalSheet(context),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            physics: kHubScrollPhysics,
            padding: EdgeInsets.fromLTRB(
              12,
              10,
              12,
              quranPlayerAwareBottomPadding(
                context,
                playerVisible: playerVisible,
              ),
            ),
            children: [
              HijriMonthHeaderCard(
                hijriMonth: _displayedHijriMonth,
                hijriCorrection: correction,
                palette: palette,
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
                onPrevious: () => _stepMonth(-1),
                onNext: () => _stepMonth(1),
                onCorrectionTap: () => showHijriCorrectionModalSheet(context),
              ),
              const SizedBox(height: 10),
              HijriCalendarGridCard(
                displayedMonth: _displayedHijriMonth,
                todayHijri: todayHijri,
                selectedGregorian: _selectedGregorian,
                hijriCorrection: correction,
                palette: palette,
                onDaySelected: _onDaySelected,
                onPreviousMonth: () => _stepMonth(-1),
                onNextMonth: () => _stepMonth(1),
              ),
              const SizedBox(height: 12),
              HijriSelectedDayInspectorCard(
                selectedGregorian: _selectedGregorian,
                selectedHijri: selectedHijri,
                palette: palette,
              ),
              const SizedBox(height: 12),
              HijriUpcomingMilestonesCard(
                todayGregorian: todayGregorian,
                hijriCorrection: correction,
                palette: palette,
                onJumpToDate: (date) => _jumpToGregorianDate(date, correction),
              ),
              const SizedBox(height: 12),
              HijriQuickActionsRow(
                selectedGregorian: _selectedGregorian,
                hijriCorrection: correction,
                palette: palette,
                onJumpToDate: (date) => _jumpToGregorianDate(date, correction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
