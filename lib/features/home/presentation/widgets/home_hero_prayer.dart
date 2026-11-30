import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_hub/core/components/hub_horological_countdown.dart';
import 'package:muslim_hub/core/components/hub_status_beacon.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/prayer_horizon_painter.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HomeHeroPrayer extends ConsumerStatefulWidget {
  const HomeHeroPrayer({super.key});

  @override
  ConsumerState<HomeHeroPrayer> createState() => _HomeHeroPrayerState();
}

class _HomeHeroPrayerState extends ConsumerState<HomeHeroPrayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ambientController;
  bool _isResumed = true;
  bool _isPressed = false;
  bool _alertsEnabled = true;
  bool _exactAlarmOk = true;
  bool _batteryOk = true;
  bool _nextMutedOnce = false;

  bool get _isTestBinding =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    _refreshReadiness();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isResumed = state == AppLifecycleState.resumed;
    if (_isResumed) _refreshReadiness();
    if (mounted) _syncTicker();
  }

  Future<void> _refreshReadiness() async {
    if (_isTestBinding) return;
    final diag = await ref
        .read(nativeAdhanBridgeProvider)
        .getReliabilityDiagnostics();
    if (!mounted || diag == null) return;
    setState(() {
      _alertsEnabled = diag.notificationsEnabled;
      _exactAlarmOk = diag.exactAlarmsGranted;
      _batteryOk = diag.batteryUnrestricted;
      _nextMutedOnce = diag.nextMutedOnce;
    });
  }

  void _syncTicker() {
    if (_isTestBinding || !mounted) return;
    final tickerEnabled =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (_isResumed && tickerEnabled) {
      if (!_ambientController.isAnimating) {
        _ambientController.repeat();
      }
    } else if (_ambientController.isAnimating) {
      _ambientController.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final snapshot = ref.watch(homePrayerSnapshotProvider);
    final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((v) => v.timeFormat),
    );

    final isFriday = now.weekday == DateTime.friday;

    String formatTime(DateTime? time) {
      if (time == null) return '--:--';
      return timeFormat == TimeFormatOption.twentyFourHour
          ? DateFormat('HH:mm').format(time)
          : DateFormat('h:mm a').format(time);
    }

    if (snapshot == null) {
      return RepaintBoundary(
        child: Container(
          height: 184,
          margin: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
          decoration: BoxDecoration(
            color: HubColors.surface(isDark),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: HubColors.borderSubtle(isDark), width: 1),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PhosphorIcon(
                  PhosphorIcons.mapPin,
                  color: HubColors.sagePrimary,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  context.loc.setLocationForPrayerTimes,
                  style: HubTypography.adaptive(
                    context,
                    fontSize: 14,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final prevName = HomeLogics.getLocalizedPrayerName(
      context,
      snapshot.previousPrayer,
      isFriday: isFriday,
    );
    final nextName = HomeLogics.getLocalizedPrayerName(
      context,
      snapshot.nextPrayer,
      isFriday: isFriday,
    );
    final nextArabicName = switch (snapshot.nextPrayer) {
      Prayer.fajr => 'الفجر',
      Prayer.sunrise => 'الشروق',
      Prayer.dhuhr => isFriday ? 'الجمعة' : 'الظهر',
      Prayer.asr => 'العصر',
      Prayer.maghrib => 'المغرب',
      Prayer.isha => 'العشاء',
      Prayer.none => '',
    };

    final remaining = snapshot.nextPrayerTime.difference(now);
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;
    final hours = safeRemaining.inHours;
    final mins = safeRemaining.inMinutes % 60;
    final secs = safeRemaining.inSeconds % 60;
    final progress = snapshot.progress.clamp(0.0, 1.0);
    final pctInt = (progress * 100).round().clamp(0, 100);
    final isUrgentWindow =
        safeRemaining.inMinutes < 15 && safeRemaining.inSeconds > 0;

    final prayerSettings = ref.watch(prayerTimesSettingsNotifierProvider);
    final nextNotifKey = switch (snapshot.nextPrayer) {
      Prayer.fajr => PrayerNotifKey.fajr,
      Prayer.sunrise => PrayerNotifKey.sunrise,
      Prayer.dhuhr => PrayerNotifKey.dhuhr,
      Prayer.asr => PrayerNotifKey.asr,
      Prayer.maghrib => PrayerNotifKey.maghrib,
      Prayer.isha => PrayerNotifKey.isha,
      Prayer.none => null,
    };
    final prayerAlertOn =
        nextNotifKey != null &&
        (prayerSettings.notificationSettings[nextNotifKey] ?? false) &&
        prayerSettings.getSound(nextNotifKey) != NotificationSound.silent;
    final needsFix = !_alertsEnabled || !_exactAlarmOk || !_batteryOk;
    final adhanArmed = !needsFix && !_nextMutedOnce && prayerAlertOn;

    final primaryText =
        isDark ? const Color(0xFFFAFBF9) : const Color(0xFF0A2920);
    final secondaryText =
        isDark ? const Color(0xFFB3CCC3) : const Color(0xFF42685B);
    final goldText = isUrgentWindow
        ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309))
        : (isDark ? const Color(0xFFE2C98C) : const Color(0xFF8C661F));
    final emeraldText =
        isDark ? const Color(0xFF34D399) : HubColors.sagePrimary;

    final cardBorderColor = isUrgentWindow
        ? (isDark ? const Color(0x4DFBBF24) : const Color(0x38B45309))
        : (isDark ? const Color(0x33E2C98C) : const Color(0x22055C43));

    final hoursSemantic = hours.toString().padLeft(2, '0');
    final minsSemantic = mins.toString().padLeft(2, '0');
    final nextTimeFormatted = formatTime(snapshot.nextPrayerTime);

    return Semantics(
      button: true,
      label:
          '$nextName at $nextTimeFormatted, $hoursSemantic hours $minsSemantic minutes remaining',
      excludeSemantics: true,
      child: AnimatedScale(
        scale: _isPressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: RepaintBoundary(
          child: Container(
            height: 186,
            margin: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [
                        Color(0xFF0D231C),
                        Color(0xFF071611),
                        Color(0xFF040D0A),
                      ]
                    : const [
                        Color(0xFFFFFFFF),
                        Color(0xFFF3F8F5),
                        Color(0xFFE7F2EC),
                      ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cardBorderColor, width: 0.9),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF032C20).withValues(
                    alpha: isDark ? 0.42 : 0.08,
                  ),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onHighlightChanged: (v) {
                  if (mounted && _isPressed != v) {
                    setState(() => _isPressed = v);
                  }
                },
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pushNamed(
                    AppRoutes.prayerSolace,
                    arguments: PrayerSolaceArgs(
                      prayer: snapshot.nextPrayer,
                      date: now,
                    ),
                  );
                },
                splashColor: (isDark ? Colors.white : HubColors.sagePrimary)
                    .withValues(alpha: 0.07),
                highlightColor: (isDark ? Colors.white : HubColors.sagePrimary)
                    .withValues(alpha: 0.03),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Bespoke Celestial Astrolabe Observatory & Solar Gauge
                    TweenAnimationBuilder<double>(
                      duration: Duration(
                        milliseconds: _isTestBinding ? 0 : 850,
                      ),
                      curve: Curves.easeOutQuart,
                      tween: Tween<double>(end: progress),
                      builder: (_, smoothProgress, _) => AnimatedBuilder(
                        animation: _ambientController,
                        builder: (_, _) => CustomPaint(
                          painter: PrayerHorizonPainter(
                            prayer: snapshot.nextPrayer,
                            progress: _isTestBinding ? progress : smoothProgress,
                            isDark: isDark,
                            animValue: _ambientController.value,
                            isRtl:
                                Directionality.of(context) == TextDirection.rtl,
                            isUrgent: isUrgentWindow,
                          ),
                        ),
                      ),
                    ),

                    // 2. Editorial Observatory Layout
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Header: Unified Prayer + Calligraphy + Time | Readiness Pill
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        isUrdu
                                            ? '$nextName · $nextTimeFormatted'
                                            : nextName,
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontFamily: localizedFontFamily(
                                            context,
                                          ),
                                          fontSize: isUrdu ? 18 : 22,
                                          fontWeight: FontWeight.w800,
                                          color: primaryText,
                                          height: isUrdu ? 1.45 : 1.05,
                                          letterSpacing: isUrdu ? 0 : -0.5,
                                        ),
                                      ),
                                      if (!isUrdu) ...[
                                        if (nextArabicName.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            nextArabicName,
                                            style: TextStyle(
                                              fontFamily: arabicFontFamily,
                                              fontSize: 18,
                                              color: goldText,
                                              height: 1.05,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(width: 8),
                                        Container(
                                          width: 3,
                                          height: 3,
                                          decoration: BoxDecoration(
                                            color: goldText.withValues(
                                              alpha: 0.55,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          nextTimeFormatted,
                                          style: TextStyle(
                                            fontFamily: 'Urbanist',
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: emeraldText,
                                            height: 1.05,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _ReadinessStatusCapsule(
                                isDark: isDark,
                                isUrdu: isUrdu,
                                needsFix: needsFix,
                                nextMutedOnce: _nextMutedOnce,
                                adhanArmed: adhanArmed,
                                pulseAnim: _ambientController,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  Navigator.of(context).pushNamed(
                                    AppRoutes.prayerNotificationSettings,
                                  );
                                },
                              ),
                            ],
                          ),

                          const Spacer(),

                          // Left-anchored Horological Rolling Tumbler Clock
                          // (leaves right sky dome 100% unobstructed)
                          FractionallySizedBox(
                            widthFactor: 0.52,
                            alignment: AlignmentDirectional.centerStart,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: HubHorologicalCountdown(
                                  hours: hours,
                                  mins: mins,
                                  secs: secs,
                                  isDark: isDark,
                                  isUrdu: isUrdu,
                                  isUrgent: isUrgentWindow,
                                  digitColor: primaryText,
                                  accentColor: goldText,
                                  mutedColor: secondaryText,
                                  digitSize: 42.0,
                                  hourDigitSize: 36.0,
                                ),
                              ),
                            ),
                          ),

                          const Spacer(),

                          // Bottom Horizon Telemetry Strip
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  isUrgentWindow
                                      ? (isUrdu
                                          ? 'وضو اور نماز کی تیاری فرمائیں'
                                          : 'Prepare for prayer · Wudu & focus')
                                      : (isUrdu
                                          ? '$prevName ${formatTime(snapshot.previousPrayerTime)} سے · $pctInt%'
                                          : 'Since $prevName · ${formatTime(snapshot.previousPrayerTime)}'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: localizedFontFamily(context),
                                    fontSize: 11.5,
                                    fontWeight: isUrgentWindow
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    height: isUrdu ? 1.5 : 1.2,
                                    color: isUrgentWindow
                                        ? goldText
                                        : secondaryText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$pctInt%',
                                    style: TextStyle(
                                      fontFamily: 'Urbanist',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: goldText,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  PhosphorIcon(
                                    isUrdu
                                        ? PhosphorIcons.caretLeft
                                        : PhosphorIcons.caretRight,
                                    size: 13,
                                    color: goldText.withValues(alpha: 0.78),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadinessStatusCapsule extends StatelessWidget {
  const _ReadinessStatusCapsule({
    required this.isDark,
    required this.isUrdu,
    required this.needsFix,
    required this.nextMutedOnce,
    required this.adhanArmed,
    required this.pulseAnim,
    required this.onTap,
  });

  final bool isDark;
  final bool isUrdu;
  final bool needsFix;
  final bool nextMutedOnce;
  final bool adhanArmed;
  final Animation<double> pulseAnim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWarning = needsFix || nextMutedOnce;
    final tintColor = isWarning
        ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309))
        : adhanArmed
            ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
            : (isDark ? const Color(0xFF8CA89D) : const Color(0xFF566E66));

    final label = needsFix
        ? (isUrdu ? 'الارم سیٹ کریں' : 'Fix Adhan')
        : nextMutedOnce
            ? (isUrdu ? 'خاموش' : 'Muted')
            : adhanArmed
                ? (isUrdu ? 'اذان فعال' : 'Adhan Set')
                : (isUrdu ? 'بند' : 'Alert Off');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
          decoration: BoxDecoration(
            color: tintColor.withValues(alpha: isDark ? 0.14 : 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: tintColor.withValues(alpha: isDark ? 0.28 : 0.22),
              width: 0.75,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (adhanArmed && !isWarning) ...[
                HubStatusBeacon(
                  color: tintColor,
                  size: 5.5,
                  animation: pulseAnim,
                ),
                const SizedBox(width: 5),
              ] else ...[
                Icon(
                  needsFix
                      ? Icons.warning_amber_rounded
                      : Icons.notifications_off_outlined,
                  size: 11.5,
                  color: tintColor,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  height: isUrdu ? 1.4 : 1.1,
                  color: tintColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
