import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_tasbih_counter.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  const testDua = DuaItem(
    id: 'test_dua_tasbih_1',
    categoryId: 'morning_evening',
    titleEn: 'Morning Dhikr of Tawhid',
    titleUr: 'صبح کا ذکر توحید',
    arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    transliteration: 'La ilaha illallahu wahdahu la sharika lahu',
    englishTranslation:
        'None has the right to be worshipped except Allah alone, with no partner.',
    urduTranslation: 'اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔',
    recommendedCount: 3,
    reference: 'Sahih al-Bukhari: 6403',
    virtueEn: 'Whoever recites this gets abundant rewards and forgiveness.',
    virtueUr: 'جو شخص اسے پڑھے گا اسے کثرت سے ثواب اور مغفرت حاصل ہوگی۔',
  );

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MaterialApp(
        home: DuaDetailScreen(dua: testDua),
      ),
    );
  }

  testWidgets('DuaDetailScreen displays Arabic, Translations & Virtues without Tap to Count',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Check title and reference
    expect(find.text('Morning Dhikr of Tawhid'), findsWidgets);
    expect(find.textContaining('Sahih al-Bukhari: 6403'), findsWidgets);

    // Check Arabic calligraphy is present
    expect(
      find.text('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ'),
      findsOneWidget,
    );

    // Check English & Urdu translations
    expect(
      find.text(
          'None has the right to be worshipped except Allah alone, with no partner.'),
      findsOneWidget,
    );
    expect(
      find.text('اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔'),
      findsOneWidget,
    );

    // Check Virtues card
    expect(find.text('Virtues & Significance'), findsOneWidget);
    expect(
      find.text('Whoever recites this gets abundant rewards and forgiveness.'),
      findsOneWidget,
    );

    // Tap to Count is removed from DuaDetailScreen
    expect(find.byType(DuaTasbihCounter), findsNothing);
    expect(find.text('Tap to Count'), findsNothing);
  });

  testWidgets('Tapping DuaTasbihCounter increments count and triggers goal completion state',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DuaTasbihCounter(
              duaId: 'test_dua_tasbih_1',
              targetCount: 3,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap 1
    final tapTarget = find.text('Tap to Count');
    await tester.tap(tapTarget);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    // Tap 2
    await tester.tap(tapTarget);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    // Tap 3 (Goal = 3)
    await tester.tap(tapTarget);
    await tester.pumpAndSettle();

    // Goal Completed state
    expect(find.text('Goal Completed'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });
}
