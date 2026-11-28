import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/models/daily_prayer.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/services/country_city_service.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/settings_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/language_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/theme_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/about/about_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/about/legal_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/about/licenses_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/about/version_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/developer/developer_panel_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/developer/developer_shared_prefs_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_notification_settings_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/monthly_prayer_timetable_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/daily_prayer_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/prayer_category_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/prayer_detail_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_picker_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/calculation_method_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/juristic_method_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/high_latitude_rule_screen.dart';
import 'package:muslim_hub/features/calendar/presentation/screens/hijri_correction_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/notification_sound_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:muslim_hub/features/dhikr/presentation/screens/dhikr_screen.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/screens/amal_screen.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/features/asma_ul_husna/presentation/screens/asma_ul_husna_screen.dart';
import 'package:muslim_hub/features/asma_ul_husna/presentation/screens/asma_ul_husna_detail_screen.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/screens/sacred_share_studio_screen.dart';
import 'package:muslim_hub/features/calendar/presentation/screens/hijri_calendar_screen.dart';
import 'package:muslim_hub/features/calendar/presentation/screens/ramadan_calendar_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/duas_hub_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/namaz_prayer_detail_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/wudu_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/namaz_guide_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_hub_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/read_quran_home_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/listen_quran_home_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/ayah_focus_screen.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings.dart';
import 'package:muslim_hub/features/quran/reciters/presentation/screens/reciter_selection_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_index_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';

// ---------------------------------------------------------------------------
// Route name constants — the complete navigation graph of the app
// ---------------------------------------------------------------------------
class AppRoutes {
  AppRoutes._();

  // -- Core App Shell & Home --
  static const root = '/';
  static const home = '/home';
  static const onboarding = '/onboarding';
  static const qibla = '/qibla';
  static const dhikr = '/dhikr';
  static const amal = '/amal';
  static const settings = '/settings';

  // -- Settings & Configuration --
  static const language = '/settings/language';
  static const location = '/settings/location';
  static const countryPicker = '/settings/location/country';
  static const cityPicker = '/settings/location/city';
  static const theme = '/settings/theme';
  static const about = '/about';
  static const privacy = '/privacy';
  static const terms = '/terms';
  static const version = '/version';
  static const licenses = '/licenses';
  static const licenseDetail = '/licenses/detail';
  static const developerSharedPrefs = '/developer/shared-prefs';
  static const developerPanel = '/developer';

  // -- Prayer Times & Settings --
  static const prayerTimes = '/prayer-times';
  static const prayerSolace = '/prayer-times/solace';
  static const dailyPrayer = '/daily-prayer';
  static const prayerCategory = '/daily-prayer/category';
  static const prayerDetail = '/daily-prayer/detail';
  static const calculationMethod = '/prayer-times/calculation-method';
  static const juristicMethod = '/prayer-times/juristic-method';
  static const highLatitudeRule = '/prayer-times/high-latitude-rule';
  static const hijriCorrection = '/prayer-times/hijri-correction';
  static const notificationSound = '/prayer-times/notification-sound';
  static const prayerNotificationSettings = '/prayer-times/notifications';
  static const monthlyPrayerTimetable = '/prayer-times/monthly-timetable';

  // -- Quran --
  static const quran = '/quran';
  static const readQuranHome = '/quran/read';
  static const listenQuranHome = '/quran/listen';
  static const quranDetails = '/quran/details';
  static const ayahFocus = '/quran/ayah-focus';
  static const quranViewSettings = '/quran/view-settings';
  static const chooseReciter = '/quran/choose-reciter';
  static const ayahPictureMaker = '/quran/ayah-picture';
  static const translationSelection = '/quran/translation-selection';
  static const fontSelection = '/quran/font-selection';
  static const arabicFontSelection = '/quran/arabic-font-selection';
  static const sixteenLineQuran = '/quran/sixteen-line-quran';
  static const sixteenLineQuranIndex = '/quran/sixteen-line-quran-index';
  static const sixteenLineQuranJuzIndex = sixteenLineQuranIndex;

  // -- Duas & Hisn al-Muslim (300+ Authentic Supplications) --
  static const duas = '/duas';
  static const duaDetail = '/duas/detail';

  // -- Daily Prayer / Namaz & Guides --
  static const namazPrayerDetail = '/namaz-prayer/detail';
  static const wuduProcedure = '/wudu-procedure';
  static const wuduGuide = '/wudu-guide';
  static const completeNamazGuide = '/namaz-prayer/complete-guide';

