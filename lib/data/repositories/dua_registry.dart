import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/raw/hisn_muslim_duas_raw.dart';

/// Metadata definition for a Dua category (names, icons, ordering).
class DuaCategoryMeta {
  final String id;
  final String nameEn;
  final String nameUr;
  final IconData icon;
  final int order;

  const DuaCategoryMeta({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.icon,
    this.order = 100,
  });
}

/// Dynamic, ultra-extensible Dua Registry.
///
/// Designed so adding 100s or 1,000s of Duas in the future is effortless:
/// 1. Dart Part lists: [DuaRegistry.instance.registerItems(myNewPartList)]
/// 2. Raw JSON / Remote API / Assets: [DuaRegistry.instance.registerJsonList(maps)]
/// 3. Add new categories dynamically without touching any UI code: [DuaRegistry.instance.registerCategory(...)]
class DuaRegistry {
  DuaRegistry._() {
    _initDefaults();
  }

  static final DuaRegistry instance = DuaRegistry._();

  final List<DuaItem> _duas = [];
  final Map<String, DuaItem> _idIndex = {};
  final Map<String, List<DuaItem>> _categoryIndex = {};
  final Map<String, DuaCategoryMeta> _categoryMetadata = {};

  bool _isInitialized = false;

  void _initDefaults() {
    if (_isInitialized) return;
    _isInitialized = true;

    // Register built-in category metadata
    _registerDefaultCategories();

    // Load bundled authentic Hisn al-Muslim Duas
    registerItems(kHisnDuas);
  }

  /// Register custom category metadata for easy dynamic categorization
  void registerCategory(DuaCategoryMeta meta) {
    _categoryMetadata[meta.id] = meta;
  }

  /// Registers additional Duas (from a new part, offline file, or runtime cache)
  void registerItems(Iterable<DuaItem> items) {
    for (final item in items) {
      if (_idIndex.containsKey(item.id)) {
        // Update existing item
        final idx = _duas.indexWhere((d) => d.id == item.id);
        if (idx != -1) _duas[idx] = item;
      } else {
        _duas.add(item);
      }
      _idIndex[item.id] = item;
    }
    _rebuildCategoryIndex();
  }

  /// Registers additional Duas from JSON maps (e.g. from assets or remote JSON sync)
  void registerJsonList(List<Map<String, dynamic>> jsonList) {
    final items = jsonList.map(DuaItem.fromJson).toList();
    registerItems(items);
  }

  void _rebuildCategoryIndex() {
    _categoryIndex.clear();
    for (final d in _duas) {
      final list = _categoryIndex.putIfAbsent(d.categoryId, () => []);
      list.add(d);
    }
  }

  /// Returns unmodifiable list of all registered Duas
  List<DuaItem> get allDuas => List.unmodifiable(_duas);

  /// Total count of all available Duas
  int get count => _duas.length;

  /// Fast O(1) lookup by ID
  DuaItem? getById(String id) => _idIndex[id];

  /// Get Duas by category ID ('all' returns everything)
  List<DuaItem> getByCategory(String categoryId) {
    if (categoryId == 'all') return allDuas;
    return List.unmodifiable(_categoryIndex[categoryId] ?? const []);
  }

  /// Multi-lingual instant search matching
  List<DuaItem> search(String query, {String? categoryId}) {
    final clean = query.trim().toLowerCase();
    final source = categoryId != null && categoryId != 'all'
        ? getByCategory(categoryId)
        : allDuas;

    if (clean.isEmpty) return source;

    return source.where((d) {
      if (d.titleEn.toLowerCase().contains(clean)) return true;
      if (d.titleUr.contains(clean)) return true;
      if (d.transliteration.toLowerCase().contains(clean)) return true;
      if (d.englishTranslation.toLowerCase().contains(clean)) return true;
      if (d.urduTranslation.contains(clean)) return true;
      if (d.arabicText.contains(clean)) return true;
      if (d.tags.any((t) => t.toLowerCase().contains(clean))) return true;
      return false;
    }).toList();
  }

