import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/repositories/duas_repository.dart';

/// Provider for DuasRepository
final duasRepositoryProvider = Provider<DuasRepository>((ref) {
  return DefaultDuasRepository();
});

/// Category state notifier
class DuaCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'all';

  void setCategory(String categoryId) => state = categoryId;
}

final selectedDuaCategoryProvider =
    NotifierProvider<DuaCategoryNotifier, String>(DuaCategoryNotifier.new);

/// Search query notifier
class DuaSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
  void clear() => state = '';
}

final duaSearchQueryProvider =
    NotifierProvider<DuaSearchQueryNotifier, String>(DuaSearchQueryNotifier.new);

/// Persistent favorite Duas IDs stored in SharedPreferences
class FavoriteDuasNotifier extends Notifier<Set<String>> {
  static const _prefKey = 'favorite_duas_ids';

  @override
  Set<String> build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      final list = prefs.getStringList(_prefKey) ?? const [];
      return list.toSet();
    } catch (_) {
      return const <String>{};
    }
  }

  Future<void> toggleFavorite(String id) async {
    final next = Set<String>.from(state);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;

    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setStringList(_prefKey, next.toList());
    } catch (_) {}
  }

  bool isFavorite(String id) => state.contains(id);
}

final favoriteDuaIdsProvider =
    NotifierProvider<FavoriteDuasNotifier, Set<String>>(FavoriteDuasNotifier.new);

/// Dynamic Arabic font size in points (range: 18.0 to 36.0, default: 24.0)
class DuaArabicFontSizeNotifier extends Notifier<double> {
  @override
  double build() => 24.0;

  void increase() {
    if (state < 36.0) state = (state + 2.0).clamp(18.0, 36.0);
  }

  void decrease() {
    if (state > 18.0) state = (state - 2.0).clamp(18.0, 36.0);
  }

  void reset() => state = 24.0;
}

final duaArabicFontSizeProvider =
    NotifierProvider<DuaArabicFontSizeNotifier, double>(
        DuaArabicFontSizeNotifier.new);

/// User-selected translation language for Dua Detail screen (persisted forever).
/// Defaults to [auto] so English app mode shows English and Urdu shows Urdu.
enum DuaTranslationMode {
  auto,
  english,
  urdu,
  both;

  String label({required bool isUrdu}) => switch (this) {
    auto => isUrdu ? 'خودکار' : 'Auto',
    english => 'English',
    urdu => 'اردو',
    both => isUrdu ? 'دونوں' : 'Both',
  };
}

class DuaTranslationModeNotifier extends Notifier<DuaTranslationMode> {
  static const _prefKey = 'dua_translation_mode_v1';

  @override
  DuaTranslationMode build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      final saved = prefs.getString(_prefKey);
      return DuaTranslationMode.values
              .where((m) => m.name == saved)
              .firstOrNull ??
          DuaTranslationMode.auto;
    } catch (_) {
      return DuaTranslationMode.auto;
    }
  }

  void setMode(DuaTranslationMode mode) {
    if (state == mode) return;
    state = mode;
    try {
      ref.read(sharedPreferencesProvider).setString(_prefKey, mode.name);
    } catch (_) {}
  }
}

final duaTranslationModeProvider =
    NotifierProvider<DuaTranslationModeNotifier, DuaTranslationMode>(
      DuaTranslationModeNotifier.new,
    );

/// Optional transliteration toggle for learners (persisted in SharedPreferences).
class DuaShowTransliterationNotifier extends Notifier<bool> {
  static const _prefKey = 'dua_show_transliteration_v1';

  @override
  bool build() {
    try {
      return ref.watch(sharedPreferencesProvider).getBool(_prefKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  void toggle() {
    state = !state;
    try {
      ref.read(sharedPreferencesProvider).setBool(_prefKey, state);
    } catch (_) {}
  }
}

final duaShowTransliterationProvider =
    NotifierProvider<DuaShowTransliterationNotifier, bool>(
      DuaShowTransliterationNotifier.new,
    );

/// Repetition counters per Dua session
class DuaCountersNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void increment(String duaId) {
    final current = state[duaId] ?? 0;
    state = {...state, duaId: current + 1};
  }

  void reset(String duaId) {
    state = {...state, duaId: 0};
  }
}

final duaCountersProvider =
    NotifierProvider<DuaCountersNotifier, Map<String, int>>(
        DuaCountersNotifier.new);

/// Helper to get or watch count for a specific Dua
final duaCountProvider = Provider.family<int, String>((ref, id) {
  return ref.watch(duaCountersProvider.select((m) => m[id] ?? 0));
});

/// Provides the active list of categories with dynamic counts
final duaCategoriesProvider = Provider<List<DuaCategory>>((ref) {
  final repo = ref.watch(duasRepositoryProvider);
  final favs = ref.watch(favoriteDuaIdsProvider);
  return repo.getCategoriesWithCounts(favoriteIds: favs);
});

/// Daily featured Dua of the day
final dailyDuaProvider = Provider<DuaItem>((ref) {
  final repo = ref.watch(duasRepositoryProvider);
  return repo.getDailyDua();
});

/// Filtered Duas based on Category, Favorites, and Search query
final filteredDuasProvider = Provider<List<DuaItem>>((ref) {
  final repo = ref.watch(duasRepositoryProvider);
  final selectedCategory = ref.watch(selectedDuaCategoryProvider);
  final query = ref.watch(duaSearchQueryProvider);
  final favorites = ref.watch(favoriteDuaIdsProvider);

  List<DuaItem> list;

  if (selectedCategory == 'favorites') {
    list = repo.getAllDuas().where((d) => favorites.contains(d.id)).toList();
  } else if (selectedCategory == 'all') {
    list = repo.getAllDuas();
  } else {
    list = repo.getDuasByCategory(selectedCategory);
  }

  if (query.trim().isEmpty) {
    return list;
  }

  final cleanQuery = query.trim().toLowerCase();
  return list.where((d) {
    if (d.titleEn.toLowerCase().contains(cleanQuery)) return true;
    if (d.titleUr.contains(cleanQuery)) return true;
    if (d.transliteration.toLowerCase().contains(cleanQuery)) return true;
    if (d.englishTranslation.toLowerCase().contains(cleanQuery)) return true;
    if (d.urduTranslation.contains(cleanQuery)) return true;
    if (d.arabicText.contains(cleanQuery)) return true;
    if (d.tags.any((t) => t.toLowerCase().contains(cleanQuery))) return true;
    return false;
  }).toList();
});
