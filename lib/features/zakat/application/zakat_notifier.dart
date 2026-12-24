import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/zakat/data/zakat_live_rates_service.dart';
import 'package:muslim_hub/features/zakat/domain/zakat_calculator_model.dart';

final zakatLiveRatesServiceProvider = Provider<ZakatLiveRatesService>(
  (_) => const ZakatLiveRatesService(),
);

final zakatLiveRatesProvider = FutureProvider<ZakatLiveRatesSnapshot?>((
  ref,
) async {
  if (isTestBinding) return null;
  return ref.read(zakatLiveRatesServiceProvider).loadRates();
});

/// Clean, scalable Riverpod state notifier for the Zakat Calculator.
class ZakatNotifier extends Notifier<ZakatCalculationInput> {
  ZakatLiveRatesSnapshot? _liveSnapshot;
  bool _manualRateOverride = false;

  @override
  ZakatCalculationInput build() {
    const currency = ZakatCurrenciesCatalog.defaultCurrency;
    return ZakatCalculationInput(
      currency: currency,
      goldRatePerGram: currency.defaultGoldPerGram,
      silverRatePerGram: currency.defaultSilverPerGram,
    );
  }

  bool get hasLiveRatesForCurrentCurrency {
    final snap = _liveSnapshot;
    if (snap == null) return false;
    return snap.goldPerGramFor(state.currency.code) != null &&
        snap.silverPerGramFor(state.currency.code) != null;
  }

  String? get liveRatesDate => _liveSnapshot?.date;

  /// Applies fetched live per-gram rates unless the user has manually edited
  /// a custom local Sarafa rate.
  void applyLiveRates(ZakatLiveRatesSnapshot snapshot) {
    _liveSnapshot = snapshot;
    if (_manualRateOverride) return;
    final gold = snapshot.goldPerGramFor(state.currency.code);
    final silver = snapshot.silverPerGramFor(state.currency.code);
    if (gold != null && silver != null) {
      state = state.copyWith(
        goldRatePerGram: gold,
        silverRatePerGram: silver,
      );
    }
  }

  void setCurrency(ZakatCurrency currency) {
    _manualRateOverride = false;
    final liveGold = _liveSnapshot?.goldPerGramFor(currency.code);
    final liveSilver = _liveSnapshot?.silverPerGramFor(currency.code);
    state = state.copyWith(
      currency: currency,
      goldRatePerGram: liveGold ?? currency.defaultGoldPerGram,
      silverRatePerGram: liveSilver ?? currency.defaultSilverPerGram,
    );
  }

  void setNisabStandard(NisabStandard standard) {
    state = state.copyWith(nisabStandard: standard);
  }

  void setWeightUnit(MetalWeightUnit unit) {
    state = state.copyWith(weightUnit: unit);
  }

  void setGoldRatePerGram(double value) {
    _manualRateOverride = true;
    state = state.copyWith(goldRatePerGram: value);
  }

  void setSilverRatePerGram(double value) {
    _manualRateOverride = true;
    state = state.copyWith(silverRatePerGram: value);
  }

  void setCashAndBank(double value) =>
      state = state.copyWith(cashAndBank: value);

  void setGoldWeight(double value) => state = state.copyWith(goldWeight: value);

  void setSilverWeight(double value) =>
      state = state.copyWith(silverWeight: value);

  void setInvestments(double value) =>
      state = state.copyWith(investmentsAndShares: value);

  void setBusinessInventory(double value) =>
      state = state.copyWith(businessInventory: value);

  void setReceivables(double value) =>
      state = state.copyWith(receivables: value);

  void setDebts(double value) =>
      state = state.copyWith(debtsAndBillsDue: value);

  void resetValues() {
    _manualRateOverride = false;
    final c = state.currency;
    final liveGold = _liveSnapshot?.goldPerGramFor(c.code);
    final liveSilver = _liveSnapshot?.silverPerGramFor(c.code);
    state = ZakatCalculationInput(
      currency: c,
      nisabStandard: state.nisabStandard,
      weightUnit: state.weightUnit,
      goldRatePerGram: liveGold ?? c.defaultGoldPerGram,
      silverRatePerGram: liveSilver ?? c.defaultSilverPerGram,
    );
  }
}

final zakatNotifierProvider =
    NotifierProvider<ZakatNotifier, ZakatCalculationInput>(ZakatNotifier.new);

final zakatResultProvider = Provider<ZakatCalculationResult>((ref) {
  return ref.watch(zakatNotifierProvider).compute();
});
