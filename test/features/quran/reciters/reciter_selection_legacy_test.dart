import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/quran/reciters/presentation/screens/reciter_selection_screen.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

class _VisiblePlayerController extends QuranAudioController {
  @override
  QuranAudioState build() => const QuranAudioState(isVisible: true);
}

void main() {
  Future<void> pumpReciterPicker(
    WidgetTester tester, {
    required Locale locale,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final rxPreferences = RxSharedPreferences(
      preferences,
      const RxSharedPreferencesDefaultLogger(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rxSharedPreferencesProvider.overrideWithValue(rxPreferences),
          quranAudioControllerProvider.overrideWith(
            _VisiblePlayerController.new,
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ReciterSelectionScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows reciter names in the English locale with Arabic subtitle', (
    tester,
  ) async {
    await pumpReciterPicker(tester, locale: const Locale('en'));

    final firstReciter = kAllRecitersList.first;
    expect(find.text(firstReciter.englishName), findsOneWidget);
    expect(find.text(firstReciter.name), findsOneWidget);
  });

  testWidgets('shows native reciter names in the Urdu locale with English subtitle', (
    tester,
  ) async {
    await pumpReciterPicker(tester, locale: const Locale('ur'));

    final firstReciter = kAllRecitersList.first;
    expect(find.text(firstReciter.name), findsOneWidget);
    expect(find.text(firstReciter.englishName), findsOneWidget);
  });
}
