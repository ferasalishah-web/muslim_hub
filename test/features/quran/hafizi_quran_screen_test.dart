import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_scanned_page.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final locale in const [Locale('en'), Locale('ur')]) {
    testWidgets(
      'Renders HafiziQuranScreen without top sliders or offline card, opens 8 duotone themes & sound toggle cleanly (${locale.languageCode})',
      (tester) async {
        final quran = HafiziQuranData.instance;

        SharedPreferences.setMockInitialValues({
          'sixteen_line_quran_theme_mode': 'classic',
          'sixteen_line_quran_flip_sound': true,
        });
        final prefs = await SharedPreferences.getInstance();

        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              sixteenLineQuranProvider.overrideWith((ref) => quran),
            ],
            child: MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData.light().copyWith(
                extensions: const [
                  HubTheme(
                    bgColor: Color(0xFFFAF7F2),
                    primaryColor: Color(0xFF047857),
                    secondaryColor: Color(0xFF047857),
                    textColor: Color(0xFF181D1A),
                  ),
                ],
              ),
              home: const HafiziQuranScreen(initialPage: 2),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.byType(HafiziQuranScreen), findsOneWidget);
        expect(find.byType(HafiziScannedPage), findsWidgets);

        // Top-right sliders (tune) button must be completely removed.
        expect(find.byIcon(Icons.tune_rounded), findsNothing);
        expect(tester.takeException(), isNull);

        // Open Themes & Sound card from the bottom dock Palette icon.
        await tester.tap(
          find.byKey(const ValueKey('sixteen-line-display-settings-action')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final isUrdu = locale.languageCode == 'ur';
        expect(
          find.text(isUrdu ? 'مطالعہ، تھیمز اور آواز' : 'Reading Themes & Sound'),
          findsOneWidget,
        );

        // Offline Mushaf Storage card must NOT be present in this sheet.
        expect(
          find.text(isUrdu ? 'مکمل قرآن آف لائن محفوظ کریں' : 'Offline Mushaf Storage'),
          findsNothing,
        );

        // Verify all 8 distinct duotone themes display cleanly with zero overflow/cutouts.
        expect(find.text(isUrdu ? 'کلاسک' : 'Classic'), findsOneWidget);
        expect(find.text(isUrdu ? 'ڈیفالٹ' : 'Default'), findsOneWidget);
        expect(find.text(isUrdu ? 'سیپیا' : 'Sepia'), findsOneWidget);
        expect(find.text(isUrdu ? 'گلابی' : 'Rose'), findsOneWidget);
        expect(find.text(isUrdu ? 'سبز کاغذ' : 'Soft Mint'), findsOneWidget);
        expect(find.text(isUrdu ? 'مڈ نائٹ' : 'Midnight'), findsOneWidget);
        expect(find.text(isUrdu ? 'زمرد' : 'Emerald'), findsOneWidget);
        expect(find.text(isUrdu ? 'نیوی شب' : 'Royal Navy'), findsOneWidget);
        expect(find.text(isUrdu ? 'خالص سیاہ' : 'AMOLED'), findsOneWidget);

        // Switch theme to Rose and then Royal Navy and verify persistence.
        await tester.tap(find.text(isUrdu ? 'گلابی' : 'Rose'));
        await tester.pump();
        expect(prefs.getString('sixteen_line_quran_theme_mode'), 'rose');

        await tester.tap(find.text(isUrdu ? 'نیوی شب' : 'Royal Navy'));
        await tester.pump();
        expect(prefs.getString('sixteen_line_quran_theme_mode'), 'navy');

        // Toggle Page-Turn Sound Off and verify persistence.
        final soundSwitch = find.byKey(const ValueKey('sixteen-line-sound-switch'));
        expect(soundSwitch, findsOneWidget);
        await tester.tap(soundSwitch);
        await tester.pump();
        expect(prefs.getBool('sixteen_line_quran_flip_sound'), isFalse);

        // Toggle back On cleanly.
        await tester.tap(soundSwitch);
        await tester.pump();
        expect(prefs.getBool('sixteen_line_quran_flip_sound'), isTrue);

        // Redundant Open Surah & Juz Index row is removed from Themes & Sound sheet.
        expect(
          find.text(isUrdu ? 'سورۃ اور پارہ انڈیکس کھولیں' : 'Open Surah & Juz Index'),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
