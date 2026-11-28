import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/dhikr/presentation/screens/dhikr_screen.dart';
import 'package:muslim_hub/features/dhikr/presentation/widgets/adhkar_card_view.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('DhikrScreen reuses clean single-line HubAppBar without subheading', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DhikrScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dhikr & Tasbeeh'), findsOneWidget);
    expect(
      find.text("Count your daily remembrances and stay in Allah's peace"),
      findsNothing,
    );

    final appBar = tester.widget<HubAppBar>(find.byType(HubAppBar));
    expect(appBar.subtitle, isNull);
    expect(appBar.showBackButton, isTrue);

    expect(find.byType(HubSegmentedTabBar), findsOneWidget);
    expect(find.text('Tasbeeh'), findsOneWidget);
    expect(find.text('Morning Azkar'), findsOneWidget);
    expect(find.text('Evening Azkar'), findsOneWidget);

    await tester.tap(find.text('Morning Azkar'));
    await tester.pumpAndSettle();

    expect(find.byType(AdhkarCardView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

