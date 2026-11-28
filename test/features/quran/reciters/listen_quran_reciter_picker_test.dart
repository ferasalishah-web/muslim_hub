import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/data/repositories/reciters_repository.dart';
import 'package:muslim_hub/features/quran/presentation/screens/listen_quran_home_screen.dart';
import 'package:muslim_hub/features/quran/reciters/application/reciter_state_notifier.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';

class _MockRecitersRepository extends Mock implements RecitersRepository {}

class _TestReciterNotifier extends ReciterStateNotifier {
  _TestReciterNotifier(super.repo);
}

void main() {
  setUpAll(() {
    registerFallbackValue(SurahReciter.abdulbasit);
    registerFallbackValue(Reciter.alafasy);
  });

  late _MockRecitersRepository mockRepo;

  setUp(() {
    mockRepo = _MockRecitersRepository();
    when(() => mockRepo.getReciterStream())
        .thenAnswer((_) => Stream.value(kAllRecitersList.first));
    when(() => mockRepo.getSurahReciterStream())
        .thenAnswer((_) => Stream.value(SurahReciter.values.first));
    when(() => mockRepo.getSurahReciter())
        .thenAnswer((_) async => SurahReciter.values.first);
    when(() => mockRepo.setSurahReciter(any())).thenAnswer((_) async {});
  });

  testWidgets('Opens Surah reciter sheet and selects Abdul Wali Al-Arkani', (
    tester,
  ) async {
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
        overrides: [
          recitersRepoProvider.overrideWithValue(mockRepo),
          reciterStateNotifierProvider.overrideWith(
            (ref) => _TestReciterNotifier(mockRepo),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ListenQuranHomeScreen(mockSurahs),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify AppBar action is present and tap it to open the sheet
    final avatarButton = find.byKey(const Key('surah_reciter_picker_button'));
    expect(avatarButton, findsOneWidget);
    await tester.tap(avatarButton);
    await tester.pumpAndSettle();

    // Verify bottom sheet opens with search field
    final searchField = find.byType(TextField);
    expect(searchField, findsOneWidget);

    // Search for Arkani
    await tester.enterText(searchField, 'Arkani');
    await tester.pumpAndSettle();

    // Verify Abdul Wali Al-Arkani is displayed
    expect(find.text('Abdul Wali Al-Arkani'), findsOneWidget);
    expect(find.text('عبد الولي الأركاني'), findsOneWidget);

    // Tap on Abdul Wali Al-Arkani
    await tester.tap(find.text('Abdul Wali Al-Arkani'));
    await tester.pumpAndSettle();

    // Verify repository was called to persist Abdul Wali Al-Arkani
    verify(() => mockRepo.setSurahReciter(SurahReciter.abdulwaliarkani)).called(1);

    // Clean up
    await tester.pumpWidget(const SizedBox());
  });
}
