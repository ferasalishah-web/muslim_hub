import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/features/prayer_times/application/live_prayer_audio_listener.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('LivePrayerAudioListener Tests', () {
    test('LivePrayerAudioState defaults and copyWith work properly', () {
      const state = LivePrayerAudioState();
      expect(state.isPlaying, false);
      expect(state.currentPrayer, isNull);
      expect(state.prayerName, '');
      expect(state.formattedTime, '');

      final updated = state.copyWith(
        isPlaying: true,
        currentPrayer: Prayer.maghrib,
        prayerName: 'Maghrib',
        formattedTime: '6:15 PM',
      );

      expect(updated.isPlaying, true);
      expect(updated.currentPrayer, Prayer.maghrib);
      expect(updated.prayerName, 'Maghrib');
      expect(updated.formattedTime, '6:15 PM');
    });

    test('LivePrayerAudioNotifier initializes with stopped state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(livePrayerAudioNotifierProvider);
      expect(state.isPlaying, false);
      expect(state.currentPrayer, isNull);
    });

    test('stopAdhan clears playing state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(livePrayerAudioNotifierProvider.notifier);
      notifier.stopAdhan();

      final state = container.read(livePrayerAudioNotifierProvider);
      expect(state.isPlaying, false);
    });
  });
}
