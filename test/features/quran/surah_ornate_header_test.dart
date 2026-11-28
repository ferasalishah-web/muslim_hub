import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/surah_ornate_header.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';

void main() {
  const testInfo = SurahInfo(
    number: 2,
    name: 'سُورَةُ ٱلْبَقَرَةِ',
    englishName: 'Al-Baqarah',
    englishNameTranslation: 'The Cow',
    numberOfAyahs: 286,
    revelationType: 'Medinan',
  );

  testWidgets('SurahOrnateHeader centers all elements horizontally in the card', (
    tester,
  ) async {
    const screenWidth = 390.0;
    tester.view.physicalSize = const Size(screenWidth, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SurahOrnateHeader(
              info: testInfo,
              onPlay: () {},
              isPlaying: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Surah title and button are displayed
    expect(find.text('سُورَةُ ٱلْبَقَرَةِ'), findsOneWidget);
    expect(find.text('SURAH 2 • MADANI'), findsOneWidget);
    expect(find.text('Recite Surah'), findsOneWidget);
    expect(find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'), findsOneWidget);

    // Verify horizontal centering:
    // Screen width = 390. The center of 390 is 195.
    // Each centered element's center offset X must be approximately 195 (within 2px).
    final titleCenter = tester.getCenter(find.text('سُورَةُ ٱلْبَقَرَةِ'));
    final chipCenter = tester.getCenter(find.text('SURAH 2 • MADANI'));
    final buttonCenter = tester.getCenter(find.byType(HubTouchFeedback));
    final bismillahCenter = tester.getCenter(find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'));

    expect((titleCenter.dx - 195.0).abs(), lessThan(3.0),
        reason: 'Surah title should be horizontally centered at ~195, was ${titleCenter.dx}');
    expect((chipCenter.dx - 195.0).abs(), lessThan(3.0),
        reason: 'Chip should be horizontally centered at ~195, was ${chipCenter.dx}');
    expect((buttonCenter.dx - 195.0).abs(), lessThan(3.0),
        reason: 'Button should be horizontally centered at ~195, was ${buttonCenter.dx}');
    expect((bismillahCenter.dx - 195.0).abs(), lessThan(3.0),
        reason: 'Bismillah should be horizontally centered at ~195, was ${bismillahCenter.dx}');
  });
}
