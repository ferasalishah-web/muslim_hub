import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Diagnostic snapshot of the 16-Line Mushaf permanent offline storage on device.
@immutable
class HafiziMushafOfflineStatus {
  const HafiziMushafOfflineStatus({
    required this.downloadedPages,
    required this.totalPages,
    required this.totalBytes,
  });

  static const HafiziMushafOfflineStatus empty = HafiziMushafOfflineStatus(
    downloadedPages: 0,
    totalPages: HafiziPageCacheManager.totalPagesCount,
    totalBytes: 0,
  );

  final int downloadedPages;
  final int totalPages;
  final int totalBytes;

  bool get isComplete => downloadedPages >= totalPages;

  double get progress =>
      totalPages == 0 ? 0.0 : (downloadedPages / totalPages).clamp(0.0, 1.0);

  String get formattedSize {
    if (totalBytes <= 0) return '0 MB';
    final mb = totalBytes / (1024 * 1024);
    if (mb < 1) {
      final kb = (totalBytes / 1024).round();
      return '$kb KB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }
}

/// Manages permanent offline storage and multi-origin retrieval of 16-Line Quran
/// 5K HD WebP pages (`002.webp` to `549.webp`).
///
/// Pages are saved inside the app's permanent [getApplicationDocumentsDirectory]
/// (`quran_16_line/`), NOT inside temporary OS cache — so clearing device cache
/// never deletes the downloaded Mushaf and pages open in 0ms completely offline.
class HafiziPageCacheManager {
  HafiziPageCacheManager._();

  static const String cacheKey = 'quran_16_line_hd_cache';
  static const String permanentFolderName = 'quran_16_line';
  static const int minPageNumber = 2;
  static const int maxPageNumber = 549;
  static const int totalPagesCount = maxPageNumber - minPageNumber + 1;

  /// Primary CDN for 16-Line Quran 5K WebP pages (owned release).
  static const String defaultCdnBaseUrl =
      'https://github.com/ferasalishah-web/mulsim_hub_16_lines_quran/releases/download/v1';

  /// Secondary mirror fallback URL for high availability.
  static const String defaultFallbackCdnBaseUrl =
      'https://github.com/vincenzoh-gh/16-Line-Quran/releases/download/v2';

  static String _primaryBaseUrl = defaultCdnBaseUrl;
  static String? _fallbackBaseUrl = defaultFallbackCdnBaseUrl;
  static Directory? _cachedPermanentDir;

  /// Test hook allowing unit tests to supply an isolated temp directory.
  @visibleForTesting
  static Future<Directory> Function()? storageDirectoryOverride;

  /// Clears memoized storage directory (primarily for tests).
  @visibleForTesting
  static void resetTestState() {
    _cachedPermanentDir = null;
    _primaryBaseUrl = defaultCdnBaseUrl;
    _fallbackBaseUrl = null;
    _inFlight.clear();
  }

  static final Map<int, Future<File>> _inFlight = <int, Future<File>>{};
  static final StreamController<int> _pageSavedController =
      StreamController<int>.broadcast();
  static http.Client _defaultClient = http.Client();

  /// Emits normalized page numbers whenever a Mushaf page is saved offline,
  /// allowing any waiting/errored reader page to recover automatically.
  static Stream<int> get pageSavedStream => _pageSavedController.stream;

  /// Legacy disk cache manager retained to seamlessly migrate previously
  /// cached pages into permanent device storage.
  static final CacheManager cache = CacheManager(
    Config(
      cacheKey,
      stalePeriod: const Duration(days: 365),
      maxNrOfCacheObjects: 600,
      repo: JsonCacheInfoRepository(databaseName: cacheKey),
      fileService: HttpFileService(),
    ),
  );

  /// Updates Primary & Fallback base URLs at runtime (e.g. from Remote Config).
  static void configureCdnUrls({
    required String primaryBaseUrl,
    String? fallbackBaseUrl,
  }) {
    _primaryBaseUrl = primaryBaseUrl.replaceAll(RegExp(r'/+$'), '');
    _fallbackBaseUrl = fallbackBaseUrl?.replaceAll(RegExp(r'/+$'), '');
  }

  /// Normalizes a printed Mushaf page index into [2..549].
  static int normalizePageNumber(int pageNumber) =>
      pageNumber.clamp(minPageNumber, maxPageNumber);

  /// Canonical file name for a Mushaf page (e.g. `002.webp`).
  static String fileNameForPage(int pageNumber) {
    final normalized = normalizePageNumber(pageNumber);
    return '${normalized.toString().padLeft(3, '0')}.webp';
  }

  /// Resolves the direct URL for a 16-line Quran page (pages 2 to 549).
  ///
  /// Page 1 (Title/Fatiha) maps to `002.webp`.
  static String getPageUrl(int pageNumber, {String? baseUrl}) {
    final base = (baseUrl ?? _primaryBaseUrl).replaceAll(RegExp(r'/+$'), '');
    return '$base/${fileNameForPage(pageNumber)}';
  }

  /// Ordered URLs to attempt when downloading a page (Primary -> Fallback).
  static List<String> getCandidateUrls(int pageNumber) {
    final primary = getPageUrl(pageNumber, baseUrl: _primaryBaseUrl);
    final fallback = _fallbackBaseUrl;
    if (fallback != null && fallback.isNotEmpty && fallback != _primaryBaseUrl) {
      return [primary, getPageUrl(pageNumber, baseUrl: fallback)];
    }
    return [primary];
  }

  /// Resolves and ensures the permanent storage directory exists.
  static Future<Directory> getPermanentDirectory() async {
    if (_cachedPermanentDir != null && await _cachedPermanentDir!.exists()) {
      return _cachedPermanentDir!;
    }
    final baseDir = storageDirectoryOverride != null
        ? await storageDirectoryOverride!()
        : await getApplicationDocumentsDirectory();
    final targetDir = Directory('${baseDir.path}/$permanentFolderName');
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    _cachedPermanentDir = targetDir;
    return targetDir;
  }

  /// Synchronously returns the permanent local [File] once the storage directory
  /// has been resolved, enabling 0ms instant page flips with zero flicker.
  static File? getLocalPageFileSync(int pageNumber) {
    final dir = _cachedPermanentDir;
    if (dir == null) return null;
    try {
      final file = File('${dir.path}/${fileNameForPage(pageNumber)}');
      if (file.existsSync() && file.lengthSync() > 1024) {
        return file;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Returns the permanent local [File] if the page is already saved on device,
  /// or `null` if it hasn't been downloaded yet. Never throws on missing plugins.
  static Future<File?> getLocalPageFile(int pageNumber) async {
    try {
      final dir = await getPermanentDirectory();
      final file = File('${dir.path}/${fileNameForPage(pageNumber)}');
      if (await file.exists()) {
        final len = await file.length();
        if (len > 1024) {
          return file;
        }
        // Clean up corrupt/empty stub if present
        await file.delete();
      }
      return await _tryMigrateFromLegacyCache(pageNumber, file);
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _tryMigrateFromLegacyCache(
    int pageNumber,
    File targetFile,
  ) async {
    if (storageDirectoryOverride != null) return null;
    try {
      final url = getPageUrl(pageNumber);
      final cached = await cache.getFileFromCache(url);
      if (cached != null && await cached.file.exists()) {
        final len = await cached.file.length();
        if (len > 1024) {
          final bytes = await cached.file.readAsBytes();
          return await _writeAtomically(targetFile, bytes);
        }
      }
    } catch (_) {
      // Legacy migration is best-effort only.
    }
    return null;
  }

  /// Checks if a specific page is permanently saved on the device.
  static Future<bool> isPageCached(int pageNumber) async {
    return (await getLocalPageFile(pageNumber)) != null;
  }

  static int _tempFileCounter = 0;

  /// Returns the permanent [File] immediately if offline-cached, or downloads it
  /// once from Primary -> Fallback CDN and saves it permanently on device.
  ///
  /// Concurrent calls for the same [pageNumber] share one in-flight pipeline
  /// covering local lookup, legacy migration, and network download so disk
  /// writes never race.
  static Future<File> getOrDownloadPage(
    int pageNumber, {
    http.Client? client,
  }) async {
    final normalized = normalizePageNumber(pageNumber);

    final syncFile = getLocalPageFileSync(normalized);
    if (syncFile != null) return syncFile;

    final pending = _inFlight[normalized];
    if (pending != null) return pending;

    final future = _resolveOrDownload(
      normalized,
      customClient: client,
    );
    _inFlight[normalized] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(normalized);
    }
  }

  static Future<File> _resolveOrDownload(
    int pageNumber, {
    http.Client? customClient,
  }) async {
    final existing = await getLocalPageFile(pageNumber);
    if (existing != null) {
      _pageSavedController.add(pageNumber);
      return existing;
    }

    final file = await _downloadAndPersist(
      pageNumber,
      customClient: customClient,
    );
    _pageSavedController.add(pageNumber);
    return file;
  }

  /// Removes a cached page file from permanent storage (e.g. before force-retry).
  static Future<void> invalidatePage(int pageNumber) async {
    try {
      final dir = await getPermanentDirectory();
      final file = File('${dir.path}/${fileNameForPage(pageNumber)}');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }

  static Future<File> _downloadAndPersist(
    int pageNumber, {
    http.Client? customClient,
  }) async {
    final dir = await getPermanentDirectory();
    final targetFile = File('${dir.path}/${fileNameForPage(pageNumber)}');

    Object? lastError;
    for (final url in getCandidateUrls(pageNumber)) {
      for (int attempt = 0; attempt < 2; attempt++) {
        final activeClient = customClient ?? _defaultClient;
        try {
          final response = await activeClient
              .get(
                Uri.parse(url),
                headers: const {
                  'User-Agent': 'MuslimHub/1.0 (Android; Flutter)',
                  'Accept': 'image/webp,image/*,*/*;q=0.8',
                },
              )
              .timeout(const Duration(seconds: 35));

          if (response.statusCode == 200 &&
              _isValidWebpPayload(response.bodyBytes)) {
            return await _writeAtomically(targetFile, response.bodyBytes);
          }
          lastError = HttpException(
            'Unexpected response (${response.statusCode}, ${response.bodyBytes.length} bytes)',
            uri: Uri.parse(url),
          );
          if (response.statusCode >= 400 && response.statusCode < 500) {
            break;
          }
        } catch (e) {
          lastError = e;
          debugPrint(
            '[HafiziPageCacheManager] Page $pageNumber attempt ${attempt + 1} failed ($url): $e',
          );
          if (customClient == null) {
            _defaultClient.close();
            _defaultClient = http.Client();
          }
        }

        if (attempt == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
        }
      }
    }

    throw lastError ?? Exception('Failed to download Mushaf page $pageNumber');
  }

  static bool _isValidWebpPayload(Uint8List bytes) {
    if (bytes.length < 1024) return false;
    // WebP files begin with ASCII "RIFF" and have "WEBP" at offset 8..11
    final isRiff =
        bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46;
    final isWebp =
        bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50;
    return isRiff && isWebp;
  }

  static Future<File> _writeAtomically(File targetFile, Uint8List bytes) async {
    final id = ++_tempFileCounter;
    final tempFile = File('${targetFile.path}.$id.tmp');
    await tempFile.writeAsBytes(bytes, flush: true);
    if (await targetFile.exists()) {
      await tempFile.delete();
      return targetFile;
    }
    return tempFile.rename(targetFile.path);
  }

  /// Silently pre-fetches a single page into permanent storage.
  static Future<void> precachePage(int pageNumber) async {
    try {
      await getOrDownloadPage(pageNumber);
    } catch (_) {
      // Best-effort prefetch; swallow transient offline errors.
    }
  }

  /// Scans permanent phone storage to report how many Mushaf pages are saved offline.
  static Future<HafiziMushafOfflineStatus> getOfflineStatus() async {
    try {
      final dir = await getPermanentDirectory();
      if (!await dir.exists()) return HafiziMushafOfflineStatus.empty;

      int count = 0;
      int totalBytes = 0;
      final pageFilePattern = RegExp(r'^(\d{3})\.webp$');

      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isNotEmpty
            ? entity.uri.pathSegments.last
            : '';
        final match = pageFilePattern.firstMatch(name);
        if (match == null) continue;
        final pageNum = int.tryParse(match.group(1)!) ?? 0;
        if (pageNum < minPageNumber || pageNum > maxPageNumber) continue;

        final size = await entity.length();
        if (size > 1024) {
          count++;
          totalBytes += size;
        }
      }

      return HafiziMushafOfflineStatus(
        downloadedPages: count.clamp(0, totalPagesCount),
        totalPages: totalPagesCount,
        totalBytes: totalBytes,
      );
    } catch (_) {
      return HafiziMushafOfflineStatus.empty;
    }
  }

  /// Removes all permanently saved Mushaf pages from the device.
  static Future<void> deleteAllOfflinePages() async {
    try {
      final dir = await getPermanentDirectory();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
      await cache.emptyCache();
    } catch (_) {
      // Ignore cleanup errors cleanly.
    }
  }

  /// Downloads all 548 pages (`2..549`) into permanent storage, skipping already-saved
  /// pages so interrupted downloads resume seamlessly.
  static Stream<double> downloadCompleteQuran({
    int concurrency = 4,
    bool Function()? isCancelled,
    http.Client? client,
  }) async* {
    int completed = 0;

    for (int p = minPageNumber; p <= maxPageNumber; p += concurrency) {
      if (isCancelled != null && isCancelled()) break;

      final batch = <Future<void>>[];
      for (int i = 0; i < concurrency && (p + i) <= maxPageNumber; i++) {
        final pageNum = p + i;
        batch.add(() async {
          try {
            await getOrDownloadPage(pageNum, client: client);
          } catch (_) {
            // Continue remaining pages; user can retry missing pages anytime.
          }
        }());
      }
      await Future.wait(batch);
      completed += batch.length;
      yield (completed / totalPagesCount).clamp(0.0, 1.0);
    }
  }
}