  /// Dynamically computes active categories with live counts.
  /// Automatically discovers any newly introduced category IDs without code changes!
  List<DuaCategory> getCategoriesWithCounts({Set<String>? favoriteIds}) {
    final categories = <DuaCategory>[
      DuaCategory(
        id: 'all',
        nameEn: 'All Duas',
        nameUr: 'تمام دعائیں',
        icon: PhosphorIcons.booksBold,
        count: _duas.length,
      ),
    ];

    if (favoriteIds != null && favoriteIds.isNotEmpty) {
      categories.add(
        DuaCategory(
          id: 'favorites',
          nameEn: 'Saved Duas',
          nameUr: 'محفوظ دعائیں',
          icon: PhosphorIcons.bookmarkSimpleFill,
          count: favoriteIds.length,
        ),
      );
    }

    // Sort registered categories by order
    final sortedMeta = _categoryMetadata.values.toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    for (final meta in sortedMeta) {
      final count = _categoryIndex[meta.id]?.length ?? 0;
      if (count > 0) {
        categories.add(
          DuaCategory(
            id: meta.id,
            nameEn: meta.nameEn,
            nameUr: meta.nameUr,
            icon: meta.icon,
            count: count,
          ),
        );
      }
    }

    // Auto-discover any unregistered category IDs in data
    for (final catId in _categoryIndex.keys) {
      if (!_categoryMetadata.containsKey(catId)) {
        final count = _categoryIndex[catId]?.length ?? 0;
        final prettyName = catId
            .replaceAll('_', ' ')
            .split(' ')
            .map((s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '')
            .join(' ');
        categories.add(
          DuaCategory(
            id: catId,
            nameEn: prettyName,
            nameUr: prettyName,
            icon: PhosphorIcons.bookOpenTextBold,
            count: count,
          ),
        );
      }
    }

    return categories;
  }

  void _registerDefaultCategories() {
    final defaults = <DuaCategoryMeta>[
      const DuaCategoryMeta(
        id: 'morning_evening',
        nameEn: 'Morning & Evening',
        nameUr: 'صبح و شام',
        icon: PhosphorIcons.sunHorizonBold,
        order: 1,
      ),
      const DuaCategoryMeta(
        id: 'quranic_rabbana',
        nameEn: 'Quranic Rabbana',
        nameUr: 'قرآنی ربنا',
        icon: FlutterIslamicIcons.solidQuran,
        order: 2,
      ),
      const DuaCategoryMeta(
        id: 'salah',
        nameEn: 'Prayers & Adhan',
        nameUr: 'نماز و اذان',
        icon: FlutterIslamicIcons.solidPrayingPerson,
        order: 3,
      ),
      const DuaCategoryMeta(
        id: 'hardship_relief',
        nameEn: 'Relief & Hardship',
        nameUr: 'مشکل کشائی',
        icon: PhosphorIcons.handsPrayingBold,
        order: 4,
      ),
      const DuaCategoryMeta(
        id: 'forgiveness_repentance',
        nameEn: 'Forgiveness',
        nameUr: 'توبہ و استغفار',
        icon: PhosphorIcons.heartBold,
        order: 5,
      ),
      const DuaCategoryMeta(
        id: 'protection_ruqyah',
        nameEn: 'Protection & Ruqyah',
        nameUr: 'حفاظت و رقیہ',
        icon: PhosphorIcons.shieldCheckBold,
        order: 6,
      ),
      const DuaCategoryMeta(
        id: 'sleep_wake',
        nameEn: 'Sleep & Waking',
        nameUr: 'سونے جاگنے',
        icon: PhosphorIcons.moonStarsBold,
        order: 7,
      ),
      const DuaCategoryMeta(
        id: 'food_drink',
        nameEn: 'Food & Drink',
        nameUr: 'کھانا پینا',
        icon: PhosphorIcons.forkKnifeBold,
        order: 8,
      ),
      const DuaCategoryMeta(
        id: 'travel',
        nameEn: 'Travel & Journey',
        nameUr: 'سفر و سواری',
        icon: PhosphorIcons.airplaneTiltBold,
        order: 9,
      ),
      const DuaCategoryMeta(
        id: 'home_family',
        nameEn: 'Home & Family',
        nameUr: 'گھر و خاندان',
        icon: PhosphorIcons.houseBold,
        order: 10,
      ),
      const DuaCategoryMeta(
        id: 'wudu',
        nameEn: 'Wudu & Cleanliness',
        nameUr: 'وضو و طہارت',
        icon: PhosphorIcons.dropBold,
        order: 11,
      ),
      const DuaCategoryMeta(
        id: 'illness_funeral',
        nameEn: 'Illness & Funeral',
        nameUr: 'بیماری و جنازہ',
        icon: PhosphorIcons.firstAidBold,
        order: 12,
      ),
      const DuaCategoryMeta(
        id: 'praise_gratitude',
        nameEn: 'Praise & Shukr',
        nameUr: 'حمد و شکر',
        icon: PhosphorIcons.handsClappingBold,
        order: 13,
      ),
      const DuaCategoryMeta(
        id: 'nature_weather',
        nameEn: 'Nature & Rain',
        nameUr: 'موسم و بارش',
        icon: PhosphorIcons.cloudRainBold,
        order: 14,
      ),
      const DuaCategoryMeta(
        id: 'ramadan_fasting',
        nameEn: 'Ramadan & Fasting',
        nameUr: 'رمضان و روزہ',
        icon: PhosphorIcons.moonBold,
        order: 15,
      ),
      const DuaCategoryMeta(
        id: 'hajj_umrah',
        nameEn: 'Hajj & Umrah',
        nameUr: 'حج و عمرہ',
        icon: FlutterIslamicIcons.kaaba,
        order: 16,
      ),
    ];

    for (final cat in defaults) {
      _categoryMetadata[cat.id] = cat;
    }
  }
}
