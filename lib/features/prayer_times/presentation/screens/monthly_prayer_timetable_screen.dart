import 'package:adhan/adhan.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_sub_page_bar.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/monthly_timetable_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/all_prayers_daily_card.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/monthly_prayer_filter_bar.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/single_prayer_daily_card.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hijri/hijri_calendar.dart';

class MonthlyPrayerTimetableArgs {
  final UserLocation location;
  final DateTime? initialDate;
  final Prayer? initialPrayer;

  const MonthlyPrayerTimetableArgs({
    required this.location,
    this.initialDate,
    this.initialPrayer,
  });
}

/// Dedicated Quiet-Luxury Monthly Prayer Schedule Sub-Page.
class MonthlyPrayerTimetableScreen extends ConsumerStatefulWidget {
  final UserLocation location;
  final DateTime initialDate;
  final Prayer? initialPrayer;

  MonthlyPrayerTimetableScreen({
    super.key,
    required this.location,
    DateTime? initialDate,
    this.initialPrayer = Prayer.fajr,
  }) : initialDate = initialDate ?? clock.now();

  @override
  ConsumerState<MonthlyPrayerTimetableScreen> createState() =>
      _MonthlyPrayerTimetableScreenState();
}

class _MonthlyPrayerTimetableScreenState
    extends ConsumerState<MonthlyPrayerTimetableScreen> {
  late DateTime _displayedMonth;
  late Prayer? _selectedPrayer;
  final ScrollController _scrollController = ScrollController();

  static final DateTime minSupportedDate = DateTime(2000, 1, 1);
  static final DateTime maxSupportedDate = DateTime(2077, 12, 31);

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      1,
    );
    _selectedPrayer = widget.initialPrayer;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToTodayIfVisible();
    });
  }

  @override
  void didUpdateWidget(covariant MonthlyPrayerTimetableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPrayer != oldWidget.initialPrayer) {
      setState(() {
        _selectedPrayer = widget.initialPrayer;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTodayIfVisible() {
    final now = clock.now();
    if (now.year == _displayedMonth.year && now.month == _displayedMonth.month) {
      final dayIndex = now.day - 1;
      final estimatedItemHeight = _selectedPrayer == null ? 104.0 : 88.0;
      if (_scrollController.hasClients) {
        final targetOffset = (dayIndex * estimatedItemHeight).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  void _jumpToToday() {
    final now = clock.now();
    setState(() {
      _displayedMonth = DateTime(now.year, now.month, 1);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToTodayIfVisible();
    });
  }

  Future<void> _pickMonthAndYear() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final picked = await showDatePicker(
      context: context,
      initialDate: _displayedMonth,
      firstDate: minSupportedDate,
      lastDate: maxSupportedDate,
      initialDatePickerMode: DatePickerMode.year,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme(
              brightness: isDark ? Brightness.dark : Brightness.light,
              primary: HubColors.sagePrimary,
              onPrimary: Colors.white,
              surface: HubColors.surface(isDark),
              onSurface: HubColors.textPrimary(isDark),
              secondary: HubColors.sageAccent,
              onSecondary: Colors.white,
              error: HubColors.error,
              onError: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: HubColors.surface(isDark),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final newMonth = DateTime(picked.year, picked.month, 1);
      final monthTitle = DateFormat('MMMM yyyy').format(newMonth);
      setState(() {
        _displayedMonth = newMonth;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final dayIndex = picked.day - 1;
        final estimatedItemHeight = _selectedPrayer == null ? 104.0 : 88.0;
        if (_scrollController.hasClients) {
          final targetOffset = (dayIndex * estimatedItemHeight).clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );
          _scrollController.animateTo(
            targetOffset,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
          );
        }
      });
      if (mounted) {
        showHubToast(
          context,
          isUrdu ? '$monthTitle کے اوقات' : 'Showing schedule for $monthTitle',
          type: HubToastType.info,
        );
      }
    }
  }

  void _previousMonth() {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final target = DateTime(
      _displayedMonth.year,
      _displayedMonth.month - 1,
      1,
    );
    if (target.isBefore(minSupportedDate)) {
      showHubToast(
        context,
        isUrdu ? 'کم از کم حد سال 2000 ہے' : 'Earliest available year is 2000',
        type: HubToastType.warning,
      );
      return;
    }
    setState(() {
      _displayedMonth = target;
    });
  }

  void _nextMonth() {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final target = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      1,
    );
    if (target.isAfter(maxSupportedDate)) {
      showHubToast(
        context,
        isUrdu ? 'زیادہ سے زیادہ حد سال 2077 ہے' : 'Latest available year is 2077',
        type: HubToastType.warning,
      );
      return;
    }
    setState(() {
      _displayedMonth = target;
    });
  }

  void _selectPrayer(Prayer? prayer) {
    if (_selectedPrayer == prayer) return;
    setState(() {
      _selectedPrayer = prayer;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);

    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final today = clock.now();
    final isCurrentMonth =
        today.year == _displayedMonth.year && today.month == _displayedMonth.month;

    final monthTitle = DateFormat('MMMM yyyy').format(_displayedMonth);

    // Reference Day 1 times for astronomical solar drift calculations
    final day1Times = ref.watch(
      prayerTimesForDateProvider((
        widget.location,
        DateTime(_displayedMonth.year, _displayedMonth.month, 1),
      )),
    );

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubSubPageBar(
        title: isUrdu ? 'نماز شیڈول' : 'Prayer Schedule',
        trailing: IconButton(
          onPressed: _pickMonthAndYear,
          icon: PhosphorIcon(
            PhosphorIcons.calendarDots,
            size: 22,
            color: HubColors.sagePrimary,
          ),
          tooltip: isUrdu ? 'مہینہ اور سال منتخب کریں' : 'Select Month/Year',
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Month & Location Navigator Bar (Reusing HubCard)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HubSpacing.lg,
                vertical: HubSpacing.xs,
              ),
              child: HubCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: HubSpacing.xxs,
                  vertical: HubSpacing.xxs,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _previousMonth,
                      icon: PhosphorIcon(
                        PhosphorIcons.caretLeft,
                        size: 20,
                        color: HubColors.textPrimary(isDark),
                      ),
                      tooltip: isUrdu ? 'پچھلا مہینہ' : 'Previous Month',
                    ),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _jumpToToday,
                          borderRadius:
                              BorderRadius.circular(HubSpacing.radiusMd),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: HubSpacing.compact,
                              vertical: HubSpacing.xxs,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$monthTitle${widget.location.city != null ? " • ${widget.location.city}" : ""}',
                                  textAlign: TextAlign.center,
                                  style: HubTypography.subPageTitle(isDark).copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    PhosphorIcon(
                                      isCurrentMonth
                                          ? PhosphorIcons.sunHorizon
                                          : PhosphorIcons.calendarCheck,
                                      size: 12.5,
                                      color: HubColors.sagePrimary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        isCurrentMonth
                                            ? (isUrdu
                                                ? 'آج کی تاریخ پر جائیں'
                                                : 'Focus today\'s times')
                                            : (isUrdu
                                                ? 'آج کے مہینے پر واپس جائیں'
                                                : 'Return to today'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: HubTypography.caption(isDark)
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: HubColors.sagePrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _nextMonth,
                      icon: PhosphorIcon(
                        PhosphorIcons.caretRight,
                        size: 20,
                        color: HubColors.textPrimary(isDark),
                      ),
                      tooltip: isUrdu ? 'اگلا مہینہ' : 'Next Month',
                    ),
                  ],
                ),
              ),
            ),

            // 2. Canonical Segmented Prayer Tabs
            MonthlyPrayerFilterBar(
              selectedPrayer: _selectedPrayer,
              onSelectPrayer: _selectPrayer,
              isDark: isDark,
              isUrdu: isUrdu,
              palette: palette,
            ),

            // 3. Days Schedule List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                physics: kHubScrollPhysics,
                padding: const EdgeInsets.fromLTRB(
                  HubSpacing.lg,
                  HubSpacing.xxs,
                  HubSpacing.lg,
                  HubSpacing.xlCompact,
                ),
                itemCount: daysInMonth,
                itemBuilder: (context, index) {
                  final dayNumber = index + 1;
                  final date = DateTime(
                    _displayedMonth.year,
                    _displayedMonth.month,
                    dayNumber,
                  );
                  final isCurrentDay = today.year == date.year &&
                      today.month == date.month &&
                      today.day == date.day;

                  final times = ref.watch(
                    prayerTimesForDateProvider((widget.location, date)),
                  );
                  HijriCalendar? hijri;
                  try {
                    hijri = HijriCalendar.fromDate(date);
                  } catch (_) {
                    hijri = null;
                  }

                  final card = _selectedPrayer != null
                      ? SinglePrayerDailyCard(
                          date: date,
                          times: times,
                          prayer: _selectedPrayer!,
                          day1Times: day1Times,
                          hijri: hijri,
                          isCurrentDay: isCurrentDay,
                          isDark: isDark,
                          isUrdu: isUrdu,
                          settings: settings,
                          windowInfo: MonthlyTimetableLogic.getPrayerWindowInfo(
                            context,
                            _selectedPrayer!,
                            times,
                            settings,
                            isUrdu,
                          ),
                          prayerTime: MonthlyTimetableLogic.getPrayerTime(times, _selectedPrayer!),
                        )
                      : AllPrayersDailyCard(
                          date: date,
                          times: times,
                          hijri: hijri,
                          isCurrentDay: isCurrentDay,
                          isDark: isDark,
                          isUrdu: isUrdu,
                          settings: settings,
                        );

                  return card
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 220),
                        delay: Duration(milliseconds: (index * 12).clamp(0, 180)),
                      )
                      .slideY(
                        begin: 0.03,
                        end: 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                      );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
