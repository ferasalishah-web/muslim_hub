import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final reciterImageServiceProvider = Provider<ReciterImageService>((ref) {
  final client = http.Client();
  final service = ReciterImageService(client: client);
  ref.onDispose(() {
    service.dispose();
    client.close();
  });
  return service;
});

/// Emits an incrementing revision counter whenever one or more reciter
/// portraits finish loading into permanent local storage.
final reciterImagesSyncedProvider =
    NotifierProvider<ReciterImagesSyncedNotifier, int>(
      ReciterImagesSyncedNotifier.new,
    );

class ReciterImagesSyncedNotifier extends Notifier<int> {
  @override
  int build() {
    final service = ref.watch(reciterImageServiceProvider);
    final sub = service.revisionStream.listen((rev) {
      state = rev;
    });
    ref.onDispose(sub.cancel);
    return service.revision;
  }
}

class ReciterImageService {
  ReciterImageService({
    http.Client? client,
    Future<Directory> Function()? baseDirectoryProvider,
  }) : _client = client ?? http.Client(),
       _baseDirectoryProvider =
           baseDirectoryProvider ?? getApplicationDocumentsDirectory;

  static const int _minValidImageBytes = 512;
  static const int _maxConcurrentDownloads = 6;
  static const Map<String, String> _requestHeaders = {
    'User-Agent': 'MuslimHub/1.0 (Flutter; ReciterAvatarSync)',
    'Accept': 'image/webp,image/jpeg,image/png,image/*,*/*;q=0.8',
  };

  final http.Client _client;
  final Future<Directory> Function() _baseDirectoryProvider;
  final StreamController<int> _revisionController =
      StreamController<int>.broadcast();

  final Map<String, File> _memoryFiles = {};
  final Map<String, Future<File?>> _inFlightDownloads = {};
  final Set<String> _savedIdsHistory = {};

  Directory? _permanentDir;
  Future<Directory?>? _dirInitFuture;
  Future<void>? _syncFuture;
  bool _allSyncedVerified = false;
  int _revision = 0;

  Stream<int> get revisionStream => _revisionController.stream;
  int get revision => _revision;

  /// Returns true if this reciter portrait has already been saved permanently.
  bool isSavedPermanently(String identifier) {
    final sanitized = sanitizeIdentifier(identifier);
    return _memoryFiles.containsKey(sanitized) ||
        _savedIdsHistory.contains(sanitized);
  }

  /// Resolves the persistent `reciter_avatars` directory inside Application
  /// Documents (NOT temporary cache) and pre-warms the in-memory file index so
  /// subsequent lookups render synchronously on frame 1.
  Future<Directory?> getPermanentDirectory() {
    final existing = _permanentDir;
    if (existing != null && existing.existsSync()) {
      return Future.value(existing);
    }
    return _dirInitFuture ??= _initPermanentDirectory();
  }

  Future<Directory?> _initPermanentDirectory() async {
    try {
      final appDocs = await _baseDirectoryProvider();
      final recitersFolder = Directory(p.join(appDocs.path, 'reciter_avatars'));
      if (!recitersFolder.existsSync()) {
        await recitersFolder.create(recursive: true);
      }
      _permanentDir = recitersFolder;
      await _warmMemoryIndex(recitersFolder);
      return recitersFolder;
    } catch (e) {
      debugPrint('[ReciterImageService] Permanent directory unavailable: $e');
      _dirInitFuture = null;
      return null;
    }
  }

  Future<void> _warmMemoryIndex(Directory dir) async {
    var discoveredAny = false;
    try {
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final fileName = entity.uri.pathSegments.isEmpty
            ? ''
            : entity.uri.pathSegments.last;
        if (!fileName.endsWith('.jpg')) continue;
        final id = fileName.substring(0, fileName.length - 4);
        final length = await entity.length();
        if (length > _minValidImageBytes) {
          if (!_memoryFiles.containsKey(id)) {
            discoveredAny = true;
          }
          _memoryFiles[id] = entity;
          _savedIdsHistory.add(id);
        }
      }

      // Also restore any persisted history manifest metadata if present.
      final manifestFile = File(p.join(dir.path, '_history.json'));
      if (await manifestFile.exists()) {
        final raw = await manifestFile.readAsString();
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is String && item.isNotEmpty) {
              _savedIdsHistory.add(item);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('[ReciterImageService] Error warming avatar cache: $e');
    }

    if (discoveredAny) {
      _emitRevision();
    }
  }

  /// Synchronous O(1) lookup of a permanently stored avatar file.
  File? getPermanentFileSync(String identifier) {
    final sanitized = sanitizeIdentifier(identifier);
    final cached = _memoryFiles[sanitized];
    if (cached != null) return cached;

    final dir = _permanentDir;
    if (dir == null) return null;

    final file = File(p.join(dir.path, '$sanitized.jpg'));
    if (file.existsSync() && file.lengthSync() > _minValidImageBytes) {
      _memoryFiles[sanitized] = file;
      _savedIdsHistory.add(sanitized);
      return file;
    }
    return null;
  }

