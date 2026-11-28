import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/dhikr/application/dhikr_logic.dart';

class TasbeehState {
  final int count;
  final int target;
  final int selectedPresetIndex;
  final int todayTotal;
  final bool isSoundEnabled;
  final bool isHapticEnabled;

  const TasbeehState({
    this.count = 0,
    this.target = 33,
    this.selectedPresetIndex = 0,
    this.todayTotal = 0,
    this.isSoundEnabled = true,
    this.isHapticEnabled = true,
  });

  DhikrItem get currentDhikr => DhikrLogics.presets[selectedPresetIndex];
  bool get isCompleted => count >= target;
  double get progress => target == 0 ? 0.0 : (count / target).clamp(0.0, 1.0);

  TasbeehState copyWith({
    int? count,
    int? target,
    int? selectedPresetIndex,
    int? todayTotal,
    bool? isSoundEnabled,
    bool? isHapticEnabled,
  }) {
    return TasbeehState(
      count: count ?? this.count,
      target: target ?? this.target,
      selectedPresetIndex: selectedPresetIndex ?? this.selectedPresetIndex,
      todayTotal: todayTotal ?? this.todayTotal,
      isSoundEnabled: isSoundEnabled ?? this.isSoundEnabled,
      isHapticEnabled: isHapticEnabled ?? this.isHapticEnabled,
    );
  }
}

class TasbeehNotifier extends Notifier<TasbeehState> {
  static const String _todayKey = 'tasbeeh_today_total_count';
  static const String _todayDateKey = 'tasbeeh_today_date_key';

  @override
  TasbeehState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final nowStr = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_todayDateKey);

    int todayCount = 0;
    if (savedDate == nowStr) {
      todayCount = prefs.getInt(_todayKey) ?? 0;
    } else {
      prefs.setString(_todayDateKey, nowStr);
      prefs.setInt(_todayKey, 0);
    }

    return TasbeehState(todayTotal: todayCount);
  }

  void increment() {
    final newCount = state.count + 1;
    final isMilestone = (state.target > 0 && newCount % state.target == 0) ||
        newCount == 33 ||
        newCount == 66 ||
        newCount == 100;

    if (state.isHapticEnabled) {
      DhikrLogics.onCountTap(isMilestone: isMilestone);
    }

    final newTotal = state.todayTotal + 1;
    state = state.copyWith(count: newCount, todayTotal: newTotal);

    // Save persistent count
    ref.read(sharedPreferencesProvider).setInt(_todayKey, newTotal);
  }

  void reset() {
    DhikrLogics.onReset();
    state = state.copyWith(count: 0);
  }

  void selectPreset(int index) {
    if (index >= 0 && index < DhikrLogics.presets.length) {
      final preset = DhikrLogics.presets[index];
      state = state.copyWith(
        selectedPresetIndex: index,
        target: preset.defaultTarget,
        count: 0,
      );
    }
  }

  void setCustomTarget(int target) {
    if (target > 0) {
      state = state.copyWith(target: target);
    }
  }

  void toggleSound() {
    state = state.copyWith(isSoundEnabled: !state.isSoundEnabled);
  }

  void toggleHaptics() {
    state = state.copyWith(isHapticEnabled: !state.isHapticEnabled);
  }
}

final tasbeehNotifierProvider =
    NotifierProvider<TasbeehNotifier, TasbeehState>(() {
  return TasbeehNotifier();
});

/// Current Tab in Dhikr Screen: 0: Tasbeeh, 1: Morning Azkar, 2: Evening Azkar
final dhikrScreenTabProvider = StateProvider<int>((ref) => 0);
