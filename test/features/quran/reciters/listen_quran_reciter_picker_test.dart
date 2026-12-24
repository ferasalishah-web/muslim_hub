import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_juz_catalog.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_reciters_catalog.dart';
import 'package:muslim_hub/features/quran/listen/presentation/screens/listen_reciter_selection_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/listen_quran_home_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Listen reciters catalog has 55+ unique verified reciters and 30 Juz', () {
    expect(kListenRecitersCatalog.length, greaterThanOrEqualTo(55));
    final ids = kListenRecitersCatalog.map((r) => r.id).toSet();
    expect(ids.length, kListenRecitersCatalog.length);
    for (final reciter in kListenRecitersCatalog) {
      final candidates = reciter.candidateAudioUrls(1);
      expect(candidates.length, greaterThanOrEqualTo(2));
      for (final url in candidates) {
        expect(url, startsWith('https://'));
        expect(url, endsWith('.mp3'));
      }
    }
    expect(kListenJuzCatalog.length, 30);
  });

  testWidgets(
    'ListenQuranHomeScreen fixes 0 Ayahs bug, supports Juz tab, and opens full-screen 56+ Reciter picker',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      // Metadata-only Surah with empty ayahs list (previously caused "0 Ayahs")
      final mockSurahs = <Surah>[
        Surah(
          surahNumber: 1,
          name: 'سورة الفاتحة',
          englishName: 'Al-Faatiha',
          englishNameTranslation: 'The Opening',
          revelationType: 'Meccan',
          ayahs: const [],
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ListenQuranHomeScreen(mockSurahs),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Real verse count from SurahInfo via HubSurahListCard (never "• 0 Verses")
      expect(find.textContaining('• 0 Verses'), findsNothing);
      expect(find.textContaining('• 7 Verses'), findsOneWidget);

      // Active Reciter eyebrow removed & swap icon present
      expect(find.text('Active Reciter'), findsNothing);
      expect(find.byKey(const ValueKey('listen_reciter_swap_icon')), findsOneWidget);

      // Switch to Juz tab and verify Juz 1 is shown using cloned HubSurahListCard
      await tester.tap(find.text('Juz (30)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Juz 1'), findsOneWidget);

      // Tap AppBar reciter avatar -> pushes full-screen Choose Reciter (no bottom sheet)
      final avatarButton = find.byKey(const Key('surah_reciter_picker_button'));
      expect(avatarButton, findsOneWidget);
      await tester.tap(avatarButton);
      await tester.pumpAndSettle();

      expect(find.byType(ListenReciterSelectionScreen), findsOneWidget);
      expect(find.text('Haramain'), findsOneWidget);
      expect(find.text('Classic'), findsOneWidget);
      expect(find.text('Calm'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);

      // Open Favorites tab -> verify redesigned editorial empty state & Browse CTA
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('No Favorite Reciters Yet'), findsOneWidget);
      expect(find.text('Browse All Reciters'), findsOneWidget);
      expect(find.text('Suggested Reciters'), findsOneWidget);

      // Tap Browse All Reciters -> returns cleanly to All tab
      await tester.tap(find.text('Browse All Reciters'));
      await tester.pumpAndSettle();

      // Search for Abdul Wali Al-Arkani and select him
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Arkani');
      await tester.pumpAndSettle();

      expect(find.text('Abdul Wali Al-Arkani'), findsOneWidget);
      expect(find.text('عبد الولي الأركاني'), findsOneWidget);

      await tester.tap(find.text('Abdul Wali Al-Arkani'));
      await tester.pumpAndSettle();

      // Persisted cleanly in SharedPreferences and popped back to ListenQuranHomeScreen
      expect(prefs.getString('listen_selected_reciter_id_v1'), 'abdulwali_arkani');
      expect(find.byType(ListenQuranHomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
