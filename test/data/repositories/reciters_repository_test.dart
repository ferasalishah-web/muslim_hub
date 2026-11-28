import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/data/repositories/reciters_repository.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

void main() {
  late ProviderContainer container;
  late RecitersRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final rxPrefs = RxSharedPreferences(prefs, null);

    container = ProviderContainer(
      overrides: [rxSharedPreferencesProvider.overrideWithValue(rxPrefs)],
    );

    repo = container.read(recitersRepoProvider);
  });

  tearDown(() => container.dispose());

  group('RecitersRepository - Reciter', () {
    test('getReciter() returns first reciter when nothing is stored', () async {
      final reciter = await repo.getReciter();
      expect(reciter, kAllRecitersList.first);
    });

    test('setReciter() persists and getReciter() retrieves it', () async {
      final target = Reciter.alafasy;
      await repo.setReciter(target);
      final result = await repo.getReciter();
      expect(result, target);
    });

    test('getReciterStream() emits updated reciter on change', () async {
      final target = Reciter.alafasy;

      expectLater(
        repo.getReciterStream(),
        emitsInOrder([kAllRecitersList.first, target]),
      );

      await repo.setReciter(target);
    });
  });

  group('RecitersRepository - SurahReciter', () {
    test('getSurahReciter() returns first when nothing is stored', () async {
      final reciter = await repo.getSurahReciter();
      expect(reciter, SurahReciter.values.first);
    });

    test(
      'setSurahReciter() persists and getSurahReciter() retrieves it',
      () async {
        final target = SurahReciter.misharyrashidalafasy;
        await repo.setSurahReciter(target);
        final result = await repo.getSurahReciter();
        expect(result, target);
      },
    );

    test('getSurahReciterStream() emits updated reciter on change', () async {
      final target = SurahReciter.misharyrashidalafasy;

      expectLater(
        repo.getSurahReciterStream(),
        emitsInOrder([SurahReciter.values.first, target]),
      );

      await repo.setSurahReciter(target);
    });
  });
}
