import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/data/repositories/quran_api_repository.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/home/presentation/screens/home_screen.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    bool resetPreferences = true,
  }) async {
    if (resetPreferences) {
      SharedPreferences.setMockInitialValues({
        'app_settings': jsonEncode({
          'language': 'en',
          'hijriCorrection': 'none',
          'themeMode': 'light',
          'themeIndex': 0,
          'ramadanViewMode': 0,
        }),
        for (final occurrence in homeEventsOn(
          DateTime.now(),
          HijriCalendar.now(),
          const {},
        ))
          'home_event_dialog_seen_${occurrence.event.name}': occurrence.id,
      });
    }
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          quranDataProvider.overrideWith(
            (ref) async => QuranData(
              surah: [
                Surah(
                  surahNumber: 1,
                  name: 'Al-Fatihah',
                  englishName: 'Al-Fatihah',
                  englishNameTranslation: 'The Opening',
                  revelationType: 'Meccan',
                  ayahs: const [
                    Ayah(
                      number: 1,
                      numberInSurah: 1,
                      text: 'Dynamic daily ayah',
                      juz: 1,
                      surahNumber: 1,
                    ),
                  ],
                ),
              ],
            ),
          ),
          quranEditionTextProvider.overrideWith(
            (ref, key) async => {1: 'Dynamic daily translation'},
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(useMaterial3: true),
          home: const HomeScreen(),
          routes: {
            AppRoutes.completeNamazGuide: (_) =>
                const Scaffold(body: Text('Namaz destination')),
            AppRoutes.ayahPictureMaker: (_) =>
                const Scaffold(body: Text('Ayah Picture destination')),
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('renders Muslim Hub dashboard sections', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpHome(tester);

    expect(find.text('Assalamu Alaikum!'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-essentials-dock')), findsOneWidget);
    expect(find.text('Duas'), findsOneWidget);
    expect(find.text('Qibla'), findsOneWidget);
    expect(find.text("Today's Amal"), findsNothing);
    expect(find.byKey(const ValueKey('home-more-timings-toggle')), findsNothing);
    expect(find.text('Sacred Timings'), findsOneWidget);
  });
}
