import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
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

  Widget createWidgetUnderTest({Locale locale = const Locale('en')}) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DuaDetailScreen(dua: testDua),
      ),
    );
  }

  testWidgets('DuaDetailScreen enforces pure English in EN mode and pure Urdu in UR mode',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // 1. English Mode: shows English title/translation/virtues and hides Urdu
    await tester.pumpWidget(createWidgetUnderTest(locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Morning Dhikr of Tawhid'), findsWidgets);
    expect(find.text('صبح کا ذکر توحید'), findsNothing);
    expect(find.textContaining('Sahih al-Bukhari: 6403'), findsWidgets);

    expect(
      find.text('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ'),
      findsOneWidget,
    );

    expect(
      find.text(
          'None has the right to be worshipped except Allah alone, with no partner.'),
      findsOneWidget,
    );
    expect(
      find.text('اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔'),
      findsNothing,
    );

    expect(find.text('Virtues & Significance'), findsOneWidget);
    expect(
      find.text('Whoever recites this gets abundant rewards and forgiveness.'),
      findsOneWidget,
    );
    expect(
      find.text('جو شخص اسے پڑھے گا اسے کثرت سے ثواب اور مغفرت حاصل ہوگی۔'),
      findsNothing,
    );

    expect(find.byType(DuaTasbihCounter), findsNothing);
    expect(find.text('Tap to Count'), findsNothing);

    // 2. Urdu Mode: shows Urdu title/translation/virtues and hides English
    await tester.pumpWidget(createWidgetUnderTest(locale: const Locale('ur')));
    await tester.pumpAndSettle();

    expect(find.text('صبح کا ذکر توحید'), findsWidgets);
    expect(find.text('Morning Dhikr of Tawhid'), findsNothing);
    expect(
      find.text('اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔'),
      findsOneWidget,
    );
    expect(
      find.text(
          'None has the right to be worshipped except Allah alone, with no partner.'),
      findsNothing,
    );
    expect(find.text('فضیلت و فوائد'), findsOneWidget);
    expect(
      find.text('جو شخص اسے پڑھے گا اسے کثرت سے ثواب اور مغفرت حاصل ہوگی۔'),
      findsOneWidget,
    );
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
