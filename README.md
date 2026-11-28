<div align="center">
  <img src="assets/images/app_icon.png" alt="Muslim Hub" width="108" style="border-radius: 24px;">

  # Muslim Hub

  **Offline-First, Privacy-Preserving Islamic Companion Built with Flutter**

  *Free for every Muslim — zero ads, zero telemetry, zero paywalls, and open to customize.*

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.27+-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter">
    <img src="https://img.shields.io/badge/Android-SDK%2024--36-3DDC84?style=flat-square&logo=android&logoColor=black" alt="Android">
    <img src="https://img.shields.io/badge/Tests-380%20Flutter%20%2B%207%20Kotlin%20Passing-059669?style=flat-square" alt="Tests Passing">
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-Free%20Forever%20(Zero%20Monetization)-047857?style=flat-square" alt="Free Forever License"></a>
  </p>
</div>

---

## Table of Contents

- [About Muslim Hub](#about-muslim-hub)
- [Core Features in Detail](#core-features-in-detail)
- [Architecture & Project Structure](#architecture--project-structure)
- [Tech Stack & Key Packages](#tech-stack--key-packages)
- [Offline Persistence, Caching & Background Services](#offline-persistence-caching--background-services)
- [Typography, Localization & Motion System](#typography-localization--motion-system)
- [Android Optimization & Edge-to-Edge Compliance](#android-optimization--edge-to-edge-compliance)
- [Getting Started](#getting-started)
- [Customizing the UI](#customizing-the-ui)
- [Testing & Quality Verification](#testing--quality-verification)
- [Free Usage & Redistribution](#free-usage--redistribution)
- [Maintainer & Contact](#maintainer--contact)

---

## About Muslim Hub

**Muslim Hub** (`muslim_hub`) is a complete, production-engineered Islamic daily companion crafted by **SmartAI Labs** (Peshawar, KPK, Pakistan). Every module is designed around three non-negotiable principles:

1. **Offline-First Reliability** — Bundled compressed Qur'an text (`assets/quran.json.gz`), local SQLite persistence, cached 16-line Mushaf pages, cached reciter portraits, and offline Adhan scheduling ensure core worship tools work without an active internet connection.
2. **Privacy by Default** — Zero third-party ad SDKs, zero behavioral tracking, and zero account sign-in walls.
3. **Free Forever for the Ummah (Zero Monetization)** — This codebase and app are given 100% free of cost forever so any Muslim developer, masjid, or community can use, study, customize, and share it without ads, paywalls, or monetization of any kind.

---

## Core Features in Detail

### 1. Hafizi Quran (16-Line Indo-Pak Mushaf)
- **Authentic 16-Line Mushaf Reader** (`lib/features/quran/hafizi_quran/`) with realistic page-flip physics, optional page-turn audio (`assets/sounds/page-flip-02.wav`), zoom support, and 8 curated reading themes (`classic`, `sepia`, `rose`, `mint`, `midnight`, `emerald`, `navy`, `amoled`).
- **Hifz Routine Engine** (`hifz_routine_service.dart`): Structured daily tracking for **Sabaq** (new lesson), **Sabqi** (recent revision), and **Manzil** (long-term revision), surfaced directly on the Home continue strip and Mushaf reader.
- **Offline Page Cache Manager** (`hafizi_page_cache_manager.dart` + `hafizi_mushaf_download_controller.dart`): Downloads and stores scanned Mushaf pages in persistent `ApplicationDocumentsDirectory` storage (`quran_16_line/`), with pause/resume controls, exact MB telemetry, and `WorkManager` background continuation.
- **Fast Index & Bookmarks**: Searchable Surah, Juz, and quarter-Juz navigation (`HafiziQuranIndexScreen`) plus persistent page/line bookmarks (`HafiziBookmarksNotifier`).

### 2. Holy Quran Reader & Audio Recitation
- **Ayah-by-Ayah Reader** (`QuranReaderScreen`, `ReadQuranHomeScreen`, `AyahFocusScreen`):
  - Bundled `assets/quran.json.gz` parsed into structured `QuranData`, `Surah`, and `Ayah` models.
  - Multi-language translations (`TranslationSelectionScreen`), Tafseer support, adjustable Arabic & translation font sizes, and Ayah action sheets (`ayah_action_sheet.dart`).
  - Transliteration-aware search (`transliteration_matcher.dart`) and Surah/Juz jump pickers (`quran_navigation_picker_screen.dart`).
- **Background Audio Engine** (`QuranAudioController` + `just_audio` + `just_audio_background`):
  - Persistent mini-player overlay (`QuranPlayerOverlay`) across tabs with lock-screen media controls.
  - **20+ Reciters** (`ReciterSelectionScreen`) with permanent local portrait caching (`ReciterImageService`).

### 3. Prayer Times, Alarms & Prayer Solace
- **Astronomical Calculation Engine** (`adhan` + `prayer_times_provider.dart` + `PrayerTimesLogic`):
  - Supports GPS auto-detection (`geolocator` + `geocoding`) and offline country/city selection (`CountryCityService`).
  - Configurable calculation methods (`CalculationMethodScreen`), Asr juristic methods (`JuristicMethodScreen`), high-latitude rules (`HighLatitudeRuleScreen`), and 12h/24h time formatting (`TimeFormatScreen`).
- **Native Android Adhan & Live Countdown** (`NativeAdhanBridge` + `AdhanAlarmScheduler.kt` + `AdhanForegroundService.kt` + `ForegroundPrayerService`):
  - Exact alarm scheduling for daily prayers, bundled Adhan audio (`azan1.mp3`), live ongoing countdown notification (enabled by default on fresh install), and battery optimization guidance (`BatteryOptimizationGuideSheet`).
- **Prayer Solace** (`PrayerSolaceScreen`): Contextual spiritual view per prayer showing solar horizon progress (`SolarTimelineCard`), Rakat breakdown (`RakatGuideCard`), Sunnah advice, and daily wisdom (`DailyWisdomCard`).
- **Monthly Timetable & Home Widget** (`MonthlyPrayerTimetableScreen`, `PrayerHomeWidgetProvider.kt`): Full-month prayer schedule view and Android home-screen widget support.

### 4. Home Dashboard
- **Real-Time Prayer Hero** (`HomeHeroPrayer` + `PrayerHorizonPainter`): Live countdown to the next prayer with solar/lunar arc progress.
- **Prayer Timeline & Night/Forbidden Windows**: Horizontal today's prayer strip (`HomePrayerTimeline`), Suhoor/Iftar/Tahajjud summary (`HomeNightPrayerCard`), and Makruh/forbidden time alerts (`HomeForbiddenTimesCard`).
- **Special Islamic Occasions** (`HomeSpecialEventCard` + `HomeEventDialogTracker`): Contextual cards for Jumu'ah (Surah Al-Kahf reminder), Ramadan, and Eid.
- **Continue Strip & Quick Hub**: One-tap resume for Hafizi Quran Sabaq/page (`HomeContinueStrip`) and grid shortcuts to every module (`HomeQuickHub`).

### 5. Amal Tracker & Spiritual Insights
- **Daily Worship Logging** (`AmalScreen` + `CurrentAmalRecordNotifier` + `AmalDao`):
  - **Five Obligatory Prayers** (`NamazTrackerCard`) with *In Masjid*, *On Time*, *Late*, and *Qadha* states.
  - **Sunan Rawatib**, **Nawafil**, **Quran & Adhkar**, **Fasting & Charity**, and **Qadha Umri** (`QadhaUmriNotifier`) counters.
  - Animated fulfillment ring (`AmalScoreRing`) with daily score calculation.
- **Weekly, Monthly & Yearly Analytics** (`AmalInsightsView`):
  - Weekly bar chart (`AmalWeeklyBarChart`), monthly activity heatmap (`AmalMonthlyHeatmap`), prayer status donut chart (`AmalPrayerDonutChart`), yearly trend sparkline (`AmalYearlyTrendChart`), and streak banner (`AmalStreakBanner`).

### 6. Qibla Compass
- **Sensor-Calibrated Compass** (`QiblaScreen` + `QiblahCompass` + `QiblaMath`):
  - Computes great-circle bearing and distance to the Holy Kaaba, displays live alignment state, metric cards (`QiblaMetricsGrid`), and interactive figure-8 calibration guidance (`QiblaCalibrationSheet`).

### 7. Hijri & Ramadan Calendars
- **Hijri Calendar** (`HijriCalendarScreen` + `HijriCorrectionScreen`): Monthly grid with lunar phase disc, Islamic milestones (`HijriCalendarEvents`), and manual +/- Hijri day offset.
- **Ramadan Calendar** (`RamadanCalendarScreen`): 30-day Sehri/Iftar schedule, Three Ashras duas (`ramadan_ashra_duas.dart`), and fasting status tracking (`FastingRepository`).

### 8. Dhikr, Duas, Namaz Guide & Asma ul Husna
- **Dhikr & Tasbeeh** (`DhikrScreen`): Tactile circular progress counter (`TasbeehCounterView`) with haptic feedback and curated Adhkar cards (`AdhkarCardView`).
- **Duas & Hisn al-Muslim** (`DuasHubScreen`, `DuaDetailScreen`, `DailyPrayerScreen`, `PrayerCategoryScreen`, `PrayerDetailScreen`): Searchable categories, favorites, per-dua tasbih counters, and adjustable Arabic font sizing.
- **Namaz & Wudu Guide** (`NamazGuideScreen`, `NamazPrayerDetailScreen`, `WuduScreen`): Step-by-step illustrated prayer & ablution instructions including Janazah and special prayers.
- **Asma ul Husna & Asma un Nabi** (`AsmaulHusnaScreen`, `AsmaulHusnaDetailScreen`): 99 Names with Arabic calligraphy, Urdu/English meanings, and reflection notes.

### 9. Sacred Share Studio
- **Shareable Card Generator** (`SacredShareStudioScreen` + `SacredShareCard`): Exports clean, high-resolution image cards for any **Quran Ayah** or **Asma ul Husna / Asma un Nabi** name with customizable Arabic/translation/Urdu toggles.

---

## Architecture & Project Structure

Muslim Hub follows a strict **Feature-First Clean Architecture**. Every feature under `lib/features/` is self-contained with uniform `presentation/`, `application/`, and `domain/` layers, mirrored 1:1 by `test/`.

```text
lib/
├── core/
│   ├── components/
│   │   ├── artwork/            # CustomPaint scenes, prayer thumbnails, hero backdrops
│   │   ├── cards/              # HubSelectionCard, LanguageFlagBadge, ReciterAvatar
│   │   ├── motion/             # HubOverscrollElastic, HubStaggeredEntrance
│   │   ├── scaffolds/          # SearchablePickerScaffold (shared across pickers)
│   │   └── sheets/             # BatteryOptimizationGuideSheet
│   ├── constants/              # AppBranding
│   ├── di/                     # DI container
│   ├── extensions/             # HijriDateFormatter, number localization
│   ├── navigation/             # AppRoutes, AppRouter, HubPageRoute, AnalyticsObserver
│   ├── providers/              # AppSettingsNotifier, currentDayProvider, core providers
│   ├── services/               # InAppReviewService, InAppUpdateService
│   ├── storage/                # Prefs wrapper
│   ├── theme/                  # AppTheme, AppColors, HubSpacing, HubScrollBehavior
│   ├── typography/             # HubTypography, localized font helpers
│   └── utils/                  # AppLogger
├── data/
│   ├── asma_ul_husna/          # Urdu meanings datasets
│   ├── database/               # AppDatabase (SQLite), AmalDao, QuranTextCacheDao, DbTables
│   ├── models/                 # Quran, Dua, Prayer, Location, Ramadan, Worship models
│   ├── providers/              # Riverpod data providers
│   ├── raw/                    # Raw Islamic text datasets
│   ├── repositories/           # Amal, Duas, Fasting, LastPlayed, QuranApi, Reciters
│   ├── services/               # Notifications, Adhan bridge, Background worker, Caching
│   ├── static_data/            # Curated offline catalogs & reciters list
│   └── storage/                # StorageBox abstraction
├── features/
│   ├── amal_tracker/           # presentation/{screens,widgets}, application/, domain/
│   ├── app_shell/              # AppShellScreen & HubBottomNavBar
│   ├── asma_ul_husna/          # 99 Names screens
│   ├── calendar/               # Hijri & Ramadan calendars
│   ├── dhikr/                  # Tasbeeh & Adhkar
│   ├── duas/                   # Duas hub, Daily prayers, Namaz & Wudu guides
│   ├── home/                   # Home dashboard & horizon painters
│   ├── onboarding/             # Welcome, location, notification onboarding flow
│   ├── prayer_times/           # Prayer times, solace, settings, location & sound pickers
│   ├── qibla/                  # Compass, calibration sheet & Qibla math
│   ├── quran/                  # Reader, audio, bookmarks, hafizi_quran/, reciters/, search/
│   ├── sacred_share_studio/    # Ayah & Asma image card studio
│   ├── settings/               # App settings, theme/language, about, legal, dev tools
│   └── splash/                 # Launch splash & asset pre-warming
├── l10n/                       # English & Urdu .arb files & generated localizations
└── main.dart                   # App bootstrap, Edge-to-Edge & background init
```

---

## Tech Stack & Key Packages

| Category | Packages |
| :--- | :--- |
| **State Management & Hooks** | `hooks_riverpod`, `flutter_hooks`, `rx_shared_preferences` |
| **Local Storage & Database** | `sqflite`, `shared_preferences`, `path_provider`, `flutter_cache_manager` |
| **Audio & Background Media** | `just_audio`, `just_audio_background` |
| **Prayer, Qibla & Calendar** | `adhan`, `hijri`, `flutter_qiblah_advanced`, `flutter_device_compass`, `geolocator`, `geocoding` |
| **Notifications & Scheduling** | `flutter_local_notifications`, `workmanager`, `timezone`, `flutter_timezone` |
| **UI, Motion & Typography** | `flutter_animate`, `flutter_svg`, `scrollable_positioned_list`, `shimmer`, `auto_size_text`, `toastification` |
| **Testing & Tooling** | `flutter_test`, `mocktail`, `sqflite_common_ffi`, `fake_async`, `clock`, `golden_toolkit` |

---

## Offline Persistence, Caching & Background Services

- **SQLite (`AppDatabase`)**: Stores daily Amal logs (`AmalDao`) and cached Quran translations (`QuranTextCacheDao`).
- **Persistent File Caches**:
  - **Hafizi 16-Line Pages** (`HafiziPageCacheManager`): Saved under `ApplicationDocumentsDirectory/quran_16_line/` so OS cache clears do not wipe downloaded Mushaf pages.
  - **Reciter Portraits** (`ReciterImageService`): Downloaded and indexed locally in `ApplicationDocumentsDirectory`.
- **Background Workers** (`BackgroundPrayerWorker`, `PrayerNotificationManager`, `NativeAdhanBridge`): Reschedules daily prayer notifications, live countdown notifications, and exact Adhan alarms via Android `AlarmManager` and foreground services.

---

## Typography, Localization & Motion System

- **Bilingual Support (`lib/l10n/`)**: Full English (`en`) and Urdu (`ur`) localization with automatic RTL layout mirroring.
- **Bundled Offline Fonts (`assets/fonts/`)**:
  - `Urbanist` (Regular, Medium, SemiBold, Bold) for Latin UI
  - `PDMS Saleem Quran` (aliased for both `PDMS Saleem Quran` and `IndoPak Nastaleeq`) for crisp Arabic script
  - `Noto Nastaliq Urdu` for Urdu Nastaleeq typography
- **Unified Page Transitions (`HubPageTransitionsBuilder` & `HubPageRoute`)**:
  - Paints a solid `Theme.of(context).scaffoldBackgroundColor` backdrop on every transition to eliminate dark Navigator flashes in Light & Dark modes.
  - Preserves native **Android 14 Predictive Back** and **iOS swipe-back** during interactive back gestures.
  - Uses **`silkGlide`** (RTL-aware 6% micro-glide + scale settle + fade) for standard routes and **`verticalLift`** (gentle 4.5% upward float) for sacred reader and studio routes.

---

## Android Optimization & Edge-to-Edge Compliance

Configured in `android/app/build.gradle`, `android/gradle.properties`, `MainActivity.kt`, and `res/values-v35/`:

- **AAB Size Reduction**:
  - R8 full-mode shrinking (`minifyEnabled = true`, `shrinkResources = true`, `android.enableR8.fullMode=true`, `android.enableResourceOptimizations=true`)
  - `resConfigs "en", "ur"` in `defaultConfig` to strip unused locale tables from AndroidX/Play dependencies
  - Explicit `bundle` splits for `language`, `density`, and `abi`
  - Optimized runtime assets (`3.49 MB` bundled after pruning unused fonts and build-time splash resources)
  - `META-INF` & `DebugProbesKt.bin` packaging exclusions
- **Android 15 / 16 Edge-to-Edge (`targetSdk = 36`)**:
  - `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` in `lib/main.dart`
  - `WindowCompat.setDecorFitsSystemWindows(window, false)` in `MainActivity.kt`
  - API 35+ styles (`values-v35/styles.xml` & `values-night-v35/styles.xml`) using `windowLayoutInDisplayCutoutMode = always` without deprecated status/navigation bar color XML attributes

---

## Getting Started

### Prerequisites
- **Flutter SDK** `>= 3.27.0` (with **Dart** `>= 3.10.0`)
- **Android Studio / SDK** (compileSdk `36`, minSdk `24`, Java `17`) or **Xcode** for iOS

### Setup & Run
```bash
# 1. Install dependencies
flutter pub get

# 2. Generate localizations (if modifying .arb files)
flutter gen-l10n

# 3. Run the app in debug mode
flutter run
```

### Build Release Android App Bundle (`.aab`)
```bash
flutter build appbundle \
  --release \
  --obfuscate \
  --split-debug-info=build/app/outputs/symbols
```
> Keep the generated `build/app/outputs/symbols` directory archived alongside each release so stack traces can be de-obfuscated with `flutter symbolize`.

---

## Customizing the UI

The UI layer is decoupled from business logic so you can re-skin or extend screens cleanly:

- **Colors & Brand Palettes**: [lib/core/theme/app_colors.dart](lib/core/theme/app_colors.dart)
- **Material Theme & Options**: [lib/core/theme/app_theme.dart](lib/core/theme/app_theme.dart)
- **Spacing & Scroll Physics**: [lib/core/theme/hub_spacing.dart](lib/core/theme/hub_spacing.dart) and [lib/core/theme/hub_physics.dart](lib/core/theme/hub_physics.dart)
- **Typography**: [lib/core/typography/app_typography.dart](lib/core/typography/app_typography.dart)
- **Page Transitions**: [lib/core/navigation/hub_page_route.dart](lib/core/navigation/hub_page_route.dart)
- **Translations**: `lib/l10n/app_en.arb` & `lib/l10n/app_ur.arb`

---

## Testing & Quality Verification

The repository includes **380 automated Flutter unit, widget, and end-to-end integration tests** under `test/` mirroring `lib/`, plus **7 Kotlin JVM unit tests** under `android/app/src/test/`:

```bash
# Static analysis across source and tests
flutter analyze lib/ test/

# Run all 380 Flutter tests
flutter test --reporter compact

# Run native Kotlin offline prayer & visual geometry tests
cd android && ./gradlew :app:testDebugUnitTest --no-daemon
```

---

## Free Usage & Non-Commercial License

Licensed under the **[Muslim Hub Free-Forever Non-Commercial License](LICENSE)** and shared **100% free of cost for everyone — never to be monetized, sold, or filled with ads or paywalls**. You are welcome to:
- Use the app personally or for your masjid and community
- Study the Feature-First Clean Architecture and tests
- Customize the UI, themes, typography, and features while keeping distributions completely free of cost, ad-free, and non-commercial

Please keep all Islamic content authentic and respectful, preserve the [LICENSE](LICENSE), and remember the contributors in your prayers. **JazakAllahu Khayran.**

---

## Maintainer & Contact

- **Organization:** SmartAI Labs (Peshawar, KPK, Pakistan)
- **Lead Developer:** Feras Ali Shah
- **Email:** `smartailabs@gmail.com`
- **Website:** [smartailabs.com](https://smartailabs.com)
