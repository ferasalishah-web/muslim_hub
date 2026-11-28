import 'dart:io';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:muslim_hub/core/components/artwork/prayer_thumbnail_artwork.dart';

final prayerArtworkCacheServiceProvider =
    Provider<PrayerArtworkCacheService>((ref) {
  return PrayerArtworkCacheService();
});

class PrayerArtworkCacheService {
  static const Map<PrayerThumbnailType, String> _assetPaths = {
    PrayerThumbnailType.fajr: 'assets/images/fajr.webp',
    PrayerThumbnailType.dhuhr: 'assets/images/dhuhr.webp',
    PrayerThumbnailType.noon: 'assets/images/dhuhr.webp',
    PrayerThumbnailType.asr: 'assets/images/asr.webp',
    PrayerThumbnailType.maghrib: 'assets/images/maghrib.webp',
    PrayerThumbnailType.sunset: 'assets/images/maghrib.webp',
    PrayerThumbnailType.isha: 'assets/images/isha.webp',
    PrayerThumbnailType.tahajjud: 'assets/images/isha.webp',
  };

  /// Returns the cached file if already extracted from assets or storage,
  /// otherwise extracts the local ultra-HD asset to application storage.
  Future<File?> getLocalImageFile(PrayerThumbnailType type) async {
    final assetPath = _assetPaths[type];
    if (assetPath == null) return null;

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final targetFile = File('${docDir.path}/${type.name}_v2.webp');
      if (await targetFile.exists() && await targetFile.length() > 0) {
        return targetFile;
      }
      return await downloadAndCache(type);
    } catch (_) {
      return null;
    }
  }

  /// Copies the local high-res WebP asset into local application cache atomically.
  Future<File?> downloadAndCache(PrayerThumbnailType type) async {
    final assetPath = _assetPaths[type];
    if (assetPath == null) return null;

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final targetFile = File('${docDir.path}/${type.name}_v2.webp');
      final tempFile = File('${docDir.path}/${type.name}_v2.tmp');

      final byteData = await rootBundle.load(assetPath);
      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      await tempFile.writeAsBytes(bytes, flush: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(targetFile.path);
      return targetFile;
    } catch (_) {
      return null;
    }
  }
}

