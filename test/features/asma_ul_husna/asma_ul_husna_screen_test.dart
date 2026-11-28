import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_un_nabi_urdu_meanings.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/features/asma_ul_husna/presentation/screens/asma_ul_husna_detail_screen.dart';
import 'package:muslim_hub/features/asma_ul_husna/presentation/screens/asma_ul_husna_screen.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/sacred_share_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_quick_hub.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';

const _testAsmaList = [
  AsmaUlHusna(
    name: 'الرَّحْمَنُ',
    transliteration: 'Ar Rahmaan',
    number: 1,
    found: '(1:3) (17:110)',
    meaning: 'The Beneficent',
    desc: 'He who wills goodness and mercy for all His creatures',
    videoIds: ['dn-oVlmwVqk'],
  ),
  AsmaUlHusna(
    name: 'الرَّحِيمُ',
    transliteration: 'Ar Raheem',
    number: 2,
    found: '(2:163) (3: 31) (4:100) (5:3)',
    meaning: 'The Merciful',
    desc: 'He who acts with extreme kindness',
    videoIds: ['dn-oVlmwVqk'],
  ),
];

Widget createTestableWidget({required Widget child}) {
  return ProviderScope(
    overrides: [asmaUlHusnaProvider.overrideWith((ref) => _testAsmaList)],
    child: MaterialApp(
      theme: ThemeData.dark().copyWith(
        extensions: [
          HubTheme(
            bgColor: Colors.grey[900]!,
            primaryColor: Colors.blue,
            secondaryColor: Colors.blueAccent,
            textColor: Colors.white,
          ),
        ],
      ),
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AsmaulHusnaScreen', () {
    testWidgets('renders screen with correct title', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );

      expect(find.byType(AsmaulHusnaScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text("Asma'ul Husna"), findsOneWidget);
    });

    testWidgets('renders the shared HubAppBar', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );

      expect(find.byType(HubAppBar), findsOneWidget);
    });

    testWidgets('renders ListView with names', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('displays both names correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );
      await tester.pumpAndSettle();

      // Arabic names
      expect(find.text("الرَّحْمَنُ"), findsOneWidget);
      expect(find.text("الرَّحِيمُ"), findsOneWidget);
      // Meanings
      expect(find.text("The Beneficent"), findsOneWidget);
      expect(find.text("The Merciful"), findsOneWidget);
      // Number and transliteration headings
      expect(find.text("1- Ar Rahmaan"), findsOneWidget);
      expect(find.text("2- Ar Raheem"), findsOneWidget);
    });

    testWidgets('displays number badges', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('asma_name_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('asma_name_2')), findsOneWidget);
      expect(find.byType(Card), findsNothing);
    });

    testWidgets('has share icon for each card', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(CupertinoIcons.share), findsNWidgets(2));
    });

    testWidgets('opens the picture maker with the selected Asma number', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [asmaUlHusnaProvider.overrideWith((ref) => _testAsmaList)],
          child: MaterialApp(
            home: const AsmaulHusnaScreen(),
            onGenerateRoute: (settings) {
              if (settings.name != AppRoutes.ayahPictureMaker) return null;
              final args = settings.arguments! as SacredShareStudioArgs;
              return MaterialPageRoute<void>(
                builder: (_) => Text('Asma ${args.asmaNumber} picture'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(CupertinoIcons.share).first);
      await tester.pumpAndSettle();

      expect(find.text('Asma 1 picture'), findsOneWidget);
    });

    testWidgets('tapping a card opens its scrollable detail page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('2- Ar Raheem'));
      await tester.pumpAndSettle();

      expect(find.byType(AsmaulHusnaDetailScreen), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('Meaning'), findsOneWidget);
      expect(find.text('The Merciful'), findsOneWidget);
      expect(find.text('Explanation'), findsOneWidget);
      expect(find.text('He who acts with extreme kindness'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AsmaulHusnaDetailScreen),
          matching: find.byType(ListView),
        ),
        findsOneWidget,
      );
    });

    testWidgets('swiping moves between names without nav buttons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: const AsmaulHusnaDetailScreen(initialIndex: 0),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Ar Rahmaan'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);

      await tester.fling(
        find.byKey(const ValueKey('asma_detail_pages')),
        const Offset(-400, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('Ar Raheem'), findsOneWidget);
    });

    testWidgets('screen completes without errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(child: const AsmaulHusnaScreen()),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group("Asma'un Nabi ﷺ reuse", () {
    test('provides 99 unique Prophet names with English and Urdu meanings', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final names = container.read(asmaUnNabiProvider);
      expect(names, hasLength(99));

      for (var i = 0; i < 99; i++) {
        final item = names[i];
        expect(item.number, i + 1);
        expect(item.name.trim(), isNotEmpty);
        expect(item.transliteration.trim(), isNotEmpty);
        expect(item.meaning.trim(), isNotEmpty);
        expect(item.desc.trim(), isNotEmpty);
        expect(asmaUnNabiUrduMeanings[item.number]?.trim(), isNotEmpty);
        expect(asmaUnNabiUrduDescription(item.number).trim(), isNotEmpty);
      }
    });

    testWidgets(
      'reuses AsmaulHusnaScreen & DetailScreen in English and Urdu locales',
      (WidgetTester tester) async {
        Future<void> pumpInLocale(Locale locale) async {
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                key: ValueKey(locale.languageCode),
                locale: locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: const AsmaulHusnaScreen(
                  collection: SacredNameCollection.prophet,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        await pumpInLocale(const Locale('en'));
        expect(find.text("Asma'un Nabi ﷺ"), findsOneWidget);
        expect(find.text('1- Muhammad'), findsOneWidget);
        expect(find.text('The Praised One'), findsOneWidget);

        await tester.tap(find.text('1- Muhammad'));
        await tester.pumpAndSettle();
        expect(find.byType(AsmaulHusnaDetailScreen), findsOneWidget);
        expect(find.text('1 / 99'), findsOneWidget);

        await pumpInLocale(const Locale('ur'));
        expect(find.text('اسماء النبی ﷺ'), findsOneWidget);
        expect(find.text('بہت تعریف کیے گئے'), findsOneWidget);
      },
    );

    testWidgets(
      'HomeQuickHub replaces Quran Hub tile with Prophet Names card',
      (WidgetTester tester) async {
        String? pushedRoute;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              onGenerateRoute: (settings) {
                pushedRoute = settings.name;
                return MaterialPageRoute<void>(
                  builder: (_) => const SizedBox.shrink(),
                );
              },
              home: const Scaffold(
                body: SingleChildScrollView(child: HomeQuickHub()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Quran Hub'), findsNothing);
        expect(find.text('Prophet Names'), findsOneWidget);
        expect(find.text("Asma'un Nabi ﷺ"), findsOneWidget);

        await tester.ensureVisible(find.text('Prophet Names'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Prophet Names'));
        await tester.pumpAndSettle();
        expect(pushedRoute, AppRoutes.asmaUnNabi);
      },
    );

    testWidgets(
      'SacredShareCard.asma formats Asma un-Nabi references in EN & UR',
      (WidgetTester tester) async {
        const sample = AsmaUlHusna(
          number: 1,
          name: 'مُحَمَّدٌ',
          transliteration: 'Muhammad',
          found: '',
          meaning: 'The Praised One',
          desc: 'Desc',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Column(
                  children: [
                    Expanded(
                      child: SacredShareCard.asma(
                        asma: sample,
                        asmaCollection: SacredNameCollection.prophet,
                        translation: 'The Praised One',
                        palette: SettingsPalette.of(context),
                      ),
                    ),
                    Expanded(
                      child: SacredShareCard.asma(
                        asma: sample,
                        asmaCollection: SacredNameCollection.prophet,
                        translation: 'بہت تعریف کیے گئے',
                        translationEditionId: 'ur',
                        urduMode: true,
                        palette: SettingsPalette.of(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("Asma'un Nabi ﷺ 1"), findsOneWidget);
        expect(find.text('اسماء النبی ﷺ ۱'), findsOneWidget);
      },
    );
  });
}
