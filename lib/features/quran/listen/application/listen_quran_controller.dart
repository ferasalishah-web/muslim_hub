import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:muslim_hub/core/utils/app_logger.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_juz_catalog.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_reciters_catalog.dart';
import 'package:path_provider/path_provider.dart';

enum ListenRepeatMode {
  autoNext,
  repeatOne,
  off,
}

@immutable
class ListenQuranState {
  const ListenQuranState({
    this.currentSurahNumber,
    this.activeJuzNumber,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.repeatMode = ListenRepeatMode.autoNext,
    this.errorMessage,
  });

  final int? currentSurahNumber;
  final int? activeJuzNumber;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final double speed;
  final ListenRepeatMode repeatMode;
  final String? errorMessage;

  bool get hasTrack => currentSurahNumber != null;

  ListenQuranState copyWith({
    int? currentSurahNumber,
    int? activeJuzNumber,
    bool clearActiveJuz = false,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    double? speed,
    ListenRepeatMode? repeatMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ListenQuranState(
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      activeJuzNumber: clearActiveJuz
          ? null
          : (activeJuzNumber ?? this.activeJuzNumber),
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      repeatMode: repeatMode ?? this.repeatMode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final listenQuranControllerProvider =
    NotifierProvider<ListenQuranController, ListenQuranState>(
      ListenQuranController.new,
    );

/// Global background-capable audio controller for Listen Quran.
///
/// Builds a real multi-Surah queue with rich [MediaItem] metadata and offline
/// local portrait artwork so Android lock-screen & shade MediaStyle controls
/// natively unlock **Previous · Play/Pause · Next** and scrubbable seekbar.
class ListenQuranController extends Notifier<ListenQuranState> {
  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  List<int> _queueSurahNumbers = const [];
  String? _loadedReciterId;
  int? _loadedJuzScope;
  int _loadGeneration = 0;

  static const _speeds = <double>[0.75, 1.0, 1.25, 1.5];

  @override
  ListenQuranState build() {
    ref.onDispose(_disposePlayer);
    return const ListenQuranState();
  }

  AudioPlayer? _ensurePlayer() {
    if (isTestBinding) return null;
    if (_player != null) return _player;

    final player = AudioPlayer();
    _player = player;

    _subs.add(
      player.playingStream.listen((playing) {
        state = state.copyWith(isPlaying: playing);
      }),
    );

    _subs.add(
      player.currentIndexStream.listen((idx) {
        if (idx == null || idx < 0 || idx >= _queueSurahNumbers.length) return;
        final surahNum = _queueSurahNumbers[idx];
        if (state.currentSurahNumber != surahNum) {
          state = state.copyWith(
            currentSurahNumber: surahNum,
            position: Duration.zero,
            clearError: true,
          );
        }
      }),
    );

    _subs.add(
      player.processingStateStream.listen((proc) {
        final buffering =
            proc == ProcessingState.loading ||
            proc == ProcessingState.buffering;
        state = state.copyWith(isBuffering: buffering);
      }),
    );

    _subs.add(
      player.positionStream.listen((pos) {
        state = state.copyWith(position: pos);
      }),
    );

    _subs.add(
      player.durationStream.listen((dur) {
        if (dur != null) {
          state = state.copyWith(duration: dur);
        }
      }),
    );

    return player;
  }

  Future<void> _disposePlayer() async {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    final p = _player;
    _player = null;
    if (p != null) {
      unawaited(p.dispose().catchError((_) {}));
    }
  }

  Future<Uri?> _resolveArtworkUri(ListenReciter reciter) async {
    try {
      final localFile = ref
          .read(reciterImageServiceProvider)
          .getPermanentFileSync('listen_${reciter.id}');
      if (localFile != null && localFile.existsSync()) {
        return Uri.file(localFile.path);
      }
    } catch (_) {}
    if (reciter.imageUrl.trim().startsWith('http')) {
      return Uri.tryParse(reciter.imageUrl.trim());
    }
    return _ensureMonogramCoverArt(reciter);
  }

  /// Generates and caches a crisp 256×256 Warm Obsidian & Illuminated Antique
  /// Gold monogram PNG for reciters without a public portrait so the Android
  /// lock-screen media card never displays an empty grey music note.
  Future<Uri?> _ensureMonogramCoverArt(ListenReciter reciter) async {
    if (isTestBinding) return null;
    try {
      final dir = await getApplicationSupportDirectory();
      final coverDir = Directory('${dir.path}${Platform.pathSeparator}monogram_covers');
      if (!await coverDir.exists()) {
        await coverDir.create(recursive: true);
      }
      final file = File('${coverDir.path}${Platform.pathSeparator}${reciter.id}.png');
      if (await file.exists() && await file.length() > 512) {
        return Uri.file(file.path);
      }

      const size = 256.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

      // Warm Obsidian background
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, size, size),
        Paint()..color = const Color(0xFF161513),
      );
      // Subtle Antique Gold inner frame
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(16, 16, size - 32, size - 32),
          const Radius.circular(28),
        ),
        Paint()
          ..color = const Color(0xFFE7CE8E).withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );

      final parts = reciter.nameEn.trim().split(RegExp(r'\s+'));
      final initials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();

      final tp = TextPainter(
        text: TextSpan(
          text: initials,
          style: const TextStyle(
            fontFamily: 'Urbanist',
            fontSize: 84,
            fontWeight: FontWeight.w800,
            color: Color(0xFFE7CE8E),
            letterSpacing: 2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset((size - tp.width) / 2, (size - tp.height) / 2),
      );

      final picture = recorder.endRecording();
      final image = await picture.toImage(size.toInt(), size.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return null;

      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      return Uri.file(file.path);
    } catch (_) {
      return null;
    }
  }

  List<AudioSource> _buildQueueSources({
    required List<int> surahNumbers,
    required ListenReciter reciter,
    required int mirrorIndex,
    required Uri? artUri,
  }) {
    return surahNumbers.map((s) {
      final candidates = reciter.candidateAudioUrls(s);
      final url = candidates[mirrorIndex.clamp(0, candidates.length - 1)];
      final surahName = _surahEnglishName(s);
      final mediaItem = MediaItem(
        id: 'listen_${reciter.id}_$s',
        album: 'Muslim Hub · ${reciter.styleEn}',
        title: '$s. $surahName',
        artist: reciter.nameEn,
        artUri: artUri,
      );
      return AudioSource.uri(Uri.parse(url), tag: mediaItem);
    }).toList(growable: false);
  }

  Future<void> playSurah(
    int surahNumber, {
    int? activeJuzNumber,
  }) async {
    final safeSurah = surahNumber.clamp(1, 114);
    final reciter = ref.read(listenSelectedReciterProvider);
    final gen = ++_loadGeneration;

    final targetQueue = activeJuzNumber != null
        ? kListenJuzCatalog[activeJuzNumber.clamp(1, 30) - 1].surahNumbers
        : <int>[for (var s = 1; s <= 114; s++) s];
    final targetIndex = targetQueue.indexOf(safeSurah).clamp(0, targetQueue.length - 1);

    state = state.copyWith(
      currentSurahNumber: safeSurah,
      activeJuzNumber: activeJuzNumber,
      clearActiveJuz: activeJuzNumber == null,
      isBuffering: true,
      position: Duration.zero,
      duration: Duration.zero,
      clearError: true,
    );

    final player = _ensurePlayer();
    if (player == null) {
      _queueSurahNumbers = targetQueue;
      _loadedReciterId = reciter.id;
      _loadedJuzScope = activeJuzNumber;
      state = state.copyWith(isBuffering: false, isPlaying: true);
      return;
    }

    // Fast path: if the same reciter + scope queue is already loaded, just seek!
    if (_loadedReciterId == reciter.id &&
        _loadedJuzScope == activeJuzNumber &&
        _queueSurahNumbers.length == targetQueue.length &&
        player.audioSources.isNotEmpty) {
      try {
        await player.seek(Duration.zero, index: targetIndex);
        if (gen != _loadGeneration) return;
        await player.setSpeed(state.speed);
        unawaited(player.play());
        return;
      } catch (e) {
        Logger.log('[ListenQuran] Fast-seek failed, rebuilding queue: $e');
      }
    }

    final artUri = await _resolveArtworkUri(reciter);
    final maxMirrors = reciter.candidateAudioUrls(safeSurah).length;

    for (var mirror = 0; mirror < maxMirrors; mirror++) {
      if (gen != _loadGeneration) return;
      try {
        final sources = _buildQueueSources(
          surahNumbers: targetQueue,
          reciter: reciter,
          mirrorIndex: mirror,
          artUri: artUri,
        );
        _queueSurahNumbers = targetQueue;
        _loadedReciterId = reciter.id;
        _loadedJuzScope = activeJuzNumber;

        await player.setAudioSources(
          sources,
          initialIndex: targetIndex,
          initialPosition: Duration.zero,
        );
        if (gen != _loadGeneration) return;
        await _syncPlayerLoopMode(player, state.repeatMode);
        await player.setSpeed(state.speed);
        unawaited(player.play());
        return;
      } catch (err) {
        Logger.log(
          '[ListenQuran] Queue mirror #$mirror failed, trying next mirror: $err',
        );
      }
    }

    if (gen != _loadGeneration) return;
    _loadedReciterId = null;
    state = state.copyWith(
      isBuffering: false,
      isPlaying: false,
      errorMessage: 'Unable to load audio. Check your internet connection.',
    );
  }

  Future<void> playJuz(int juzNumber) async {
    final safeJuz = juzNumber.clamp(1, 30);
    final juz = kListenJuzCatalog[safeJuz - 1];
    await playSurah(juz.startSurah, activeJuzNumber: safeJuz);
  }

  Future<void> onReciterChanged(ListenReciter reciter) async {
    await ref.read(listenSelectedReciterProvider.notifier).select(reciter);
    _loadedReciterId = null;
    final activeSurah = state.currentSurahNumber;
    if (activeSurah != null && (state.isPlaying || state.isBuffering)) {
      await playSurah(activeSurah, activeJuzNumber: state.activeJuzNumber);
    }
  }

  Future<void> togglePlayPause() async {
    final current = state.currentSurahNumber;
    if (current == null) {
      await playSurah(1);
      return;
    }
    final player = _ensurePlayer();
    if (player == null) {
      state = state.copyWith(isPlaying: !state.isPlaying);
      return;
    }
    if (player.playing) {
      await player.pause();
    } else {
      unawaited(player.play());
    }
  }

  Future<void> seek(Duration position) async {
    final player = _player;
    if (player == null) {
      state = state.copyWith(position: position);
      return;
    }
    await player.seek(position);
  }

  Future<void> skipNext() async {
    final player = _player;
    if (player != null && player.hasNext) {
      await player.seekToNext();
      return;
    }
    final current = state.currentSurahNumber ?? 1;
    if (current < 114) {
      await playSurah(current + 1, activeJuzNumber: state.activeJuzNumber);
    }
  }

  Future<void> skipPrevious() async {
    final player = _player;
    if (state.position.inSeconds > 4 && player != null) {
      await player.seek(Duration.zero);
      return;
    }
    if (player != null && player.hasPrevious) {
      await player.seekToPrevious();
      return;
    }
    final current = state.currentSurahNumber ?? 1;
    if (current > 1) {
      await playSurah(current - 1, activeJuzNumber: state.activeJuzNumber);
    }
  }

  Future<void> cycleSpeed() async {
    final idx = _speeds.indexOf(state.speed);
    final next = _speeds[(idx + 1) % _speeds.length];
    state = state.copyWith(speed: next);
    await _player?.setSpeed(next);
  }

  void cycleRepeatMode() {
    final modes = ListenRepeatMode.values;
    final next = modes[(modes.indexOf(state.repeatMode) + 1) % modes.length];
    state = state.copyWith(repeatMode: next);
    final player = _player;
    if (player != null) {
      unawaited(_syncPlayerLoopMode(player, next));
    }
  }

  Future<void> _syncPlayerLoopMode(
    AudioPlayer player,
    ListenRepeatMode mode,
  ) async {
    switch (mode) {
      case ListenRepeatMode.repeatOne:
        await player.setLoopMode(LoopMode.one);
      case ListenRepeatMode.autoNext:
        await player.setLoopMode(LoopMode.all);
      case ListenRepeatMode.off:
        await player.setLoopMode(LoopMode.off);
    }
  }

  String _surahEnglishName(int surahNumber) {
    final infos = ref.read(surahInfoProvider);
    if (infos.isNotEmpty && surahNumber <= infos.length) {
      return infos[surahNumber - 1].englishName;
    }
    return 'Surah $surahNumber';
  }
}
