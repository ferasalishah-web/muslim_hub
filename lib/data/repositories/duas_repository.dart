import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/repositories/dua_registry.dart';

/// Clean repository interface for Duas
abstract interface class DuasRepository {
  List<DuaItem> getAllDuas();
  List<DuaItem> getDuasByCategory(String categoryId);
  DuaItem? getDuaById(String id);
  List<DuaItem> searchDuas(String query, {String? categoryId});
  DuaItem getDailyDua();
  List<DuaCategory> getCategoriesWithCounts({Set<String>? favoriteIds});
  List<DuaCategory> getCategories();

  /// Easiest way to dynamically register additional Duas in the future
  void addDuas(Iterable<DuaItem> additional);

  /// Load additional Duas from JSON maps (e.g. assets, over-the-air sync)
  void addDuasFromJson(List<Map<String, dynamic>> jsonList);
}

/// Default implementation backed by the extensible [DuaRegistry]
class DefaultDuasRepository implements DuasRepository {
  final DuaRegistry _registry;

  DefaultDuasRepository([DuaRegistry? registry])
      : _registry = registry ?? DuaRegistry.instance;

  @override
  List<DuaItem> getAllDuas() => _registry.allDuas;

  @override
  List<DuaItem> getDuasByCategory(String categoryId) =>
      _registry.getByCategory(categoryId);

  @override
  DuaItem? getDuaById(String id) => _registry.getById(id);

  @override
  List<DuaItem> searchDuas(String query, {String? categoryId}) =>
      _registry.search(query, categoryId: categoryId);

  @override
  DuaItem getDailyDua() {
    final list = _registry.allDuas;
    if (list.isEmpty) {
      throw StateError('No duas registered in DuaRegistry');
    }
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % list.length;
    return list[index];
  }

  @override
  List<DuaCategory> getCategoriesWithCounts({Set<String>? favoriteIds}) =>
      _registry.getCategoriesWithCounts(favoriteIds: favoriteIds);

  @override
  List<DuaCategory> getCategories() =>
      _registry.getCategoriesWithCounts();

  @override
  void addDuas(Iterable<DuaItem> additional) =>
      _registry.registerItems(additional);

  @override
  void addDuasFromJson(List<Map<String, dynamic>> jsonList) =>
      _registry.registerJsonList(jsonList);
}
