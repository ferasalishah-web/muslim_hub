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
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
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

  // Strip debugPrint in production release builds to prevent log leaks and performance overhead
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  if (!kIsWeb) {
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
        androidNotificationChannelName: 'Audio playback',
        androidNotificationIcon: 'drawable/ic_stat_muslim_hub',
        notificationColor: const Color(0xFF055C43),
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: true,
      ).timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('JustAudioBackground init skipped or failed: $e');
    }

    try {
      await BackgroundPrayerWorker.initialize()
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('BackgroundPrayerWorker initialize skipped or failed: $e');
    }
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

  PackageInfo? packageInfo;
  try {
    packageInfo = await PackageInfo.fromPlatform();
  } catch (e) {
    debugPrint('PackageInfo skipped or failed: $e');
  }

  AppDatabase? database;
  if (!kIsWeb) {
    try {
      final dbDir = await getApplicationDocumentsDirectory();
      final dbFile = File('${dbDir.path}/muslim_hub_db');
      database = await AppDatabase.open(path: dbFile.path);
    } catch (e) {
      debugPrint('AppDatabase open skipped or failed: $e');
    }
  }
  final sharedPreferences = await SharedPreferences.getInstance();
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
      unawaited(ref.read(reciterImageServiceProvider).syncAllRecitersInBackground());
    });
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
