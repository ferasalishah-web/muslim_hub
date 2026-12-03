import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';

/// Shows the clean, step-by-step Background Adhan & Battery Guide Sheet.
void showBatteryOptimizationGuideSheet(BuildContext context) {
  HubBottomSheet.show(
    context: context,
    child: const BatteryOptimizationGuideSheet(),
  );
}

class BatteryOptimizationGuideSheet extends ConsumerStatefulWidget {
  const BatteryOptimizationGuideSheet({super.key});

  @override
  ConsumerState<BatteryOptimizationGuideSheet> createState() =>
      _BatteryOptimizationGuideSheetState();
}

class _BatteryOptimizationGuideSheetState
    extends ConsumerState<BatteryOptimizationGuideSheet>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  String _manufacturer = '';
  bool _autoStartOpened = false;
  bool _autoStartConfirmed = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _loadDeviceInfo();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Auto-refresh battery status when returning from Android Settings.
      ref.read(isBatteryOptimizationIgnoredProvider.notifier).checkStatus();
      ref.read(adhanReliabilityProvider.notifier).refresh();
    }
  }

  Future<void> _loadDeviceInfo() async {
    final diag = await ref
        .read(nativeAdhanBridgeProvider)
        .getReliabilityDiagnostics();
    if (!mounted || diag == null) return;
    setState(() => _manufacturer = diag.manufacturer);
  }

  bool get _needsAutoStartStep {
    final m = _manufacturer.trim().toLowerCase();
    return m.contains('tecno') ||
        m.contains('infinix') ||
        m.contains('itel') ||
        m.contains('xiaomi') ||
        m.contains('redmi') ||
        m.contains('poco') ||
        m.contains('oppo') ||
        m.contains('realme') ||
        m.contains('oneplus') ||
        m.contains('vivo') ||
        m.contains('iqoo') ||
        m.contains('huawei') ||
        m.contains('honor');
  }

  String _autoStartInstruction(bool isUrdu) {
    final m = _manufacturer.trim().toLowerCase();
    if (m.contains('tecno') || m.contains('infinix') || m.contains('itel')) {
      return isUrdu
          ? 'فجر کی اذان کے لیے اگلی اسکرین پر "Muslim Hub" کو تلاش کر کے Auto-start آن کریں۔'
          : 'On the next screen, find "Muslim Hub" and turn ON Auto-start so Fajr Adhan never sleeps.';
    }
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return isUrdu
          ? 'اگلی اسکرین پر "Muslim Hub" کے لیے Autostart آن کریں۔'
          : 'On the next screen, turn ON Autostart for "Muslim Hub".';
    }
    return isUrdu
        ? 'اگلی اسکرین پر "Muslim Hub" کو پس منظر میں چلنے کی اجازت دیں۔'
        : 'On the next screen, allow "Muslim Hub" to start in the background.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isIgnored = ref.watch(isBatteryOptimizationIgnoredProvider);
    final reliability = ref.watch(adhanReliabilityProvider);
    final reliabilityNotifier = ref.read(adhanReliabilityProvider.notifier);

    final showExactAlarmStep = !reliability.exactAlarmsGranted;
    final showStep1 = !showExactAlarmStep && !isIgnored;
    final showStep2 = !showExactAlarmStep &&
        isIgnored &&
        _needsAutoStartStep &&
        !_autoStartConfirmed;
    final isAllDone = !showExactAlarmStep && !showStep1 && !showStep2;

    final primaryColor = Theme.of(context).colorScheme.primary;
    final accentColor = isAllDone
        ? const Color(0xFF047857)
        : primaryColor;
    final totalSteps =
        (_needsAutoStartStep ? 2 : 1) + (showExactAlarmStep ? 1 : 0);
    final currentStep = showExactAlarmStep
        ? 1
        : (showStep1
            ? (showExactAlarmStep ? 2 : 1)
            : (showStep2 ? totalSteps : totalSteps));

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isAllDone
                        ? Icons.verified_rounded
                        : Icons.notifications_active_rounded,
                    color: accentColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu ? 'پس منظر میں اذان' : 'Background Adhan',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isAllDone
                            ? (isUrdu
                                ? 'تمام سیٹنگز مکمل ہیں'
                                : 'All set for on-time Adhan')
                            : (isUrdu
                                ? 'مرحلہ $currentStep از $totalSteps'
                                : 'Step $currentStep of $totalSteps'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Step Progress Dots
            if (!isAllDone && totalSteps > 1) ...[
              Row(
                children: List.generate(totalSteps, (i) {
                  final active = (i + 1) <= currentStep;
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: i == 0 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: active
                            ? primaryColor
                            : (isDark
                                ? Colors.white12
                                : Colors.black12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
            ],

            // STEP 0 (Android 13+/14+): Exact Alarms ("Alarms & reminders")
            if (showExactAlarmStep)
              _StepCard(
                isDark: isDark,
                title: isUrdu
                    ? 'عین وقت پر اذان (Exact Alarms)'
                    : 'Allow Exact Alarms',
                description: isUrdu
                    ? 'عین وقت پر اذان چلنے کے لیے "Alarms & reminders" کی اجازت آن کریں۔'
                    : 'Turn ON "Alarms & reminders" so Adhan rings at the exact second.',
                buttonLabel: isUrdu ? 'اجازت کھولیں' : 'Allow Exact Alarms',
                buttonIcon: Icons.alarm_on_rounded,
                onPressed: () async {
                  await reliabilityNotifier.requestExactAlarms();
                },
              ),

            // STEP 1: Battery Unrestricted (1-tap popup / direct App Info)
            if (showStep1)
              _StepCard(
                isDark: isDark,
                title: isUrdu
                    ? '1. بیٹری کی پابندی ہٹائیں'
                    : '1. Allow Background Battery',
                description: isUrdu
                    ? 'رات کو فجر کی اذان بند ہونے سے بچانے کے لیے "Allow" یا "Unrestricted" منتخب کریں۔'
                    : 'Tap below and choose "Allow" (or Battery -> Unrestricted) so Adhan rings on time.',
                buttonLabel: isUrdu ? 'اجازت دیں' : 'Allow Background',
                buttonIcon: Icons.battery_charging_full_rounded,
                onPressed: () async {
                  await ref
                      .read(batteryOptimizationServiceProvider)
                      .requestIgnoreBatteryOptimizations();
                  await reliabilityNotifier.refresh();
                },
              ),

            // STEP 2: Auto-Start (Only on Tecno/Infinix/Xiaomi/Oppo/Vivo/Huawei)
            if (showStep2)
              _StepCard(
                isDark: isDark,
                title: isUrdu
                    ? '2. آٹو اسٹارٹ آن کریں'
                    : '2. Turn On Auto-Start',
                description: _autoStartInstruction(isUrdu),
                hintBadge: FadeTransition(
                  opacity: Tween<double>(begin: 0.45, end: 1.0)
                      .animate(_pulseController),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 16,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isUrdu
                                ? 'لسٹ میں "Muslim Hub" کو آن کریں'
                                : 'Find "Muslim Hub" & switch it ON',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                buttonLabel: isUrdu ? 'سیٹنگز کھولیں' : 'Open Auto-Start',
                buttonIcon: Icons.open_in_new_rounded,
                onPressed: () async {
                  await ref
                      .read(batteryOptimizationServiceProvider)
                      .openOemAutoStartSettings();
                  if (mounted) {
                    setState(() => _autoStartOpened = true);
                  }
                },
                secondaryAction: _autoStartOpened
                    ? OutlinedButton.icon(
                        onPressed: () {
                          setState(() => _autoStartConfirmed = true);
                        },
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(
                          isUrdu
                              ? 'میں نے آن کر دیا ہے'
                              : "I've Enabled Auto-Start",
                        ),
                      )
                    : null,
              ),

            // FINAL STATE: Protected
            if (isAllDone)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF047857).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF047857).withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF047857),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? 'اذان محفوظ ہے! اب پس منظر میں بھی اذان بروقت چلے گی۔'
                            : 'Adhan is protected! Prayer alerts will ring on time even when the app is closed.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFF065F46),
                            ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                isAllDone
                    ? (isUrdu ? 'مکمل' : 'Done')
                    : (isUrdu ? 'بعد میں' : 'Skip for now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.isDark,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onPressed,
    this.hintBadge,
    this.secondaryAction,
  });

  final bool isDark;
  final String title;
  final String description;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback onPressed;
  final Widget? hintBadge;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  height: 1.4,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
          ),
          if (hintBadge != null) ...[
            const SizedBox(height: 12),
            hintBadge!,
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(buttonIcon, size: 18),
            label: Text(buttonLabel),
          ),
          if (secondaryAction != null) ...[
            const SizedBox(height: 8),
            secondaryAction!,
          ],
        ],
      ),
    );
  }
}
