import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_hub_screen.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_daily_surahs_strip.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'QuranHubScreen renders clean editorial Resume card, 2-card editions, and Daily Surahs (en)',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'sixteen_line_quran_last_page': 7,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: QuranHubScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(QuranHubScreen), findsOneWidget);
      expect(find.text('Holy Quran'), findsOneWidget);
      expect(find.text('Hafizi Quran · Page 7'), findsOneWidget);
      expect(find.textContaining('HAFIZI QURAN'), findsNothing);
      expect(find.byType(QuranEditionCard), findsNWidgets(2));
      expect(find.text('Quran Reader'), findsOneWidget);
      expect(find.text('Hafizi Mushaf'), findsOneWidget);
      expect(find.byType(QuranDailySurahsStrip), findsOneWidget);
      expect(find.text('Surah Yaseen'), findsOneWidget);
    },
  );

  testWidgets('QuranHubScreen renders pure Urdu typography when locale is ur', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'sixteen_line_quran_last_page': 7,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          locale: Locale('ur'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuranHubScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('القرآن الکریم'), findsOneWidget);
    expect(find.text('قرآن ریڈر'), findsOneWidget);
    expect(find.text('حافظی قرآن'), findsOneWidget);
    expect(find.text('مسنون سورتیں'), findsOneWidget);
  });
}
