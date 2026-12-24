import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/static_data/namaz_prayers_data.dart';
import 'package:muslim_hub/data/raw/namaz_prayers_raw.dart';
import 'package:muslim_hub/data/raw/wudu_steps_raw.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/duas/presentation/screens/namaz_guide_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/wudu_screen.dart';

void main() {
  setUpAll(() {
    initializeNamazPrayers(namazPrayersJson);
    initializeWuduSteps(wuduStepsJson);
  });

  testWidgets('shows exact headings and locale-specific meanings', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const NamazGuideScreen()));

    expect(find.text('1- Takbeer'), findsOneWidget);
    expect(find.text('2- Sana'), findsOneWidget);
    expect(find.text('Allah is the Greatest.'), findsOneWidget);
    expect(find.text('Allahu Akbar'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('wudu_guide_tile')),
        matching: find.byIcon(CupertinoIcons.drop_fill),
      ),
      findsNothing,
    );

    final arabic = tester.widget<Text>(find.text('اللهُ أَكْبَرْ').first);
    expect(arabic.style?.fontSize, 30);
    expect(arabic.textDirection, TextDirection.rtl);
    expect(arabic.textAlign, TextAlign.right);

    await tester.scrollUntilVisible(
      find.text("3- Ta'awwuz"),
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('daily_salah_list')),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text("3- Ta'awwuz"), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      _testApp(const NamazGuideScreen(), locale: const Locale('ur')),
    );
    await tester.pumpAndSettle();

    expect(find.text('۱- تکبیر'), findsOneWidget);
    expect(find.text('اللہ سب سے بڑا ہے'), findsOneWidget);
    expect(find.text('Allah is the Greatest.'), findsNothing);
  });

  testWidgets('shows Wudu steps inline with direct larger Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const WuduScreen()));

    expect(find.text('1- Intention (Niyyah)'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    final arabic = tester.widget<Text>(find.text('بِسْمِ اللَّهِ'));
    expect(arabic.style?.fontSize, 22);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      _testApp(const WuduScreen(), locale: const Locale('ur')),
    );
    await tester.pumpAndSettle();

    expect(find.text('۱- نیت'), findsOneWidget);
    expect(
      find.text('دل میں نماز کے لیے وضو کرنے کی نیت کریں'),
      findsOneWidget,
    );
    expect(
      find.text('Make intention in your heart to perform Wudu for prayer'),
      findsNothing,
    );
  });

  testWidgets('switches to Funeral (Janazah), Wudu & Purity, and Eid tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const NamazGuideScreen()));

    await tester.tap(find.text('Funeral (Janazah)'));
    await tester.pumpAndSettle();

    expect(find.text('Fard Kifayah · 4 Takbeers'), findsOneWidget);
    expect(find.text('1- Niyyah & 1st Takbeer (Sana)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Boy'),
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('janazah_list')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(find.text('Boy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boy'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('make him a forerunner for us'),
      findsOneWidget,
    );

    await tester.tap(find.text('Girl'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('make her a forerunner for us'),
      findsOneWidget,
    );

    await tester.tap(find.text('Eid & Special'));
    await tester.pumpAndSettle();
    expect(
      find.text('1- Eid-ul-Fitr & Eid-ul-Adha (6 Extra Takbeers)'),
      findsOneWidget,
    );
  });

  testWidgets('display settings sheet toggles transliteration', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const NamazGuideScreen()));

    expect(find.text('Allahu Akbar'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('namaz_guide_display_settings')));
    await tester.pumpAndSettle();

    expect(find.text('Reading Display'), findsOneWidget);
    await tester.tap(find.text('Show Transliteration'));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('Reading Display'))).pop();
    await tester.pumpAndSettle();

    expect(find.text('Allahu Akbar'), findsOneWidget);
  });
}

Widget _testApp(Widget home, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
      routes: {AppRoutes.wuduProcedure: (_) => const WuduScreen()},
    );
