import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/zakat/application/zakat_notifier.dart';
import 'package:muslim_hub/features/zakat/domain/zakat_calculator_model.dart';
import 'package:muslim_hub/features/zakat/presentation/widgets/zakat_currency_sheet.dart';
import 'package:muslim_hub/features/zakat/presentation/widgets/zakat_fiqh_guide_sheet.dart';
import 'package:muslim_hub/features/zakat/presentation/widgets/zakat_input_section.dart';
import 'package:muslim_hub/features/zakat/presentation/widgets/zakat_summary_hero.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Clean, modular Zakat & Nisab Calculator orchestrated by Riverpod
/// ([zakatNotifierProvider]) and Muslim Hub's Warm Obsidian Ink & Illuminated
/// Antique Gold design system.
class ZakatCalculatorScreen extends ConsumerStatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  ConsumerState<ZakatCalculatorScreen> createState() =>
      _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends ConsumerState<ZakatCalculatorScreen> {
  late final TextEditingController _cashController;
  late final TextEditingController _goldWeightController;
  late final TextEditingController _silverWeightController;
  late final TextEditingController _goldRateController;
  late final TextEditingController _silverRateController;
  late final TextEditingController _investmentsController;
  late final TextEditingController _inventoryController;
  late final TextEditingController _receivablesController;
  late final TextEditingController _debtsController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(zakatNotifierProvider);
    _cashController = TextEditingController();
    _goldWeightController = TextEditingController();
    _silverWeightController = TextEditingController();
    _goldRateController = TextEditingController(
      text: _formatRate(initial.goldRatePerGram),
    );
    _silverRateController = TextEditingController(
      text: _formatRate(initial.silverRatePerGram),
    );
    _investmentsController = TextEditingController();
    _inventoryController = TextEditingController();
    _receivablesController = TextEditingController();
    _debtsController = TextEditingController();

    if (!isTestBinding) {
      RuntimeClockFontLoader.ensureLoaded();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final snap = ref.read(zakatLiveRatesProvider).value;
        if (snap != null) {
          ref.read(zakatNotifierProvider.notifier).applyLiveRates(snap);
          final updated = ref.read(zakatNotifierProvider);
          _goldRateController.text = _formatRate(updated.goldRatePerGram);
          _silverRateController.text = _formatRate(updated.silverRatePerGram);
        }
      });
    }
  }

  @override
  void dispose() {
    _cashController.dispose();
    _goldWeightController.dispose();
    _silverWeightController.dispose();
    _goldRateController.dispose();
    _silverRateController.dispose();
    _investmentsController.dispose();
    _inventoryController.dispose();
    _receivablesController.dispose();
    _debtsController.dispose();
    super.dispose();
  }

  String _formatRate(double value) {
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(2);
  }

  double _parse(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '')) ?? 0.0;

  void _handleCurrencySelected(ZakatCurrency next) {
    ref.read(zakatNotifierProvider.notifier).setCurrency(next);
    final updated = ref.read(zakatNotifierProvider);
    _goldRateController.text = _formatRate(updated.goldRatePerGram);
    _silverRateController.text = _formatRate(updated.silverRatePerGram);
  }

  void _handleReset() {
    if (!isTestBinding) HapticFeedback.lightImpact();
    ref.read(zakatNotifierProvider.notifier).resetValues();
    final updated = ref.read(zakatNotifierProvider);
    _cashController.clear();
    _goldWeightController.clear();
    _silverWeightController.clear();
    _investmentsController.clear();
    _inventoryController.clear();
    _receivablesController.clear();
    _debtsController.clear();
    _goldRateController.text = _formatRate(updated.goldRatePerGram);
    _silverRateController.text = _formatRate(updated.silverRatePerGram);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final input = ref.watch(zakatNotifierProvider);
    final result = ref.watch(zakatResultProvider);
    final notifier = ref.read(zakatNotifierProvider.notifier);
    final liveRatesAsync = ref.watch(zakatLiveRatesProvider);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final unitSuffix = input.weightUnit == MetalWeightUnit.tola
        ? (isUrdu ? 'تولہ' : 'Tola')
        : 'g';

    // Sync fetched live gold/silver rates into state & text controllers once loaded.
    ref.listen(zakatLiveRatesProvider, (_, next) {
      final snap = next.value;
      if (snap == null) return;
      notifier.applyLiveRates(snap);
      final updated = ref.read(zakatNotifierProvider);
      _goldRateController.text = _formatRate(updated.goldRatePerGram);
      _silverRateController.text = _formatRate(updated.silverRatePerGram);
    });

    final liveSnapshot = liveRatesAsync.value;
    final liveRateDate =
        (liveSnapshot != null &&
                liveSnapshot.goldPerGramFor(input.currency.code) != null)
            ? liveSnapshot.date
            : null;

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'زکوٰۃ' : 'Zakat',
        showBackButton: true,
        actions: [
          Center(
            child: GestureDetector(
              onTap: () => showZakatCurrencySheet(
                context,
                selectedCurrency: input.currency,
                onSelected: _handleCurrencySelected,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF221F1A)
                      : const Color(0xFFF3EDE2),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: gold.withValues(alpha: 0.30),
                    width: 0.85,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${input.currency.flag} ${input.currency.code}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: gold,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: isUrdu ? 'زکوٰۃ رہنمائی' : 'Zakat Guide',
            onPressed: () => showZakatFiqhGuideSheet(context),
            icon: Icon(
              Icons.help_outline_rounded,
              size: 20,
              color: HubColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              physics: kHubScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                ZakatSummaryHero(
                  result: result,
                  liveRateDate: liveRateDate,
                ),
                const SizedBox(height: 14),

                HubSegmentedTabBar(
                  items: [
                    isUrdu
                        ? 'چاندی کا نصاب (۵۲.۵ تولہ)'
                        : 'Silver Nisab (52.5 Tola)',
                    isUrdu
                        ? 'سونے کا نصاب (۷.۵ تولہ)'
                        : 'Gold Nisab (7.5 Tola)',
                  ],
                  selectedIndex:
                      input.nisabStandard == NisabStandard.silver ? 0 : 1,
                  onTabSelected: (index) {
                    if (!isTestBinding) HapticFeedback.selectionClick();
                    notifier.setNisabStandard(
                      index == 0 ? NisabStandard.silver : NisabStandard.gold,
                    );
                  },
                ),
                const SizedBox(height: 18),

                // 1. Cash & Savings
                ZakatLedgerGroup(
                  title: isUrdu ? 'نقد رقم اور بینک بچت' : 'Cash & Savings',
                  children: [
                    ZakatLedgerRow(
                      icon: PhosphorIcons.wallet,
                      label: isUrdu ? 'نقد اور بینک بیلنس' : 'Cash & Bank',
                      hint: isUrdu ? 'گھر، بینک اور والٹس' : 'Cash, bank & wallets',
                      controller: _cashController,
                      prefix: input.currency.symbol,
                      onChanged: (v) => notifier.setCashAndBank(_parse(v)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Gold & Silver
                ZakatLedgerGroup(
                  title: isUrdu ? 'سونا اور چاندی' : 'Gold & Silver',
                  trailing: ZakatWeightUnitToggle(
                    unit: input.weightUnit,
                    onChanged: (u) {
                      if (!isTestBinding) HapticFeedback.selectionClick();
                      notifier.setWeightUnit(u);
                    },
                  ),
                  children: [
                    ZakatLedgerRow(
                      icon: PhosphorIcons.coins,
                      label: isUrdu ? 'سونے کا وزن' : 'Gold Weight',
                      controller: _goldWeightController,
                      prefix: unitSuffix,
                      onChanged: (v) => notifier.setGoldWeight(_parse(v)),
                    ),
                    ZakatLedgerRow(
                      icon: PhosphorIcons.coinVertical,
                      label: isUrdu ? 'چاندی کا وزن' : 'Silver Weight',
                      controller: _silverWeightController,
                      prefix: unitSuffix,
                      onChanged: (v) => notifier.setSilverWeight(_parse(v)),
                    ),
                    ZakatLedgerRow(
                      icon: PhosphorIcons.trendUp,
                      label: isUrdu ? 'سونے کا ریٹ (فی گرام)' : 'Gold Rate / g',
                      controller: _goldRateController,
                      prefix: input.currency.symbol,
                      onChanged: (v) => notifier.setGoldRatePerGram(_parse(v)),
                    ),
                    ZakatLedgerRow(
                      icon: PhosphorIcons.scales,
                      label: isUrdu ? 'چاندی کا ریٹ (فی گرام)' : 'Silver Rate / g',
                      controller: _silverRateController,
                      prefix: input.currency.symbol,
                      onChanged: (v) =>
                          notifier.setSilverRatePerGram(_parse(v)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. Business & Investments
                ZakatLedgerGroup(
                  title: isUrdu
                      ? 'کاروبار اور سرمایہ کاری'
                      : 'Business & Investments',
                  children: [
                    ZakatLedgerRow(
                      icon: PhosphorIcons.chartLineUp,
                      label: isUrdu ? 'شیئرز اور سرمایہ کاری' : 'Investments',
                      hint: isUrdu ? 'اسٹاکس، فنڈز' : 'Shares & stocks',
                      controller: _investmentsController,
                      prefix: input.currency.symbol,
                      onChanged: (v) => notifier.setInvestments(_parse(v)),
                    ),
                    ZakatLedgerRow(
                      icon: PhosphorIcons.storefront,
                      label: isUrdu ? 'تجارتی مال' : 'Business Stock',
                      hint: isUrdu ? 'فروخت کے لیے سامان' : 'Goods for sale',
                      controller: _inventoryController,
                      prefix: input.currency.symbol,
                      onChanged: (v) =>
                          notifier.setBusinessInventory(_parse(v)),
                    ),
                    ZakatLedgerRow(
                      icon: PhosphorIcons.handCoins,
                      label: isUrdu ? 'قابلِ وصول رقم' : 'Receivables',
                      hint: isUrdu ? 'دوسروں کے ذمے قرض' : 'Money owed to you',
                      controller: _receivablesController,
                      prefix: input.currency.symbol,
                      onChanged: (v) => notifier.setReceivables(_parse(v)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 4. Deductions
                ZakatLedgerGroup(
                  title: isUrdu ? 'قرض اور واجبات' : 'Deductions',
                  children: [
                    ZakatLedgerRow(
                      icon: PhosphorIcons.receipt,
                      label: isUrdu ? 'فوری قرض اور بلز' : 'Debts & Bills Due',
                      hint: isUrdu
                          ? 'نصاب سے پہلے منہا ہو گا'
                          : 'Subtracted before Nisab',
                      controller: _debtsController,
                      prefix: input.currency.symbol,
                      onChanged: (v) => notifier.setDebts(_parse(v)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: HubSheetSecondaryButton(
                        icon: HubIcons.reset,
                        label: isUrdu ? 'ری سیٹ' : 'Reset',
                        onTap: _handleReset,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: HubSheetPrimaryButton(
                        icon: PhosphorIcons.copy,
                        label: isUrdu ? 'تفصیل کاپی کریں' : 'Copy Summary',
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(
                              text: result.buildSummaryText(isUrdu: isUrdu),
                            ),
                          );
                          showHubToast(
                            context,
                            isUrdu
                                ? 'زکوٰۃ کی تفصیل کاپی ہو گئی'
                                : 'Zakat summary copied to clipboard',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
