import 'dart:async';
import 'dart:io' show Platform;
import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:muslim_hub/data/services/foreground_prayer_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

class LivePrayerAudioState {
  const LivePrayerAudioState({
    this.isPlaying = false,
    this.currentPrayer,
    this.prayerName = '',
    this.formattedTime = '',
  });

  final bool isPlaying;
  final Prayer? currentPrayer;
  final String prayerName;
  final String formattedTime;

  LivePrayerAudioState copyWith({
    bool? isPlaying,
    Prayer? currentPrayer,
    String? prayerName,
    String? formattedTime,
  }) {
    return LivePrayerAudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      currentPrayer: currentPrayer ?? this.currentPrayer,
      prayerName: prayerName ?? this.prayerName,
      formattedTime: formattedTime ?? this.formattedTime,
    );
  }
}

final livePrayerAudioNotifierProvider =
    NotifierProvider<LivePrayerAudioNotifier, LivePrayerAudioState>(
  LivePrayerAudioNotifier.new,
);

class LivePrayerAudioNotifier extends Notifier<LivePrayerAudioState> {
  AudioPlayer? _player;
  String? _lastPlayedKey;
  Prayer? _lastObservedNextPrayer;
  StreamSubscription? _playerStateSubscription;

  bool get _isNativeAndroid =>
      !kIsWeb &&
      Platform.isAndroid &&
      !Platform.environment.containsKey('FLUTTER_TEST');

  @override
  LivePrayerAudioState build() {
    _initPlayer();
    ref.onDispose(() {
      _playerStateSubscription?.cancel();
      _player?.dispose();
    });

    // Reactively watch the live countdown tick every second
    ref.listen(homeLiveTimeProvider, (previous, next) {
      if (next.hasValue && next.value != null) {
        _checkPrayerTransition(next.value!);
      }
    });

    // Sync native Adhan playback state on startup
    Future.microtask(syncNativeAdhanState);

    return const LivePrayerAudioState();
  }

  Future<void> syncNativeAdhanState() async {
    if (!_isNativeAndroid) return;
    final nativeState = await ref.read(nativeAdhanBridgeProvider).getAdhanPlaybackState();
    if (nativeState == null) return;
    final isPlaying = nativeState['isPlaying'] == true;
    final title = (nativeState['title'] as String?)?.trim() ?? '';
    if (isPlaying && !state.isPlaying) {
      state = state.copyWith(
        isPlaying: true,
        prayerName: title.isNotEmpty ? title : 'Prayer Time',
      );
    } else if (!isPlaying && state.isPlaying) {
      state = state.copyWith(isPlaying: false, currentPrayer: null);
    }
  }

  void _initPlayer() {
    _player = AudioPlayer();
    _playerStateSubscription = _player!.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        stopAdhan();
      }
    });
  }

  void _checkPrayerTransition(DateTime now) {
    final snapshot = ref.read(homePrayerSnapshotProvider);
    if (snapshot == null) return;

    // Refresh ongoing status-bar chronometer whenever prayer rolls over
    if (_lastObservedNextPrayer != null &&
        _lastObservedNextPrayer != snapshot.nextPrayer) {
      ref.read(foregroundPrayerServiceProvider).update();
    }
    _lastObservedNextPrayer = snapshot.nextPrayer;

    // Periodically sync native Adhan state while playing
    if (state.isPlaying && _isNativeAndroid && now.second % 2 == 0) {
      syncNativeAdhanState();
    }

    if (state.isPlaying) return;

    final nextPrayerTime = snapshot.nextPrayerTime;
    final nextPrayer = snapshot.nextPrayer;

    // Check if the current time matches the next prayer time (within 4 seconds)
    final diff = now.difference(nextPrayerTime).inSeconds;
    if (diff < 0 || diff > 4) return;

    final dateKey = '${now.year}-${now.month}-${now.day}';
    final prayerKey = '$dateKey-${nextPrayer.name}';

    // Prevent duplicate plays
    if (_lastPlayedKey == prayerKey) return;

    // Check prayer settings: verify if notification and sound are enabled
    final settings = ref.read(prayerTimesSettingsNotifierProvider);
    final notifKey = _mapPrayerToNotifKey(nextPrayer);
    if (notifKey == null) return;

    final isEnabled = settings.notificationSettings[notifKey] == true;
    final sound = settings.getSound(notifKey);

    if (!isEnabled || sound != NotificationSound.falahSound) {
      return;
    }

    // On Android, native AdhanForegroundService handles exact Adhan playback
    // via AlarmManager.setAlarmClock(); sync banner state right after it starts.
    if (_isNativeAndroid) {
      _lastPlayedKey = prayerKey;
      Future.delayed(const Duration(milliseconds: 700), syncNativeAdhanState);
      return;
    }

    _lastPlayedKey = prayerKey;
    _playAdhan(nextPrayer, nextPrayerTime);
  }

  Future<void> _playAdhan(Prayer prayer, DateTime prayerTime) async {
    try {
      debugPrint('[LiveAdhan] 📢 Prayer time reached for ${prayer.name} at $prayerTime! Playing Adhan...');
      await _player?.setAsset('assets/sounds/azan1.mp3');
      await _player?.play();

      final prayerName = _prayerDisplayName(prayer);
      state = state.copyWith(
        isPlaying: true,
        currentPrayer: prayer,
        prayerName: prayerName,
        formattedTime: '${prayerTime.hour.toString().padLeft(2, '0')}:${prayerTime.minute.toString().padLeft(2, '0')}',
      );
    } catch (e) {
      debugPrint('[LiveAdhan] Error playing live adhan: $e');
      state = state.copyWith(isPlaying: false);
    }
  }

  Future<void> stopAdhan() async {
    if (_isNativeAndroid) {
      await ref.read(nativeAdhanBridgeProvider).stopAdhan();
    }
    try {
      await _player?.stop();
    } catch (_) {}
    state = state.copyWith(isPlaying: false, currentPrayer: null);
  }

  PrayerNotifKey? _mapPrayerToNotifKey(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => PrayerNotifKey.fajr,
      Prayer.dhuhr => PrayerNotifKey.dhuhr,
      Prayer.asr => PrayerNotifKey.asr,
      Prayer.maghrib => PrayerNotifKey.maghrib,
      Prayer.isha => PrayerNotifKey.isha,
      _ => null,
    };
  }

  String _prayerDisplayName(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => 'Fajr',
      Prayer.sunrise => 'Sunrise',
      Prayer.dhuhr => 'Dhuhr',
      Prayer.asr => 'Asr',
      Prayer.maghrib => 'Maghrib',
      Prayer.isha => 'Isha',
      _ => 'Prayer',
    };
  }
}
