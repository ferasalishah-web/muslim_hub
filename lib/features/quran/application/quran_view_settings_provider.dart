import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/quran_edition.dart';
import 'package:muslim_hub/data/repositories/quran_api_repository.dart';
import 'package:muslim_hub/data/storage/storage_box.dart';
import 'package:muslim_hub/features/quran/domain/bundled_editions.dart';
import 'package:muslim_hub/features/quran/domain/quran_view_settings_model.dart';

final editionsProvider = FutureProvider<List<QuranEdition>>(
  (ref) async {
    ref.keepAlive();
    try {
      final list = await ref.read(quranApiRepoProvider).getEditions();
      if (list.isNotEmpty) return list;
    } catch (e) {
      debugPrint('editionsProvider fetch error: $e');
    }
    return bundledPopularEditions;
  },
);

final quranViewSettingsStorageBoxProvider =
    Provider<StorageBox<QuranViewSettings>>((ref) {
  final factory = ref.watch(storageBoxProvider);
  return factory.create<QuranViewSettings>(
    "quran_view_settings",
    encoder: (QuranViewSettings value) => jsonEncode(value.toMap()),
    decoder: (String value) => QuranViewSettings.fromMap(
      jsonDecode(value) as Map<String, dynamic>,
    ),
    defaultValue: QuranViewSettings.defaultSettings,
  );
});

final quranViewSettingsNotifierProvider =
    NotifierProvider<QuranViewSettingsNotifier, QuranViewSettings>(
  QuranViewSettingsNotifier.new,
);

class QuranViewSettingsNotifier extends Notifier<QuranViewSettings> {
  late final StorageBox<QuranViewSettings> _storageBox;

  @override
  QuranViewSettings build() {
    _storageBox = ref.watch(quranViewSettingsStorageBoxProvider);
    return _storageBox.get();
  }

  @override
  set state(QuranViewSettings value) {
    super.state = value;
    _storageBox.set(value);
  }

  void setArabicFontSize(double fontSize) =>
      state = state.copyWith(arabicFontSize: fontSize);
  void setTranslationFontSize(double fontSize) =>
      state = state.copyWith(translationFontSize: fontSize);
  void setTransliterationFontSize(double fontSize) =>
      state = state.copyWith(transliterationFontSize: fontSize);
  void toggleTranslation(bool value) =>
      state = state.copyWith(showTranslation: value);
  void toggleTransliteration(bool value) =>
      state = state.copyWith(showTransliteration: value);
  void setTranslationEditionId(String editionId) =>
      state = state.copyWith(translationEditionId: editionId);
  void setViewMode(AyahViewMode mode) => state = state.copyWith(viewMode: mode);
  void toggleContinueToNextSurah(bool value) => state = state.copyWith(
        continueToNextSurah: value,
        surahRepeat: value ? false : state.surahRepeat,
      );
  void toggleSurahRepeat(bool value) => state = state.copyWith(
        surahRepeat: value,
        continueToNextSurah: value ? false : state.continueToNextSurah,
      );

  void toggleAutoHidePlayerControls(bool value) =>
      state = state.copyWith(autoHidePlayerControls: value);

  void syncWithAppLanguageCode(String languageCode) {
    final currentLang = state.translationEditionId.split('.').first.toLowerCase();
    if (languageCode == 'ur' && currentLang == 'en') {
      state = state.copyWith(translationEditionId: 'ur.jalandhry');
    } else if (languageCode == 'en' && currentLang == 'ur') {
      state = state.copyWith(translationEditionId: 'en.asad');
    }
  }
}

