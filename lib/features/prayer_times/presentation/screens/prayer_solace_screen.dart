import 'dart:io';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_status_beacon.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/services/prayer_artwork_cache_service.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/monthly_prayer_timetable_sheet.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_daily_wisdom_card.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_hero_and_switcher_widgets.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_rakats_and_guidance_cards.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/solace_solar_timeline_card.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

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

class _PrayerSolaceScreenState extends ConsumerState<PrayerSolaceScreen>
    with TickerProviderStateMixin {
  File? _cachedWallpaper;
  late Prayer _currentPrayer;
  late final AnimationController _kenBurnsController;
  late final AnimationController _entryController;
  final ScrollController _scrollController = ScrollController();
  bool _isCollapsed = false;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _currentPrayer = widget.args.prayer;
    _kenBurnsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    if (!isTestBinding) {
      _entryController.forward();
      RuntimeClockFontLoader.ensureLoaded();
    } else {
      _entryController.value = 1.0;
    }
    _scrollController.addListener(_onScroll);
    _loadPermanentArtwork();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final collapsed = _scrollController.offset > 170;
    if (collapsed != _isCollapsed && mounted) {
      setState(() => _isCollapsed = collapsed);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _kenBurnsController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isTestBinding) return;
    if (!_precached) {
      _precached = true;
      PrayerSolaceLogic.precacheAllHeroImages(context);
    }
    final active =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (active) {
      if (!_kenBurnsController.isAnimating) {
        _kenBurnsController.repeat(reverse: true);
      }
    } else if (_kenBurnsController.isAnimating) {
      _kenBurnsController.stop(canceled: false);
    }
  }

  void _selectPrayer(Prayer prayer) {
    if (_currentPrayer == prayer) return;
    if (!isTestBinding) HapticFeedback.selectionClick();
    setState(() {
      _currentPrayer = prayer;
    });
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

  DateTime? _getPrayerEndTime(
    PrayerTimes? times,
    PrayerTimes? tomorrowTimes,
    Prayer prayer,
  ) {
    if (times == null) return null;
    return switch (prayer) {
      Prayer.fajr => times.sunrise,
      Prayer.sunrise => times.dhuhr,
      Prayer.dhuhr => times.asr,
      Prayer.asr => times.maghrib,
      Prayer.maghrib => times.isha,
      Prayer.isha =>
        tomorrowTimes?.fajr ?? times.fajr.add(const Duration(days: 1)),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);

    final location = ref.watch(userLocationNotifierProvider);
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final timeFormat = settings.timeFormat;

    final rawDate = widget.args.date;
    final date = DateTime(rawDate.year, rawDate.month, rawDate.day);
    final tomorrowDate = DateTime(date.year, date.month, date.day + 1);
    final prayer = _currentPrayer;

    final prayerTimes = location != null
        ? ref.watch(prayerTimesForDateProvider((location, date)))
        : null;
    final tomorrowPrayerTimes = location != null
        ? ref.watch(prayerTimesForDateProvider((location, tomorrowDate)))
        : null;

    final startTime = _getPrayerStartTime(prayerTimes, prayer);
    final endTime = _getPrayerEndTime(
      prayerTimes,
      tomorrowPrayerTimes,
      prayer,
    );
    final endTarget = PrayerSolaceLogic.getEndTargetName(prayer, isUrdu);

    final wisdom = PrayerDailyWisdomCatalog.getDailyWisdom(prayer, date);
    // Watch at 1-minute granularity since statusLabel shows hours/minutes only
    // — avoids rebuilding the entire CustomScrollView + Ken Burns hero 60x/min.
    final minuteBucket = ref.watch(
      homeLiveTimeProvider.select(
        (v) => (v.value ?? DateTime.now()).millisecondsSinceEpoch ~/ 60000,
      ),
    );
    final now = DateTime.fromMillisecondsSinceEpoch(minuteBucket * 60000);

    final prayerTitle = isUrdu
        ? PrayerSolaceLogic.getUrduName(prayer)
        : PrayerSolaceLogic.getShortPrayerName(prayer, false);
    final startFormatted =
        startTime != null ? timeFormat.formatTimeWithContext(context, startTime) : '';

    final isActive = startTime != null &&
        endTime != null &&
        !now.isBefore(startTime) &&
        now.isBefore(endTime);
    final isUpcoming = startTime != null && now.isBefore(startTime);

    final String statusLabel;
    if (isActive) {
      statusLabel = isUrdu ? 'ابھی جاری ہے' : 'Active Now';
    } else if (isUpcoming) {
      final diff = startTime.difference(now);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      statusLabel = isUrdu
          ? '${h > 0 ? '$h گھنٹے ' : ''}$m منٹ بعد'
          : 'In ${h > 0 ? '${h}h ' : ''}${m}m';
    } else {
      statusLabel = isUrdu ? 'وقت مکمل' : 'Completed';
    }

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          (_isCollapsed && !isDark) ? Brightness.dark : Brightness.light,
      statusBarBrightness:
          (_isCollapsed && !isDark) ? Brightness.light : Brightness.dark,
      systemStatusBarContrastEnforced: false,
    );

    final chromeBtnBg = _isCollapsed
        ? HubColors.surfaceElevated(isDark)
        : Colors.black.withValues(alpha: 0.34);
    final chromeIconColor =
        _isCollapsed ? HubColors.textPrimary(isDark) : Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: HubColors.background(isDark),
        body: CustomScrollView(
          controller: _scrollController,
          physics: kHubScrollPhysics,
          slivers: [
            // 1. Seamless Full-Bleed Animated Parallax Hero
            SliverAppBar(
              expandedHeight: 268,
              pinned: true,
              stretch: true,
              backgroundColor: HubColors.background(isDark),
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              systemOverlayStyle: overlayStyle,
              leading: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: chromeBtnBg,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        HubIcons.back(context),
                        color: chromeIconColor,
                        size: 20,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
              title: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _isCollapsed ? 1.0 : 0.0,
                child: Text(
                  startFormatted.isNotEmpty
                      ? '$prayerTitle · $startFormatted'
                      : prayerTitle,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ),
              actions: [
                if (location != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: chromeBtnBg,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            HubIcons.calendar,
                            color: chromeIconColor,
                            size: 18,
                          ),
                          tooltip:
                              isUrdu ? 'ماہانہ شیڈول' : 'Monthly Schedule',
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
                collapseMode: CollapseMode.parallax,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Calm Warm Obsidian base (never flashes vector artwork)
                    const ColoredBox(color: Color(0xFF12100E)),
                    // Subtle GPU-isolated Ken-Burns slow breathe
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _kenBurnsController,
                        builder: (context, child) {
                          final scale = 1.0 + 0.045 * _kenBurnsController.value;
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          layoutBuilder: (currentChild, previousChildren) =>
                              Stack(
                            fit: StackFit.expand,
                            children: [
                              ...previousChildren,
                              ?currentChild,
                            ],
                          ),
                          child: Image(
                            image: PrayerSolaceLogic.heroImageProvider(
                              prayer,
                              context,
                            ),
                            key: ValueKey('solace_art_${prayer.name}'),
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.medium,
                            frameBuilder: (
                              context,
                              child,
                              frame,
                              wasSynchronouslyLoaded,
                            ) {
                              if (wasSynchronouslyLoaded) return child;
                              return AnimatedOpacity(
                                opacity: frame == null ? 0.0 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                child: child,
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                _cachedWallpaper != null
                                    ? Image.file(
                                        _cachedWallpaper!,
                                        fit: BoxFit.cover,
                                        gaplessPlayback: true,
                                        errorBuilder: (_, _, _) =>
                                            const SizedBox.shrink(),
                                      )
                                    : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    // Deep Obsidian Vignette (zero face collision, crisp legibility)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.30, 0.62, 1.0],
                          colors: [
                            const Color(0xFF0D0D0C).withValues(alpha: 0.45),
                            Colors.transparent,
                            const Color(0xFF0D0D0C).withValues(alpha: 0.56),
                            const Color(0xFF0D0D0C).withValues(alpha: 0.92),
                          ],
                        ),
                      ),
                    ),
                    // Clean Bottom Overlay: Animated Arabic Calligraphy + Prayer Name + Status Pill
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 18,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.08),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Row(
                          key: ValueKey('solace_hero_meta_${prayer.name}'),
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Text(
                                      PrayerSolaceLogic.getArabicName(prayer),
                                      style: const TextStyle(
                                        fontFamily:
                                            HubTypography.arabicFontFamily,
                                        fontFamilyFallback:
                                            HubTypography.arabicFontFallback,
                                        fontSize: 32,
                                        height: 1.4,
                                        color: Color(0xFFFEF3C7),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    isUrdu
                                        ? PrayerSolaceLogic.getUrduName(prayer)
                                        : PrayerSolaceLogic.getEnglishName(
                                            prayer,
                                          ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.38),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFEBD190).withValues(
                                    alpha: isActive ? 0.55 : 0.28,
                                  ),
                                  width: 0.85,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isActive) ...[
                                    const HubStatusBeacon(
                                      color: Color(0xFFEBD190),
                                      size: 5.5,
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(
                                    statusLabel,
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFF3DE9F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Clean 4-Section Body with Calm Staggered Entry & Smooth Prayer Switch
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Compact 5-Prayer Switcher
                    _SolaceStaggerItem(
                      controller: _entryController,
                      start: 0.0,
                      end: 0.55,
                      child: SolacePrayerSwitcher(
                        currentPrayer: prayer,
                        prayerTimes: prayerTimes,
                        timeFormat: timeFormat,
                        isDark: isDark,
                        isUrdu: isUrdu,
                        onSelectPrayer: _selectPrayer,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Section 2–4: Dynamic Prayer Details (smooth cross-fade on prayer switch)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.025),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey('solace_body_${prayer.name}'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (startTime != null && endTime != null) ...[
                            _SolaceStaggerItem(
                              controller: _entryController,
                              start: 0.14,
                              end: 0.72,
                              child: SolarTimelineCard(
                                prayer: prayer,
                                startTime: startTime,
                                endTime: endTime,
                                endTarget: endTarget,
                                now: now,
                                timeFormat: timeFormat,
                                isDark: isDark,
                                isUrdu: isUrdu,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          _SolaceStaggerItem(
                            controller: _entryController,
                            start: 0.28,
                            end: 0.86,
                            child: RakatGuideCard(
                              prayer: prayer,
                              isDark: isDark,
                              isUrdu: isUrdu,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _SolaceStaggerItem(
                            controller: _entryController,
                            start: 0.40,
                            end: 1.0,
                            child: DailyWisdomCard(
                              wisdom: wisdom,
                              prayer: prayer,
                              isDark: isDark,
                              isUrdu: isUrdu,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Action: Post-Salah Adhkar
                    PostSalahCard(isDark: isDark, isUrdu: isUrdu),
                    const SizedBox(height: 14),

                    // Primary CTA: Monthly Timetable
                    if (location != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          if (!isTestBinding) HapticFeedback.lightImpact();
                          showMonthlyPrayerTimetableSheet(
                            context,
                            location: location,
                            initialDate: date,
                            initialPrayer: prayer,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              HubDesignTokens.primaryButtonBg(isDark),
                          foregroundColor:
                              HubDesignTokens.primaryButtonFg(isDark),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(PhosphorIcons.calendarBlank, size: 17),
                        label: Text(
                          isUrdu
                              ? 'پورے مہینے کا شیڈول دیکھیں'
                              : 'View Monthly Timetable',
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

class _SolaceStaggerItem extends StatelessWidget {
  const _SolaceStaggerItem({
    required this.controller,
    required this.start,
    required this.end,
    required this.child,
  });

  final AnimationController controller;
  final double start;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, inner) {
        final t = curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 12.0),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }
}
