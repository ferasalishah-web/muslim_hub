import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/quran_models.dart';

QuranData? _cachedQuranData;
Future<QuranData>? _loadingFuture;

/// Synchronous getter if Quran data is already loaded in memory
QuranData? get cachedQuranDataSync => _cachedQuranData;

/// Eager preloader to decompress & decode unified Quran metadata + official QUL
/// IndoPak text (114 Surahs / 6,236 ayahs) from a single gzipped asset in a
/// background isolate.
Future<QuranData> preloadQuranData() async {
  if (_cachedQuranData != null) return _cachedQuranData!;
  if (_loadingFuture != null) return _loadingFuture!;

  _loadingFuture = () async {
    final byteData = await rootBundle.load('assets/quran.json.gz');
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
    final data = await compute(parseGzippedQuranData, bytes);
    _cachedQuranData = data;
    return data;
  }();

  return _loadingFuture!;
}

final quranDataProvider = FutureProvider<QuranData>((ref) async {
  ref.keepAlive();
  if (_cachedQuranData != null) {
    return _cachedQuranData!;
  }
  return preloadQuranData();
});

QuranData parseGzippedQuranData(
  Uint8List rawBytes, {
  Map<String, String>? indopakByVerseKey,
}) {
  final decompressed = utf8.decode(gzip.decode(rawBytes));
  final json = jsonDecode(decompressed) as Map<String, dynamic>;
  final dataJson = json['data'] as Map<String, dynamic>;
  return QuranData.fromJson(dataJson, indopakByVerseKey: indopakByVerseKey);
}
