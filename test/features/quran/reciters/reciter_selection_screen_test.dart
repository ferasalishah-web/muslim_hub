import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/data/repositories/reciters_repository.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/reciters/presentation/screens/reciter_selection_screen.dart';
import 'package:muslim_hub/features/quran/reciters/application/reciter_state_notifier.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';

class _MockRecitersRepository extends Mock implements RecitersRepository {}

class _TestAudioController extends QuranAudioController {
  bool reloaded = false;

  @override
  QuranAudioState build() => const QuranAudioState();

  @override
  Future<void> reloadCurrentSelection() async {
    reloaded = true;
  }
}

class _TestReciterNotifier extends ReciterStateNotifier {
  _TestReciterNotifier(super.repo);
}

void main() {
  setUpAll(() {
    registerFallbackValue(Reciter.alafasy);
  });

  late _MockRecitersRepository mockRepo;

  setUp(() {
    mockRepo = _MockRecitersRepository();
    when(() => mockRepo.getReciterStream())
        .thenAnswer((_) => Stream.value(kAllRecitersList.first));
    when(() => mockRepo.getSurahReciterStream())
        .thenAnswer((_) => Stream.value(SurahReciter.values.first));
    when(() => mockRepo.setReciter(any())).thenAnswer((_) async {});
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        recitersRepoProvider.overrideWithValue(mockRepo),
        reciterStateNotifierProvider.overrideWith(
          (ref) => _TestReciterNotifier(mockRepo),
        ),
        quranAudioControllerProvider.overrideWith(_TestAudioController.new),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ReciterSelectionScreen(),
      ),
    );
  }

  testWidgets('Renders ReciterSelectionScreen with search bar and reciter cards', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.byType(ReciterSelectionScreen), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(HubSelectionCard), findsWidgets);
    expect(find.text('Abdullah Basfar'), findsOneWidget);
  });

  testWidgets('Filtering reciters by English search query', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'Sudais');
    await tester.pumpAndSettle();

    expect(find.text('Abdurrahmaan As-Sudais'), findsOneWidget);
    expect(find.text('Abdullah Basfar'), findsNothing);
  });

  testWidgets('Filtering reciters by Arabic search query', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'العفاسي');
    await tester.pumpAndSettle();

    expect(find.text('Alafasy'), findsOneWidget);
    expect(find.text('Abdullah Basfar'), findsNothing);
  });

  testWidgets('Renders single Recent reciter card and All Reciters (A-Z) header', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Section headers and Recent card badge
    expect(find.text('Recent'), findsNWidgets(2)); // 1 header + 1 card badge
    expect(find.text('All Reciters (A–Z)'), findsOneWidget);

    // Exactly one Recent card with unique key
    expect(
      find.byKey(
        ValueKey('recent_reciter_${kAllRecitersList.first.identifier}'),
      ),
      findsOneWidget,
    );
  });
}
