import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:muslim_hub/core/components/hub_error_fallback.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/typography/protected_script_font_loader.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/providers/core_providers.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/core/navigation/analytics_observer.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_router.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/database/app_database.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/splash/presentation/screens/splash_screen.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_overlay.dart';

import 'package:rx_shared_preferences/rx_shared_preferences.dart';
import 'package:muslim_hub/data/services/background_prayer_worker.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-Edge System UI immersion across all modern Android and iOS devices
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  // Disciplined decoded-image memory cap (64 MB / 120 images) to prevent OOM
  // kills on 2-3 GB RAM devices while scrolling Mushaf pages & reciter avatars.
  PaintingBinding.instance.imageCache
    ..maximumSizeBytes = 64 * 1024 * 1024
    ..maximumSize = 120;

  // Branded release-mode fallback so users never see an unstyled grey crash box.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (kReleaseMode) return const HubErrorFallback();
    return ErrorWidget(details.exception);
  };

  // Strip debugPrint in production release builds to prevent log leaks and performance overhead
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  // Uncaught Flutter framework error handling
  FlutterError.onError = (errorDetails) {
    FlutterError.presentError(errorDetails);
    debugPrint('Uncaught Flutter error: ${errorDetails.exceptionAsString()}');
  };

  // Uncaught asynchronous platform error handling
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught platform error: $error\n$stack');
    return true;
  };

  // Run critical startup I/O in parallel so the first frame paints immediately.
  late final PackageInfo? packageInfo;
  late final AppDatabase? database;
  late final SharedPreferences sharedPreferences;

  final packageInfoFuture = () async {
    try {
      return await PackageInfo.fromPlatform();
    } catch (e) {
      debugPrint('PackageInfo skipped or failed: $e');
      return null;
    }
  }();

  final databaseFuture = () async {
    if (kIsWeb) return null;
    try {
      final dbDir = await getApplicationDocumentsDirectory();
      final dbFile = File('${dbDir.path}/muslim_hub_db');
      return await AppDatabase.open(path: dbFile.path);
    } catch (e) {
      debugPrint('AppDatabase open skipped or failed: $e');
      return null;
    }
  }();

  final prefsFuture = SharedPreferences.getInstance();
  final scriptFontFuture = ProtectedScriptFontLoader.ensureLoaded();

  packageInfo = await packageInfoFuture;
  database = await databaseFuture;
  sharedPreferences = await prefsFuture;
  await scriptFontFuture;
  final rxSharedPreferences = RxSharedPreferences(sharedPreferences);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        rxSharedPreferencesProvider.overrideWithValue(rxSharedPreferences),
        if (packageInfo != null)
          packageInfoProvider.overrideWithValue(packageInfo),
        if (database != null)
          appDatabaseProvider.overrideWithValue(database),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulHookConsumerWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_initBackgroundServicesPostFrame());
      unawaited(ref.read(reciterImageServiceProvider).syncAllRecitersInBackground());
    });
  }

  Future<void> _initBackgroundServicesPostFrame() async {
    if (kIsWeb) return;
    await Future.wait([
      () async {
        try {
          await JustAudioBackground.init(
            androidNotificationChannelId:
                'com.smartailabs.muslim.hub.channel.audio',
            androidNotificationChannelName: 'Quran Audio Playback',
            androidNotificationIcon: 'drawable/ic_stat_muslim_hub',
            notificationColor: const Color(0xFF9A762A),
            androidNotificationOngoing: false,
            androidStopForegroundOnPause: true,
          ).timeout(const Duration(seconds: 3));
        } catch (e) {
          debugPrint('JustAudioBackground init skipped or failed: $e');
        }
      }(),
      () async {
        try {
          await BackgroundPrayerWorker.initialize()
              .timeout(const Duration(seconds: 3));
        } catch (e) {
          debugPrint('BackgroundPrayerWorker initialize skipped or failed: $e');
        }
      }(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    // Initialize notification manager
    ref.watch(prayerNotificationManagerProvider);

    var appSettingsState = ref.watch(appSettingsNotifierProvider);
    final language = appSettingsState.language;
    final onboardingCompleted =
        ref
            .watch(sharedPreferencesProvider)
            .getBool('onboarding_completed_v2') ??
        false;

    // Create navigator observers with access to the provider container
    final navigatorObservers = <NavigatorObserver>[
      AnalyticsNavigatorObserver(
        ref,
        initialScreenName: onboardingCompleted
            ? AnalyticsScreenNames.home
            : AnalyticsScreenNames.onboarding,
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: const HubScrollBehavior(),
      onGenerateTitle: (context) => context.loc.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorKey: navigatorKey,
      navigatorObservers: navigatorObservers,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: const SplashScreen(),
      locale: Locale(language.languageCode, ''),
      theme: AppTheme.getTheme(
        appSettingsState.themeIndex,
        languageCode: language.languageCode,
        brightness: Brightness.light,
      ),
      darkTheme: AppTheme.getTheme(
        appSettingsState.themeIndex,
        languageCode: language.languageCode,
        brightness: Brightness.dark,
      ),
      themeMode: appSettingsState.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 380),
      themeAnimationCurve: Curves.easeOutCubic,
      builder: (context, child) {
        return QuranPlayerHost(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
