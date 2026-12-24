import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:muslim_hub/data/database/app_database.dart';
import 'package:muslim_hub/data/database/daos/quran_text_cache_dao.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';

/// Provider for privacy-first, zero-telemetry AnalyticsService
final analyticsProvider = Provider<AnalyticsService>((ref) {
  return ref.watch(analyticsServiceProvider);
});

/// Provider for PackageInfo instance
final packageInfoProvider = Provider<PackageInfo>((ref) {
  return PackageInfo(
    appName: 'Muslim Hub',
    packageName: 'com.smartailabs.muslim.hub',
    version: '2.1.0',
    buildNumber: '21',
    buildSignature: '',
  );
});

/// Provider for AppDatabase instance; null on web or when offline cache db is unavailable
final appDatabaseProvider = Provider<AppDatabase?>((ref) => null);

/// Provider for QuranTextCacheDao
final quranTextCacheDaoProvider = Provider<QuranTextCacheDao?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db != null ? QuranTextCacheDao(db.database) : null;
});
