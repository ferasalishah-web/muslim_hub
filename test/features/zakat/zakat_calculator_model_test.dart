import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/features/zakat/data/zakat_live_rates_service.dart';
import 'package:muslim_hub/features/zakat/domain/zakat_calculator_model.dart';

void main() {
  group('ZakatLiveRatesService', () {
    test('converts Troy Ounce XAU/XAG payloads to per-gram rates accurately', () {
      final snapshot = ZakatLiveRatesService.parseSnapshot(
        goldJson: {
          'date': '2026-12-22',
          'xau': {'pkr': 762035.0, 'usd': 2737.1, 'sar': 10264.1},
        },
        silverJson: {
          'date': '2026-12-22',
          'xag': {'pkr': 9175.5, 'usd': 32.66, 'sar': 122.5},
        },
      );

      expect(snapshot, isNotNull);
      expect(snapshot!.date, '2026-12-22');
      expect(
        snapshot.goldPerGramFor('PKR'),
        closeTo(762035.0 / ZakatLiveRatesService.gramsPerTroyOunce, 1.0),
      );
      expect(
        snapshot.goldPerGramFor('USD'),
        closeTo(2737.1 / ZakatLiveRatesService.gramsPerTroyOunce, 0.05),
      );
      expect(
        snapshot.silverPerGramFor('SAR'),
        closeTo(122.5 / ZakatLiveRatesService.gramsPerTroyOunce, 0.05),
      );
    });
  });

  group('ZakatCurrenciesCatalog', () {
    test('provides 100+ worldwide currencies with searchable lookup', () {
      expect(ZakatCurrenciesCatalog.all.length, greaterThanOrEqualTo(110));
      expect(ZakatCurrenciesCatalog.byCode('PKR').symbol, 'Rs');
      expect(ZakatCurrenciesCatalog.byCode('SAR').code, 'SAR');
      expect(ZakatCurrenciesCatalog.search('riyal').isNotEmpty, isTrue);
      expect(ZakatCurrenciesCatalog.search('پاکستانی').first.code, 'PKR');
    });
  });

  group('ZakatCalculationInput', () {
    test('returns 0 Zakat when net wealth is below Silver Nisab', () {
      final input = ZakatCalculationInput(
        currency: ZakatCurrenciesCatalog.byCode('PKR'),
        nisabStandard: NisabStandard.silver,
        goldRatePerGram: 24500,
        silverRatePerGram: 300,
        cashAndBank: 100000,
      );
      final result = input.compute();

      expect(result.nisabThreshold, closeTo(612.36 * 300, 0.01));
      expect(result.isEligible, isFalse);
      expect(result.zakatPayable, 0.0);
    });

    test('computes exact 2.5% when net wealth meets or exceeds Nisab', () {
      final input = ZakatCalculationInput(
        currency: ZakatCurrenciesCatalog.byCode('PKR'),
        nisabStandard: NisabStandard.silver,
        goldRatePerGram: 24500,
        silverRatePerGram: 300,
        cashAndBank: 500000,
        debtsAndBillsDue: 100000,
      );
      final result = input.compute();

      expect(result.netZakatableWealth, 400000);
      expect(result.isEligible, isTrue);
      expect(result.zakatPayable, closeTo(10000, 0.01));
    });

    test('converts Gold Tola (11.664g) accurately and respects Gold Nisab', () {
      final input = ZakatCalculationInput(
        currency: ZakatCurrenciesCatalog.byCode('USD'),
        nisabStandard: NisabStandard.gold,
        weightUnit: MetalWeightUnit.tola,
        goldRatePerGram: 100,
        silverRatePerGram: 1,
        goldWeight: 8,
      );
      final result = input.compute();

      expect(result.goldValue, closeTo(8 * 11.664 * 100, 0.01));
      expect(result.isEligible, isTrue);
      expect(result.zakatPayable, closeTo(result.goldValue * 0.025, 0.01));
    });

    test('builds clean English and Urdu summary text', () {
      final input = ZakatCalculationInput(
        currency: ZakatCurrenciesCatalog.byCode('PKR'),
        goldRatePerGram: 24500,
        silverRatePerGram: 295,
        cashAndBank: 400000,
      );
      final result = input.compute();

      expect(
        result.buildSummaryText(isUrdu: false),
        contains('Zakat Payable (2.5%)'),
      );
      expect(
        result.buildSummaryText(isUrdu: true),
        contains('واجب الادا زکوٰۃ (2.5%)'),
      );
    });
  });
}
