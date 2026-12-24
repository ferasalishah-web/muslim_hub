import 'package:intl/intl.dart';
import 'package:muslim_hub/features/zakat/data/zakat_currencies_catalog.dart';

export 'package:muslim_hub/features/zakat/data/zakat_currencies_catalog.dart'
    show ZakatCurrency, ZakatCurrenciesCatalog;

/// Standard classical Islamic Nisab thresholds:
/// - Silver: 52.5 tolas = 612.36 grams (recommended / safer for those in need)
/// - Gold: 7.5 tolas = 87.48 grams
enum NisabStandard {
  silver(grams: 612.36, tolas: 52.5),
  gold(grams: 87.48, tolas: 7.5);

  const NisabStandard({required this.grams, required this.tolas});

  final double grams;
  final double tolas;
}

/// Supported precious-metal weight units (1 tola = 11.664 grams).
enum MetalWeightUnit {
  tola(gramsPerUnit: 11.664),
  gram(gramsPerUnit: 1.0);

  const MetalWeightUnit({required this.gramsPerUnit});

  final double gramsPerUnit;
}

class ZakatCalculationInput {
  const ZakatCalculationInput({
    this.currency = ZakatCurrenciesCatalog.defaultCurrency,
    this.nisabStandard = NisabStandard.silver,
    this.weightUnit = MetalWeightUnit.tola,
    required this.goldRatePerGram,
    required this.silverRatePerGram,
    this.cashAndBank = 0,
    this.goldWeight = 0,
    this.silverWeight = 0,
    this.investmentsAndShares = 0,
    this.businessInventory = 0,
    this.receivables = 0,
    this.debtsAndBillsDue = 0,
  });

  final ZakatCurrency currency;
  final NisabStandard nisabStandard;
  final MetalWeightUnit weightUnit;
  final double goldRatePerGram;
  final double silverRatePerGram;
  final double cashAndBank;
  final double goldWeight;
  final double silverWeight;
  final double investmentsAndShares;
  final double businessInventory;
  final double receivables;
  final double debtsAndBillsDue;

  ZakatCalculationInput copyWith({
    ZakatCurrency? currency,
    NisabStandard? nisabStandard,
    MetalWeightUnit? weightUnit,
    double? goldRatePerGram,
    double? silverRatePerGram,
    double? cashAndBank,
    double? goldWeight,
    double? silverWeight,
    double? investmentsAndShares,
    double? businessInventory,
    double? receivables,
    double? debtsAndBillsDue,
  }) {
    return ZakatCalculationInput(
      currency: currency ?? this.currency,
      nisabStandard: nisabStandard ?? this.nisabStandard,
      weightUnit: weightUnit ?? this.weightUnit,
      goldRatePerGram: goldRatePerGram ?? this.goldRatePerGram,
      silverRatePerGram: silverRatePerGram ?? this.silverRatePerGram,
      cashAndBank: cashAndBank ?? this.cashAndBank,
      goldWeight: goldWeight ?? this.goldWeight,
      silverWeight: silverWeight ?? this.silverWeight,
      investmentsAndShares: investmentsAndShares ?? this.investmentsAndShares,
      businessInventory: businessInventory ?? this.businessInventory,
      receivables: receivables ?? this.receivables,
      debtsAndBillsDue: debtsAndBillsDue ?? this.debtsAndBillsDue,
    );
  }

