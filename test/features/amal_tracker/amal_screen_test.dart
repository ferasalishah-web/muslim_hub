import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/screens/amal_screen.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/amal_day_selector.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/amal_score_ring.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_insights_view.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_segmented_header.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('AmalScreen renders Daily tracker and toggles into Weekly Insights', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AmalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Verify Daily components exist initially
    expect(find.byType(AmalSegmentedHeader), findsOneWidget);
    expect(find.byType(AmalDaySelector), findsOneWidget);
    expect(find.byType(AmalScoreRing), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);

    // 2. Tap on Weekly tab
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();

    // 3. Verify Insights view is rendered and DaySelector is hidden
    expect(find.byType(AmalInsightsView), findsOneWidget);
    expect(find.byType(AmalDaySelector), findsNothing);
  });

  testWidgets('AmalScreen GridViews declare EdgeInsets.zero to avoid phantom dead space', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(412, 915),
              padding: EdgeInsets.only(top: 24, bottom: 48),
            ),
            child: AmalScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Qadha Umri (Missed Prayers)'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final grids = tester.widgetList<GridView>(find.byType(GridView));
    expect(grids, isNotEmpty);
    for (final grid in grids) {
      expect(grid.padding, EdgeInsets.zero);
    }
    expect(find.byIcon(Icons.edit_outlined), findsWidgets);
    expect(
      find.text('Tap any prayer below to enter missed prayers (Qadha) to track.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('AmalScreen switches between Monthly and Yearly insights cleanly', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AmalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.byType(AmalInsightsView), findsOneWidget);
    expect(find.text('Monthly Prayers Breakdown'), findsOneWidget);

    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    expect(find.byType(AmalInsightsView), findsOneWidget);
    expect(find.text('Yearly Prayer Habits'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

