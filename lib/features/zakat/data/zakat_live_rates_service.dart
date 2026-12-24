import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Live Gold (`XAU`) and Silver (`XAG`) per-gram market rates across 120+
/// currencies fetched from the free open-source `fawazahmed0/currency-api`
/// dataset (jsDelivr CDN + Cloudflare Pages mirror fallback).
class ZakatLiveRatesSnapshot {
  const ZakatLiveRatesSnapshot({
    required this.date,
    required this.goldPerGramByCode,
    required this.silverPerGramByCode,
    this.isFromCache = false,
  });

  final String date;
  final Map<String, double> goldPerGramByCode;
  final Map<String, double> silverPerGramByCode;
  final bool isFromCache;

  double? goldPerGramFor(String currencyCode) =>
      goldPerGramByCode[currencyCode.toUpperCase()];

  double? silverPerGramFor(String currencyCode) =>
      silverPerGramByCode[currencyCode.toUpperCase()];

  Map<String, dynamic> toJson() => {
    'date': date,
    'gold': goldPerGramByCode,
    'silver': silverPerGramByCode,
  };

  static ZakatLiveRatesSnapshot? fromCacheJson(String raw) {
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final date = decoded['date'] as String?;
      final goldMap = decoded['gold'] as Map<String, dynamic>?;
      final silverMap = decoded['silver'] as Map<String, dynamic>?;
      if (date == null || goldMap == null || silverMap == null) return null;
      return ZakatLiveRatesSnapshot(
        date: date,
        goldPerGramByCode: goldMap.map(
          (k, v) => MapEntry(k.toUpperCase(), (v as num).toDouble()),
        ),
        silverPerGramByCode: silverMap.map(
          (k, v) => MapEntry(k.toUpperCase(), (v as num).toDouble()),
        ),
        isFromCache: true,
      );
    } catch (_) {
      return null;
    }
  }
}

class ZakatLiveRatesService {
  const ZakatLiveRatesService();

  /// Exact grams in 1 international Troy Ounce.
  static const double gramsPerTroyOunce = 31.1034768;

  static const _cacheKey = 'zakat_live_metal_rates_v1';
  static const _timeout = Duration(seconds: 6);

  static const _goldEndpoints = [
    'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/xau.json',
    'https://latest.currency-api.pages.dev/v1/currencies/xau.json',
  ];

  static const _silverEndpoints = [
    'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/xag.json',
    'https://latest.currency-api.pages.dev/v1/currencies/xag.json',
  ];

  /// Returns today's cached snapshot if fresh, otherwise fetches live `XAU`
  /// & `XAG` rates and caches them permanently in [SharedPreferences].
  /// Falls back cleanly to the last cached snapshot if offline.
  Future<ZakatLiveRatesSnapshot?> loadRates() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedRaw = prefs.getString(_cacheKey);
    final cached =
        cachedRaw != null ? ZakatLiveRatesSnapshot.fromCacheJson(cachedRaw) : null;

    final todayIso = _todayIsoDate();
    if (cached != null && cached.date == todayIso) {
      return cached;
    }

    try {
      final results = await Future.wait([
        _fetchJsonWithFallback(_goldEndpoints),
        _fetchJsonWithFallback(_silverEndpoints),
      ]);
      final goldJson = results[0];
      final silverJson = results[1];
      if (goldJson != null && silverJson != null) {
        final snapshot = parseSnapshot(
          goldJson: goldJson,
          silverJson: silverJson,
        );
        if (snapshot != null) {
          await prefs.setString(_cacheKey, jsonEncode(snapshot.toJson()));
          return snapshot;
        }
      }
    } catch (_) {
      // Offline or transient network error — return last cached rates cleanly.
    }

    return cached;
  }

  /// Pure parser converting raw `xau.json` + `xag.json` payloads (per Troy
  /// Ounce) into per-gram prices keyed by uppercase ISO currency code.
  static ZakatLiveRatesSnapshot? parseSnapshot({
    required Map<String, dynamic> goldJson,
    required Map<String, dynamic> silverJson,
  }) {
    final date = (goldJson['date'] ?? silverJson['date']) as String?;
    final rawGold = goldJson['xau'] as Map<String, dynamic>?;
    final rawSilver = silverJson['xag'] as Map<String, dynamic>?;
    if (date == null || rawGold == null || rawSilver == null) return null;

    final goldPerGram = <String, double>{};
    for (final entry in rawGold.entries) {
      final val = entry.value;
      if (val is num && val > 0) {
        goldPerGram[entry.key.toUpperCase()] = _roundPrice(
          val.toDouble() / gramsPerTroyOunce,
        );
      }
    }

    final silverPerGram = <String, double>{};
    for (final entry in rawSilver.entries) {
      final val = entry.value;
      if (val is num && val > 0) {
        silverPerGram[entry.key.toUpperCase()] = _roundPrice(
          val.toDouble() / gramsPerTroyOunce,
        );
      }
    }

    if (goldPerGram.isEmpty || silverPerGram.isEmpty) return null;

    return ZakatLiveRatesSnapshot(
      date: date,
      goldPerGramByCode: goldPerGram,
      silverPerGramByCode: silverPerGram,
      isFromCache: false,
    );
  }

  static double _roundPrice(double raw) {
    if (raw >= 100) return raw.roundToDouble();
    return (raw * 100).roundToDouble() / 100;
  }

  static String _todayIsoDate() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  Future<Map<String, dynamic>?> _fetchJsonWithFallback(
    List<String> urls,
  ) async {
    for (final url in urls) {
      try {
        final response = await http.get(Uri.parse(url)).timeout(_timeout);
        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) return decoded;
        }
      } catch (_) {
        // Try next mirror.
      }
    }
    return null;
  }
}

