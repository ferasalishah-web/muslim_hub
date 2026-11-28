import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/background_prayer_worker.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_page_cache_manager.dart';

enum MushafDownloadPhase {
  idle,
  downloading,
  paused,
  completed,
  error,
}

@immutable
class HafiziMushafDownloadState {
  const HafiziMushafDownloadState({
    required this.phase,
    required this.status,
    this.isInitialized = false,
    this.errorMessage,
  });

  static const HafiziMushafDownloadState initial = HafiziMushafDownloadState(
    phase: MushafDownloadPhase.idle,
    status: HafiziMushafOfflineStatus.empty,
    isInitialized: false,
  );

  final MushafDownloadPhase phase;
  final HafiziMushafOfflineStatus status;
  final bool isInitialized;
  final String? errorMessage;

  bool get isDownloading => phase == MushafDownloadPhase.downloading;
  bool get isPaused => phase == MushafDownloadPhase.paused;
  bool get isComplete =>
      phase == MushafDownloadPhase.completed || status.isComplete;
  double get progress => status.progress;

  /// Exact megabytes currently saved permanently on device.
  double get exactDownloadedMb => status.totalBytes / (1024 * 1024);

  /// Measured total MB (extrapolated once >= 3 pages are on disk, ~145 MB default).
  double get estimatedTotalMb {
    if (status.isComplete && status.totalBytes > 0) {
      return exactDownloadedMb;
    }
    if (status.downloadedPages >= 3 && status.totalBytes > 0) {
      final avgBytes = status.totalBytes / status.downloadedPages;
      return (avgBytes * status.totalPages) / (1024 * 1024);
    }
    return 145.0;
  }

  HafiziMushafDownloadState copyWith({
    MushafDownloadPhase? phase,
    HafiziMushafOfflineStatus? status,
    bool? isInitialized,
    String? errorMessage,
  }) {
    return HafiziMushafDownloadState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: errorMessage,
    );
  }
}

final hafiziMushafDownloadProvider =
    NotifierProvider<HafiziMushafDownloadController, HafiziMushafDownloadState>(
  HafiziMushafDownloadController.new,
);

/// Coordinates complete-Mushaf offline downloads (with Pause/Resume and
/// WorkManager background continuation) and live storage status updates.
class HafiziMushafDownloadController extends Notifier<HafiziMushafDownloadState> {
  static const String _completePrefKey = 'mushaf_offline_complete_v1';
  bool _cancelRequested = false;

  @override
  HafiziMushafDownloadState build() {
    Future.microtask(refreshStatus);
    final isCachedComplete =
        ref.read(sharedPreferencesProvider).getBool(_completePrefKey) ?? false;
    if (isCachedComplete) {
      return const HafiziMushafDownloadState(
        phase: MushafDownloadPhase.completed,
        status: HafiziMushafOfflineStatus.empty,
        isInitialized: true,
      );
    }
    return HafiziMushafDownloadState.initial;
  }

  Future<void> refreshStatus() async {
    final status = await HafiziPageCacheManager.getOfflineStatus();
    if (!ref.mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_completePrefKey, status.isComplete);
    if (!ref.mounted) return;
    if (state.isDownloading) {
      state = state.copyWith(status: status, isInitialized: true);
      return;
    }
    final isPausedPref =
        prefs.getBool(BackgroundPrayerWorker.quranDownloadPausedPrefKey) ??
            false;
    final nextPhase = status.isComplete
        ? MushafDownloadPhase.completed
        : (isPausedPref && status.downloadedPages > 0
            ? MushafDownloadPhase.paused
            : MushafDownloadPhase.idle);
    state = state.copyWith(
      phase: nextPhase,
      status: status,
      isInitialized: true,
      errorMessage: null,
    );
  }

  Future<void> startDownload({int concurrency = 4}) async {
    if (state.isDownloading) return;
    _cancelRequested = false;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(BackgroundPrayerWorker.quranDownloadPausedPrefKey, false);

    final startingStatus = await HafiziPageCacheManager.getOfflineStatus();
    if (!ref.mounted) return;
    if (startingStatus.isComplete) {
      await BackgroundPrayerWorker.cancelMushafOfflineDownload();
      state = state.copyWith(
        phase: MushafDownloadPhase.completed,
        status: startingStatus,
      );
      return;
    }

    state = state.copyWith(
      phase: MushafDownloadPhase.downloading,
      status: startingStatus,
      errorMessage: null,
    );

    // Schedule WorkManager fallback so download continues in background if closed.
    await BackgroundPrayerWorker.scheduleMushafOfflineDownload();

    final pagesToCheck = <int>[];
    for (int p = HafiziPageCacheManager.minPageNumber;
        p <= HafiziPageCacheManager.maxPageNumber;
        p++) {
      pagesToCheck.add(p);
    }

    int failedInRun = 0;

    for (int i = 0; i < pagesToCheck.length; i += concurrency) {
      if (_cancelRequested || !ref.mounted) break;

      final batchEnd = (i + concurrency).clamp(0, pagesToCheck.length);
      final batch = pagesToCheck.sublist(i, batchEnd);

      await Future.wait(
        batch.map((pageNum) async {
          if (_cancelRequested) return;
          try {
            await HafiziPageCacheManager.getOrDownloadPage(pageNum);
          } catch (_) {
            failedInRun++;
          }
        }),
      );

      if (!ref.mounted) return;
      final liveStatus = await HafiziPageCacheManager.getOfflineStatus();
      if (!ref.mounted) return;
      state = state.copyWith(
        phase: _cancelRequested
            ? MushafDownloadPhase.paused
            : MushafDownloadPhase.downloading,
        status: liveStatus,
      );
    }

    if (!ref.mounted) return;
    final finalStatus = await HafiziPageCacheManager.getOfflineStatus();
    if (!ref.mounted) return;

    if (finalStatus.isComplete) {
      await BackgroundPrayerWorker.cancelMushafOfflineDownload();
      state = state.copyWith(
        phase: MushafDownloadPhase.completed,
        status: finalStatus,
        errorMessage: null,
      );
    } else if (_cancelRequested) {
      state = state.copyWith(
        phase: MushafDownloadPhase.paused,
        status: finalStatus,
        errorMessage: null,
      );
    } else {
      state = state.copyWith(
        phase: failedInRun > 0
            ? MushafDownloadPhase.error
            : MushafDownloadPhase.idle,
        status: finalStatus,
        errorMessage: failedInRun > 0
            ? 'Some pages could not be downloaded. Check your connection and resume.'
            : null,
      );
    }
  }

  Future<void> pauseDownload() async {
    _cancelRequested = true;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(BackgroundPrayerWorker.quranDownloadPausedPrefKey, true);
    await BackgroundPrayerWorker.cancelMushafOfflineDownload();
    if (!ref.mounted) return;
    if (state.isDownloading) {
      state = state.copyWith(phase: MushafDownloadPhase.paused);
    }
  }

  Future<void> resumeDownload({int concurrency = 4}) =>
      startDownload(concurrency: concurrency);

  void cancelDownload() {
    _cancelRequested = true;
  }

  Future<void> deleteOfflinePages() async {
    _cancelRequested = true;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(BackgroundPrayerWorker.quranDownloadPausedPrefKey, false);
    await BackgroundPrayerWorker.cancelMushafOfflineDownload();
    await HafiziPageCacheManager.deleteAllOfflinePages();
    if (!ref.mounted) return;
    state = HafiziMushafDownloadState.initial;
  }
}