  /// Async lookup for a permanently saved local avatar file.
  Future<File?> getPermanentFile(String identifier) async {
    final syncHit = getPermanentFileSync(identifier);
    if (syncHit != null) return syncHit;

    try {
      final dir = await getPermanentDirectory();
      if (dir == null) return null;

      final sanitized = sanitizeIdentifier(identifier);
      final cachedAfterInit = _memoryFiles[sanitized];
      if (cachedAfterInit != null) return cachedAfterInit;

      final file = File(p.join(dir.path, '$sanitized.jpg'));
      if (await file.exists()) {
        final length = await file.length();
        if (length > _minValidImageBytes) {
          _memoryFiles[sanitized] = file;
          _savedIdsHistory.add(sanitized);
          return file;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Ensures a single reciter's image is downloaded (if missing) and saved
  /// permanently on disk. Deduplicates concurrent requests for the same ID.
  Future<File?> ensureReciterImage(String identifier, String imageUrl) {
    final sanitized = sanitizeIdentifier(identifier);
    final syncHit = _memoryFiles[sanitized];
    if (syncHit != null) return Future.value(syncHit);

    return _inFlightDownloads[sanitized] ??= _loadOrDownload(
      sanitized,
      imageUrl,
    ).whenComplete(() {
      _inFlightDownloads.remove(sanitized);
    });
  }

  Future<File?> _loadOrDownload(String sanitized, String imageUrl) async {
    final existing = await getPermanentFile(sanitized);
    if (existing != null) return existing;

    final trimmedUrl = imageUrl.trim();
    if (!trimmedUrl.startsWith('http')) return null;

    final dir = await getPermanentDirectory();
    if (dir == null) return null;

    final targetFile = File(p.join(dir.path, '$sanitized.jpg'));
    final bytes = await _fetchValidImageBytes(trimmedUrl);
    if (bytes == null) return null;

    try {
      final tempFile = File(p.join(dir.path, '$sanitized.tmp'));
      await tempFile.writeAsBytes(bytes, flush: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      final savedFile = await tempFile.rename(targetFile.path);
      _memoryFiles[sanitized] = savedFile;
      _savedIdsHistory.add(sanitized);
      await _persistHistoryManifest(dir);
      _emitRevision();
      debugPrint(
        '[ReciterImageService] Saved permanent avatar: $sanitized (${bytes.length} bytes)',
      );
      return savedFile;
    } catch (e) {
      debugPrint('[ReciterImageService] Failed saving $sanitized: $e');
      return null;
    }
  }

  Future<Uint8List?> _fetchValidImageBytes(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _client
            .get(uri, headers: _requestHeaders)
            .timeout(const Duration(seconds: 12));
        if (response.statusCode == 200 &&
            _isValidImagePayload(response.bodyBytes)) {
          return response.bodyBytes;
        }
      } catch (e) {
        if (attempt == 1) {
          debugPrint('[ReciterImageService] Download failed ($url): $e');
        }
      }
    }
    return null;
  }

  bool _isValidImagePayload(Uint8List bytes) {
    if (bytes.length <= _minValidImageBytes) return false;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;
    // PNG: 89 50 4E 47
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
    }
    // WEBP: RIFF....WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return true;
    }
    // GIF: GIF8
    if (bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38) {
      return true;
    }
    return false;
  }

  Future<void> _persistHistoryManifest(Directory dir) async {
    try {
      final manifestFile = File(p.join(dir.path, '_history.json'));
      await manifestFile.writeAsString(
        jsonEncode(_savedIdsHistory.toList()..sort()),
      );
    } catch (_) {}
  }

  /// Concurrently downloads any missing reciter avatars once and stores them
  /// permanently inside Application Documents storage (`reciter_avatars/`).
  Future<void> syncAllRecitersInBackground({VoidCallback? onComplete}) {
    if (_allSyncedVerified) {
      onComplete?.call();
      return Future.value();
    }
    final existingSync = _syncFuture;
    if (existingSync != null) {
      return onComplete == null
          ? existingSync
          : existingSync.then((_) => onComplete());
    }

    final future = _runConcurrentSync(onComplete: onComplete).whenComplete(() {
      _syncFuture = null;
    });
    _syncFuture = future;
    return future;
  }

  Future<void> _runConcurrentSync({VoidCallback? onComplete}) async {
    try {
      final dir = await getPermanentDirectory();
      if (dir == null) {
        onComplete?.call();
        return;
      }

      // Deduplicate reciter avatar tasks by sanitized identifier.
      final taskMap = <String, String>{};
      for (final reciter in Reciter.values) {
        if (reciter.imageUrl.trim().startsWith('http')) {
          taskMap.putIfAbsent(
            sanitizeIdentifier(reciter.identifier),
            () => reciter.imageUrl,
          );
        }
      }
      for (final sReciter in SurahReciter.values) {
        if (sReciter.image.trim().startsWith('http')) {
          taskMap.putIfAbsent(
            sanitizeIdentifier(sReciter.identifier),
            () => sReciter.image,
          );
        }
      }

      final pending = taskMap.entries
          .where((entry) => !_memoryFiles.containsKey(entry.key))
          .toList();

      if (pending.isEmpty) {
        _allSyncedVerified = true;
        onComplete?.call();
        return;
      }

      var cursor = 0;
      var downloadedCount = 0;
      var failedCount = 0;

      Future<void> worker() async {
        while (cursor < pending.length) {
          final task = pending[cursor++];
          final file = await ensureReciterImage(task.key, task.value);
          if (file != null) {
            downloadedCount++;
          } else {
            failedCount++;
          }
        }
      }

      final workerCount = pending.length < _maxConcurrentDownloads
          ? pending.length
          : _maxConcurrentDownloads;
      await Future.wait(List.generate(workerCount, (_) => worker()));

      if (failedCount == 0 && pending.isNotEmpty) {
        _allSyncedVerified = true;
      }
      debugPrint(
        '[ReciterImageService] Sync complete ($downloadedCount saved, $failedCount failed)',
      );
      onComplete?.call();
    } catch (e) {
      debugPrint('[ReciterImageService] Error during background sync: $e');
      onComplete?.call();
    }
  }

  void _emitRevision() {
    _revision++;
    if (!_revisionController.isClosed) {
      _revisionController.add(_revision);
    }
  }

  void dispose() {
    if (!_revisionController.isClosed) {
      _revisionController.close();
    }
  }

  static String sanitizeIdentifier(String id) {
    return id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }
}