  ZakatCalculationResult compute() {
    final safeGoldRate = goldRatePerGram < 0 ? 0.0 : goldRatePerGram;
    final safeSilverRate = silverRatePerGram < 0 ? 0.0 : silverRatePerGram;

    final goldGrams =
        (goldWeight < 0 ? 0.0 : goldWeight) * weightUnit.gramsPerUnit;
    final silverGrams =
        (silverWeight < 0 ? 0.0 : silverWeight) * weightUnit.gramsPerUnit;

    final goldValue = goldGrams * safeGoldRate;
    final silverValue = silverGrams * safeSilverRate;
    final cash = cashAndBank < 0 ? 0.0 : cashAndBank;
    final investments = investmentsAndShares < 0 ? 0.0 : investmentsAndShares;
    final inventory = businessInventory < 0 ? 0.0 : businessInventory;
    final moneyOwed = receivables < 0 ? 0.0 : receivables;
    final liabilities = debtsAndBillsDue < 0 ? 0.0 : debtsAndBillsDue;

    final totalAssets =
        cash + goldValue + silverValue + investments + inventory + moneyOwed;
    final netWealth = (totalAssets - liabilities).clamp(0.0, double.infinity);

    final nisabThreshold = nisabStandard == NisabStandard.silver
        ? NisabStandard.silver.grams * safeSilverRate
        : NisabStandard.gold.grams * safeGoldRate;

    final isEligible = nisabThreshold > 0 && netWealth >= nisabThreshold;
    final zakatPayable = isEligible ? netWealth * 0.025 : 0.0;

    return ZakatCalculationResult(
      currency: currency,
      nisabStandard: nisabStandard,
      goldValue: goldValue,
      silverValue: silverValue,
      totalAssets: totalAssets,
      totalLiabilities: liabilities,
      netZakatableWealth: netWealth,
      nisabThreshold: nisabThreshold,
      isEligible: isEligible,
      zakatPayable: zakatPayable,
    );
  }
}

class ZakatCalculationResult {
  const ZakatCalculationResult({
    required this.currency,
    required this.nisabStandard,
    required this.goldValue,
    required this.silverValue,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netZakatableWealth,
    required this.nisabThreshold,
    required this.isEligible,
    required this.zakatPayable,
  });

  final ZakatCurrency currency;
  final NisabStandard nisabStandard;
  final double goldValue;
  final double silverValue;
  final double totalAssets;
  final double totalLiabilities;
  final double netZakatableWealth;
  final double nisabThreshold;
  final bool isEligible;
  final double zakatPayable;

  double get nisabProgress {
    if (nisabThreshold <= 0) return 0.0;
    return (netZakatableWealth / nisabThreshold).clamp(0.0, 1.0);
  }

  String formatAmount(double amount) {
    final formatter = NumberFormat(
      currency.decimals > 0 ? '#,##0.00' : '#,##0',
    );
    return '${currency.symbol} ${formatter.format(amount)}';
  }

  /// Builds a clean, humanized summary in English or Urdu for saving/copying.
  String buildSummaryText({required bool isUrdu}) {
    final standardLabel = nisabStandard == NisabStandard.silver
        ? (isUrdu ? 'چاندی کا نصاب (52.5 تولہ)' : 'Silver Nisab (52.5 Tola)')
        : (isUrdu ? 'سونے کا نصاب (7.5 تولہ)' : 'Gold Nisab (7.5 Tola)');

    if (isUrdu) {
      final statusLine = isEligible
          ? 'واجب الادا زکوٰۃ (2.5%): ${formatAmount(zakatPayable)}'
          : 'آپ کا خالص مال نصاب سے کم ہے، اس وقت زکوٰۃ واجب نہیں۔';
      return 'زکوٰۃ کا حساب (مسلم ہب)\n'
          'معیارِ نصاب: $standardLabel\n'
          'مقدارِ نصاب: ${formatAmount(nisabThreshold)}\n'
          'کل اثاثے: ${formatAmount(totalAssets)}\n'
          'قرض اور واجبات: ${formatAmount(totalLiabilities)}\n'
          'خالص قابلِ زکوٰۃ مال: ${formatAmount(netZakatableWealth)}\n\n'
          '$statusLine';
    }

    final statusLine = isEligible
        ? 'Zakat Payable (2.5%): ${formatAmount(zakatPayable)}'
        : 'Net wealth is currently below Nisab, so no Zakat is due.';
    return 'Zakat Summary (Muslim Hub)\n'
        'Nisab Standard: $standardLabel\n'
        'Nisab Threshold: ${formatAmount(nisabThreshold)}\n'
        'Total Assets: ${formatAmount(totalAssets)}\n'
        'Deductions & Debts: ${formatAmount(totalLiabilities)}\n'
        'Net Zakatable Wealth: ${formatAmount(netZakatableWealth)}\n\n'
        '$statusLine';
  }
}
