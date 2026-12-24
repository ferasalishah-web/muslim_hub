import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/duas/presentation/screens/duas_hub_screen.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_card.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_category_pills.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MaterialApp(
        home: DuasHubScreen(),
      ),
    );
  }

  testWidgets('DuasHubScreen renders App Bar, Search Bar, Hero, and Category Pills',
      (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(const Duration(milliseconds: 300));

    // App Bar title
    expect(find.text('Duas & Azkar'), findsOneWidget);

    // Search input
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText?.contains('Search duas') == true,
      ),
      findsOneWidget,
    );

    // Hero card
    expect(find.text('Daily Supplication'), findsOneWidget);

    // Category pills
    expect(find.byType(DuaCategoryPills), findsOneWidget);
    expect(find.text('All Duas'), findsOneWidget);

    // Dua cards (scroll if below fold on compact test viewport)
    await tester.scrollUntilVisible(
      find.byType(DuaCard).first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(DuaCard), findsWidgets);

    // Verify AI-bloated badges and redundant chevron icons are cleanly purged
    expect(find.text('1x Recitation'), findsNothing);
    expect(find.text('1x'), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('Searching in DuasHubScreen filters the list and shows clear button',
      (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(const Duration(milliseconds: 300));

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'Sayyid al-Istighfar');
    await tester.pump(const Duration(milliseconds: 300));

    // Daily hero card disappears during search
    expect(find.text('Daily Supplication'), findsNothing);

    // Result card is shown
    expect(find.text('Sayyid al-Istighfar (Chief of Forgiveness)'), findsOneWidget);

    // Clear search
    await tester.enterText(searchField, '');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Daily Supplication'), findsOneWidget);
  });
}

