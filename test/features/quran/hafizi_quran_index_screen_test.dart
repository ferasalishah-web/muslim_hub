import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/screens/hafizi_quran_index_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HafiziQuranData quran;
  late SharedPreferences prefs;

  setUpAll(() async {
    quran = HafiziQuranData.instance;
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget buildIndexScreen({required int currentPage, required bool standalone, NavigatorObserver? observer}) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sixteenLineQuranProvider.overrideWith((ref) => quran),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: observer != null ? [observer] : [],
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
        routes: {
          AppRoutes.sixteenLineQuran: (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            final page = args is int
                ? args
                : (args is HafiziPagePosition
                    ? args.page
                    : (args is Map ? (args['page'] ?? args['initialPage']) : 1));
            return Scaffold(body: Text('HafiziQuranScreen Page $page'));
          },
        },
        home: HafiziQuranIndexScreen(
          currentPage: currentPage,
          standalone: standalone,
        ),
      ),
    );
  }

  testWidgets('Standalone mode shows Resume banner and opens reader on tap', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildIndexScreen(currentPage: 387, standalone: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Resume Reading'), findsOneWidget);
    expect(find.text('Hafizi Quran'), findsOneWidget);

    // Tap Resume banner
    await tester.tap(find.text('Resume Reading'));
    await tester.pumpAndSettle();

    expect(find.text('HafiziQuranScreen Page 387'), findsOneWidget);
  });

  testWidgets('Standalone mode selects Surah and opens reader without returning to home', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildIndexScreen(currentPage: 1, standalone: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Tap Surah 2 (Al-Baqarah)
    final surah2Finder = find.byKey(const ValueKey('sixteen-line-surah-2'));
    expect(surah2Finder, findsOneWidget);
    await tester.tap(surah2Finder);
    await tester.pumpAndSettle();

    // Must navigate directly to reader for Al-Baqarah (starts on page 2)
    expect(find.text('HafiziQuranScreen Page 2'), findsOneWidget);
  });

  testWidgets('Standalone mode selects Juz and opens reader', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildIndexScreen(currentPage: 1, standalone: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Switch to Juz tab
    await tester.tap(find.text('Juz'));
    await tester.pumpAndSettle();

    final expectedPage = quran.juzStartPages[1];

    // Tap Juz 2, which opens the quarter picker dialog
    final juz2Finder = find.byKey(const ValueKey('sixteen-line-juz-2'));
    expect(juz2Finder, findsOneWidget);
    await tester.tap(juz2Finder);
    await tester.pumpAndSettle();

    // Tap Start of Juz 2 in the dialog
    final startFinder = find.byKey(const ValueKey('sixteen-line-juz-2-start'));
    expect(startFinder, findsOneWidget);
    await tester.tap(startFinder);
    await tester.pumpAndSettle();

    expect(find.text('HafiziQuranScreen Page $expectedPage'), findsOneWidget);
  });

  testWidgets('Standalone mode enters page query and jumps to page', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildIndexScreen(currentPage: 1, standalone: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Open AppBar search and enter page 387
    await tester.tap(find.byKey(const ValueKey('sixteen-line-search-toggle')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '387');
    await tester.pumpAndSettle();

    // Tap page jump card
    final jumpCardFinder = find.byKey(const ValueKey('sixteen-line-page-go'));
    expect(jumpCardFinder, findsOneWidget);
    await tester.tap(jumpCardFinder);
    await tester.pumpAndSettle();

    expect(find.text('HafiziQuranScreen Page 387'), findsOneWidget);
  });

  testWidgets('Non-standalone mode pops with HafiziPagePosition on selection', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    HafiziPagePosition? poppedPosition;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sixteenLineQuranProvider.overrideWith((ref) => quran),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedPosition = await Navigator.of(context).push<HafiziPagePosition>(
                    MaterialPageRoute(
                      builder: (_) => const HafiziQuranIndexScreen(
                        currentPage: 1,
                        standalone: false,
                      ),
                    ),
                  );
                },
                child: const Text('Open Index'),
              ),
            ),
          ),
        ),
      ),
    );

    // Open index
    await tester.tap(find.text('Open Index'));
    await tester.pumpAndSettle();

    // Non-standalone should NOT show resume banner
    expect(find.text('Resume Reading'), findsNothing);

    // Tap Surah 1
    final surah1Finder = find.byKey(const ValueKey('sixteen-line-surah-1'));
    expect(surah1Finder, findsOneWidget);
    await tester.tap(surah1Finder);
    await tester.pumpAndSettle();

    expect(poppedPosition, isNotNull);
    expect(poppedPosition?.page, equals(1));
  });
}