  // -- Calendars & 99 Names --
  static const ramadanCalendar = '/ramadan-calendar';
  static const hijriCalendar = '/hijri-calendar';
  static const asmaulHusna = '/asmaul-husna';
  static const asmaulHusnaDetail = '/asmaul-husna/detail';
  static const asmaUnNabi = '/asmaun-nabi';
  static const asmaUnNabiDetail = '/asmaun-nabi/detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Decode and normalize the route name (handles 'Home%20Screen' -> 'Home Screen')
    final rawName = settings.name ?? '';
    final name = Uri.decodeComponent(rawName).trim();

    switch (name) {
      // 1. Root & Home Screen (all variants connected to real AppShellScreen)
      case root:
      case home:
      case AnalyticsScreenNames.home:
      case 'HomeScreen':
        return _build(settings, const AppShellScreen());

      // 2. Onboarding
      case onboarding:
      case AnalyticsScreenNames.onboarding:
        return _build(settings, const OnboardingScreen());

      // 3. Settings & Appearance
      case AppRoutes.settings:
      case AnalyticsScreenNames.settings:
        return _build(settings, const SettingsScreen());

      case language:
      case '/language':
      case AnalyticsScreenNames.language:
        return _build(settings, const LanguageScreen());

      case location:
      case '/location':
      case AnalyticsScreenNames.location:
        return _build(settings, const LocationScreen());

      case countryPicker:
      case '/location/country':
      case AnalyticsScreenNames.countryPicker:
        return _build(settings, const CountryPickerScreen());

      case cityPicker:
      case '/location/city':
      case AnalyticsScreenNames.cityPicker:
        final country = settings.arguments as CountryOption?;
        if (country != null) {
          return _build(settings, CityPickerScreen(country: country));
        }
        return _build(settings, const LocationScreen());

      case theme:
      case '/theme':
      case AnalyticsScreenNames.theme:
        return _build(settings, const ThemeScreen());

      // 4. Qibla & Tab Screens
      case qibla:
      case AnalyticsScreenNames.qibla:
        return _build(settings, const QiblaScreen());

      case dhikr:
      case '/tasbih':
        return _build(settings, const DhikrScreen());

      case amal:
      case '/tracker':
        return _build(settings, const AmalScreen());

      // 5. Prayer Times & Calculations
      case prayerTimes:
      case 'Prayer Times Screen':
        return _build(settings, const PrayerTimesScreen());

      case prayerSolace:
      case 'Prayer Solace Screen':
        final args = settings.arguments as PrayerSolaceArgs;
        return _build(settings, PrayerSolaceScreen(args: args));

      case monthlyPrayerTimetable:
      case 'Monthly Prayer Schedule':
        final args = settings.arguments;
        if (args is MonthlyPrayerTimetableArgs) {
          return _build(
            settings,
            MonthlyPrayerTimetableScreen(
              location: args.location,
              initialDate: args.initialDate,
              initialPrayer: args.initialPrayer,
            ),
          );
        } else if (args is Map<String, dynamic>) {
          return _build(
            settings,
            MonthlyPrayerTimetableScreen(
              location: args['location'] as UserLocation,
              initialDate: args['initialDate'] as DateTime?,
              initialPrayer: args['initialPrayer'] as Prayer?,
            ),
          );
        }
        return _build(
          settings,
          MonthlyPrayerTimetableScreen(
            location: const UserLocation(
              33.6844,
              73.0479,
              city: 'Islamabad',
              country: 'Pakistan',
            ),
          ),
        );

      case calculationMethod:
      case '/calculation-method':
      case AnalyticsScreenNames.calculationMethod:
        return _build(settings, const CalculationMethodScreen());

      case juristicMethod:
      case '/juristic-method':
      case AnalyticsScreenNames.juristicMethod:
        return _build(settings, const JuristicMethodScreen());

      case highLatitudeRule:
      case '/high-latitude-rule':
      case AnalyticsScreenNames.highLatitudeRule:
        return _build(settings, const HighLatitudeRuleScreen());

      case hijriCorrection:
      case '/hijri-correction':
      case AnalyticsScreenNames.hijriCorrection:
        return _build(settings, const HijriCorrectionScreen());

      case notificationSound:
      case '/notification-sound':
      case AnalyticsScreenNames.notificationSound:
        final args = settings.arguments as Map<String, dynamic>?;
        if (args != null &&
            args.containsKey('prayerKey') &&
            args.containsKey('prayerName')) {
          return _build(
            settings,
            NotificationSoundScreen(
              prayerKey: args['prayerKey'] as PrayerNotifKey,
              prayerName: args['prayerName'] as String,
            ),
          );
        }
        return _build(settings, const PrayerTimesScreen());

      case prayerNotificationSettings:
      case AnalyticsScreenNames.prayerNotificationSettings:
        return _build(settings, const PrayerNotificationSettingsScreen());

      case dailyPrayer:
      case 'Daily Prayer Screen':
        return _build(settings, const DailyPrayerScreen());

      case prayerCategory:
        final args = settings.arguments as Map<String, dynamic>?;
        return _build(
          settings,
          PrayerCategoryScreen(
            categoryId: args?['categoryId'] as String? ?? 'farz',
            categoryName:
                args?['categoryName'] as String? ?? 'Obligatory Prayers',
          ),
        );

      case prayerDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        if (args != null && args['prayer'] != null) {
          return _build(
            settings,
            PrayerDetailScreen(prayer: args['prayer'] as DailyPrayer),
          );
        }
        return _build(settings, const DailyPrayerScreen());

      // 6. Quran
      case quran:
      case AnalyticsScreenNames.quran:
        return _build(settings, const QuranHubScreen());

      case readQuranHome:
      case 'Read Quran Screen':
        final initialIndex = (settings.arguments as int?) ?? 0;
        return _build(
          settings,
          ReadQuranHomeScreen(initialTabIndex: initialIndex),
        );

      case listenQuranHome:
      case 'Listen Quran Screen':
        final args = settings.arguments as ListenQuranArgs?;
        return _build(
            settings, ListenQuranHomeScreen(args?.surahList ?? const []));

      case sixteenLineQuran:
      case 'Sixteen Line Quran Screen':
        final args = settings.arguments;
        int? initialPage;
        int? initialLine;
        if (args is int) {
          initialPage = args;
        } else if (args is HafiziPagePosition) {
          initialPage = args.page;
          initialLine = args.line;
        } else if (args is Map<String, dynamic>) {
          initialPage = (args['initialPage'] ?? args['startPage'] ?? args['page']) as int?;
          initialLine = args['line'] as int?;
        }
        return _build(
          settings,
          HafiziQuranScreen(
            initialPage: initialPage,
            initialLine: initialLine,
          ),
        );

      case sixteenLineQuranIndex:
      case 'Sixteen Line Quran Index Screen':
      case 'Quran Juz Index Screen':
        int page = 1;
        bool standalone = false;
        final args = settings.arguments;
        if (args is int) {
          page = args;
        } else if (args is Map<String, dynamic>) {
          page = (args['page'] as int?) ?? 1;
          standalone = (args['standalone'] as bool?) ?? false;
        }
        return _build(
          settings,
          HafiziQuranIndexScreen(
            currentPage: page,
            standalone: standalone,
          ),
        );

      case quranDetails:
      case 'Quran Details Screen':
        final args = settings.arguments as QuranDetailsArgs?;
        if (args != null) {
          return _build(
            settings,
            QuranReaderScreen(
              args: args.detailArgs,
              initialAyahNumber: args.initialAyahNumber,
              autoPlay: args.autoPlay,
            ),
          );
        }
        return _build(settings, const ReadQuranHomeScreen());

      case ayahFocus:
      case 'Ayah Focus Screen':
        return _build(settings, const AyahFocusScreen());

      case quranViewSettings:
      case fontSelection:
      case arabicFontSelection:
      case 'Quran View Settings Screen':
      case 'Font Selection Screen':
      case 'Arabic Font Selection Screen':
        return _build(settings, const QuranViewSettingsScreen());

      case chooseReciter:
      case 'Choose Reciter Screen':
        return _build(settings, const ReciterSelectionScreen());

      case ayahPictureMaker:
      case 'Ayah Picture Maker Screen':
        final args = settings.arguments as SacredShareStudioArgs?;
        return _build(
          settings,
          SacredShareStudioScreen(
            initialSurahNumber: args?.surahNumber ?? 1,
            initialAyahNumber: args?.ayahNumber ?? 1,
            initialAsmaNumber: args?.asmaNumber,
            initialAsmaCollection:
                args?.asmaCollection ?? SacredNameCollection.allah,
          ),
        );

      case translationSelection:
      case 'Translation Selection Screen':
        return _build(settings, const TranslationSelectionScreen());

      // 7. Duas & Hisn al-Muslim (300+ Supplications)
      case duas:
      case 'Duas & Azkar':
      case 'Duas Hub Screen':
        return _build(settings, const DuasHubScreen());

      case duaDetail:
      case 'Dua Detail Screen':
        final args = settings.arguments as DuaItem?;
        if (args != null) {
          return _build(settings, DuaDetailScreen(dua: args));
        }
        return _build(settings, const DuasHubScreen());

      // 8. Daily Prayer / Namaz & Guides
      case namazPrayerDetail:
      case 'Namaz Prayer Details Screen':
        final args = settings.arguments as Map<String, dynamic>?;
        return _build(
          settings,
          NamazPrayerDetailScreen(
            prayerId: args?['prayerId'] as String? ?? 'fajr',
          ),
        );

      case wuduProcedure:
      case wuduGuide:
      case 'Wudu Procedure Screen':
      case 'Wudu Guide Screen':
        return _build(settings, const WuduScreen());

      case completeNamazGuide:
      case 'Complete Namaz Guide Screen':
        return _build(settings, const NamazGuideScreen());

      // 9. Calendars & 99 Names
      case ramadanCalendar:
      case 'Ramadan Calendar Screen':
        return _build(settings, const RamadanCalendarScreen());

      case hijriCalendar:
      case 'Hijri Calendar Screen':
        return _build(settings, const HijriCalendarScreen());

      case asmaulHusna:
      case 'Asma ul Husna Screen':
        return _build(settings, const AsmaulHusnaScreen());

      case asmaulHusnaDetail:
      case AnalyticsScreenNames.asmaulHusnaDetail:
        final index = settings.arguments as int? ?? 0;
        return _build(
          settings,
          AsmaulHusnaDetailScreen(initialIndex: index),
        );

      case asmaUnNabi:
      case 'Asma un Nabi Screen':
        return _build(
          settings,
          const AsmaulHusnaScreen(collection: SacredNameCollection.prophet),
        );

      case asmaUnNabiDetail:
      case AnalyticsScreenNames.asmaUnNabiDetail:
        final index = settings.arguments as int? ?? 0;
        return _build(
          settings,
          AsmaulHusnaDetailScreen(
            initialIndex: index,
            collection: SacredNameCollection.prophet,
          ),
        );

      // 10. Legal, About, Version & Developer
      case about:
      case 'About Screen':
        return _build(settings, const AboutScreen());

      case version:
      case 'Version Screen':
        return _build(settings, const VersionScreen());

      case licenses:
      case 'Licenses Screen':
        return _build(settings, const LicensesScreen());

      case privacy:
      case 'Privacy Policy Screen':
        return _build(
          settings,
          const LegalScreen(document: LegalDocument.privacy),
        );

      case terms:
      case 'Terms and Conditions Screen':
        return _build(
          settings,
          const LegalScreen(document: LegalDocument.terms),
        );

      case developerPanel:
      case 'Developer Panel Screen':
        return _build(settings, const DeveloperPanelScreen());

      case developerSharedPrefs:
      case 'Developer Preferences Screen':
        return _build(settings, const DeveloperSharedPrefsScreen());

      // Safe fallback: gracefully loads AppShellScreen instead of crashing
      default:
        return _build(settings, const AppShellScreen());
    }
  }

  static Route<T> _build<T>(RouteSettings settings, Widget page) {
    return HubPageRoute<T>(settings: settings, builder: (_) => page);
  }
}

// ---------------------------------------------------------------------------
// Argument classes for parameterized routes
// ---------------------------------------------------------------------------

class QuranDetailsArgs {
  final QuranDetailArgs detailArgs;
  final int? initialAyahNumber;
  final bool autoPlay;

  const QuranDetailsArgs(
    this.detailArgs, {
    this.initialAyahNumber,
    this.autoPlay = false,
  });
}

class SacredShareStudioArgs {
  const SacredShareStudioArgs.ayah({
    required this.surahNumber,
    required this.ayahNumber,
  }) : asmaNumber = null,
       asmaCollection = SacredNameCollection.allah;

  const SacredShareStudioArgs.asma({
    required this.asmaNumber,
    this.asmaCollection = SacredNameCollection.allah,
  }) : surahNumber = null,
       ayahNumber = null;

  final int? surahNumber;
  final int? ayahNumber;
  final int? asmaNumber;
  final SacredNameCollection asmaCollection;
}

class ListenQuranArgs {
  final List<Surah> surahList;

  const ListenQuranArgs(this.surahList);
}
