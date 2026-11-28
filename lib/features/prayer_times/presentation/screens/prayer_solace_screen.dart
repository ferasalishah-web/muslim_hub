import 'dart:io';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/scene_artwork.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';
import 'package:muslim_hub/data/services/prayer_artwork_cache_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/monthly_prayer_timetable_sheet.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_daily_wisdom_card.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_hero_and_switcher_widgets.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_rakats_and_guidance_cards.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_solar_timeline_card.dart';

class PrayerSolaceArgs {
  final Prayer prayer;
  final DateTime date;

  const PrayerSolaceArgs({required this.prayer, required this.date});
}

class PrayerSolaceScreen extends ConsumerStatefulWidget {
  final PrayerSolaceArgs args;

  const PrayerSolaceScreen({super.key, required this.args});

  @override
  ConsumerState<PrayerSolaceScreen> createState() => _PrayerSolaceScreenState();
}

class _PrayerSolaceScreenState extends ConsumerState<PrayerSolaceScreen> {
  File? _cachedWallpaper;
  late Prayer _currentPrayer;

  @override
  void initState() {
    super.initState();
    _currentPrayer = widget.args.prayer;
    _loadPermanentArtwork();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final p in [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ]) {
      precacheImage(AssetImage(PrayerSolaceLogic.getPrayerAsset(p)), context);
    }
  }

  void _selectPrayer(Prayer prayer) {
    if (_currentPrayer == prayer) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentPrayer = prayer;
    });
    precacheImage(
      AssetImage(PrayerSolaceLogic.getPrayerAsset(_currentPrayer)),
      context,
    );
    _loadPermanentArtwork();
  }

  Future<void> _loadPermanentArtwork() async {
    final type = PrayerSolaceLogic.getThumbnailType(_currentPrayer);
    final cacheService = ref.read(prayerArtworkCacheServiceProvider);
    final local = await cacheService.getLocalImageFile(type);
    if (mounted && local != null) {
      setState(() {
        _cachedWallpaper = local;
      });
    }
  }

  DateTime? _getPrayerStartTime(PrayerTimes? times, Prayer prayer) {
    if (times == null) return null;
    return switch (prayer) {
      Prayer.fajr => times.fajr,
      Prayer.sunrise => times.sunrise,
      Prayer.dhuhr => times.dhuhr,
      Prayer.asr => times.asr,
      Prayer.maghrib => times.maghrib,
      Prayer.isha => times.isha,
      _ => null,
    };
  }

  DateTime? _getPrayerEndTime(PrayerTimes? times, Prayer prayer) {
    if (times == null) return null;
    return switch (prayer) {
      Prayer.fajr => times.sunrise,
      Prayer.sunrise => times.dhuhr,
      Prayer.dhuhr => times.asr,
      Prayer.asr => times.maghrib,
      Prayer.maghrib => times.isha,
      Prayer.isha => times.fajr.add(const Duration(days: 1)),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final location = ref.watch(userLocationNotifierProvider);
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final timeFormat = settings.timeFormat;

    final date = widget.args.date;
    final prayer = _currentPrayer;

    final prayerTimes = location != null
        ? ref.watch(prayerTimesForDateProvider((location, date)))
        : null;

    final startTime = _getPrayerStartTime(prayerTimes, prayer);
    final endTime = _getPrayerEndTime(prayerTimes, prayer);
    final endTarget = PrayerSolaceLogic.getEndTargetName(prayer, isUrdu);

    final wisdom = PrayerDailyWisdomCatalog.getDailyWisdom(prayer, date);
    final fallbackScene = PrayerSolaceLogic.getFallbackScene(prayer);
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      body: CustomScrollView(
        physics: kHubScrollPhysics,
        slivers: [
          SliverAppBar(
            expandedHeight: 310,
            pinned: true,
            stretch: true,
            backgroundColor: HubColors.surface(isDark),
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
            actions: [
              if (location != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.calendar_month_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                        tooltip: isUrdu ? 'ماہانہ شیڈول' : 'Monthly Schedule',
                        onPressed: () => showMonthlyPrayerTimetableSheet(
                          context,
                          location: location,
                          initialDate: date,
                          initialPrayer: prayer,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  SceneArtwork(scene: fallbackScene),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      fit: StackFit.expand,
                      children: [
                        ...previousChildren,
                        ?currentChild,
                      ],
                    ),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: Image.asset(
                      PrayerSolaceLogic.getPrayerAsset(prayer),
                      key: ValueKey('solace_art_${prayer.name}'),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, error, stackTrace) =>
                          _cachedWallpaper != null
                              ? Image.file(
                                  _cachedWallpaper!,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const SizedBox.shrink(),
                                )
                              : const SizedBox.shrink(),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.35, 0.70, 1.0],
                        colors: [
                          HubColors.offBlack.withValues(alpha: 0.45),
                          Colors.transparent,
                          HubColors.offBlack.withValues(alpha: 0.50),
                          HubColors.offBlack.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: Align(
                            key: ValueKey('solace_arabic_align_${prayer.name}'),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              PrayerSolaceLogic.getArabicName(prayer),
                              style: TextStyle(
                                fontFamily: HubTypography.arabicFontFamily,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: HubColors.darkTextPrimary,
                                letterSpacing: 0.4,
                                shadows: [
                                  Shadow(
                                    color: HubColors.offBlack.withValues(
                                      alpha: 0.75,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 1.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: Align(
                            key: ValueKey(
                              'solace_name_align_${prayer.name}_$isUrdu',
                            ),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              isUrdu
                                  ? PrayerSolaceLogic.getUrduName(prayer)
                                  : PrayerSolaceLogic.getEnglishName(prayer),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                                color: HubColors.darkTextPrimary.withValues(
                                  alpha: 0.94,
                                ),
                                shadows: [
                                  Shadow(
                                    color: HubColors.offBlack.withValues(
                                      alpha: 0.65,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 1.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (startTime != null)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: KeyedSubtree(
                              key: ValueKey('solace_hero_bar_${prayer.name}'),
                              child: SolaceHeroTimingBar(
                                startTime: startTime,
                                endTime: endTime,
                                endTarget: endTarget,
                                now: now,
                                timeFormat: timeFormat,
                                isDark: isDark,
                                isUrdu: isUrdu,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SolacePrayerSwitcher(
                    currentPrayer: prayer,
                    prayerTimes: prayerTimes,
                    timeFormat: timeFormat,
                    isDark: isDark,
                    isUrdu: isUrdu,
                    onSelectPrayer: _selectPrayer,
                  ).animate().fadeIn(duration: 200.ms),
                  const SizedBox(height: 14),
                  if (startTime != null && endTime != null) ...[
                    SolarTimelineCard(
                      prayer: prayer,
                      startTime: startTime,
                      endTime: endTime,
                      endTarget: endTarget,
                      now: now,
                      timeFormat: timeFormat,
                      isDark: isDark,
                      isUrdu: isUrdu,
                    )
                        .animate(delay: 50.ms)
                        .fadeIn(duration: 250.ms)
                        .slideY(begin: 0.04),
                    const SizedBox(height: 14),
                  ],
                  DailyWisdomCard(
                    wisdom: wisdom,
                    isDark: isDark,
                    isUrdu: isUrdu,
                  )
                      .animate(delay: 100.ms)
                      .fadeIn(duration: 250.ms)
                      .slideY(begin: 0.04, curve: Curves.easeOutCubic),
                  const SizedBox(height: 14),
                  RakatGuideCard(
                    prayer: prayer,
                    isDark: isDark,
                    isUrdu: isUrdu,
                  )
                      .animate(delay: 150.ms)
                      .fadeIn(duration: 250.ms)
                      .slideY(begin: 0.04, curve: Curves.easeOutCubic),
                  const SizedBox(height: 14),
                  SunnahAdviceCard(
                    prayer: prayer,
                    isDark: isDark,
                    isUrdu: isUrdu,
                  )
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 250.ms)
                      .slideY(begin: 0.04, curve: Curves.easeOutCubic),
                  const SizedBox(height: 14),
                  PostSalahCard(isDark: isDark, isUrdu: isUrdu)
                      .animate(delay: 250.ms)
                      .fadeIn(duration: 250.ms)
                      .slideY(begin: 0.04, curve: Curves.easeOutCubic),
                  const SizedBox(height: 18),
                  if (location != null)
                    OutlinedButton.icon(
                      onPressed: () => showMonthlyPrayerTimetableSheet(
                        context,
                        location: location,
                        initialDate: date,
                        initialPrayer: prayer,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: HubColors.textPrimary(isDark),
                        side: BorderSide(
                          color: HubColors.borderSubtle(isDark),
                          width: 1.2,
                        ),
                        backgroundColor: HubColors.surface(isDark),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.table_chart_outlined,
                        color: HubColors.sagePrimary,
                        size: 18,
                      ),
                      label: Text(
                        isUrdu
                            ? 'پورے مہینے کا شیڈول دیکھیں'
                            : 'View Full Monthly Timetable',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                    ).animate(delay: 220.ms).fadeIn(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
