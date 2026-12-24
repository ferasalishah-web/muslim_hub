import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/domain/quran_arabic_normalizer.dart';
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

  test('QuranArabicNormalizer preserves DigitalKhatt IndoPak marks and strips control chars', () {
    const rawTitle = '\uFEFFسُورَةُ ٱلرَّحْمَٰنِ\u200F';
    final cleanTitle = QuranArabicNormalizer.normalizeForIndoPak(rawTitle);
    expect(cleanTitle.contains('\uFEFF'), isFalse);
    expect(cleanTitle.contains('\u200F'), isFalse);
    expect(cleanTitle.contains('\u0671'), isFalse);
    expect(cleanTitle.contains('\u064E\u0670'), isFalse);
    expect(cleanTitle, 'سُورَةُ الرَّحْمٰنِ');

    // Authentic DigitalKhatt IndoPak 2:4 preserves CGJ (\u034F), sukun (\u0652),
    // maddah (\u0653), khari zabar (\u0670), and waqf (\u0615) losslessly.
    const dkBaqarah4 =
        'وَالَّذِيْنَ يُو\u034Fٔ\u034Fْمِنُوْنَ بِمَا\u034Fٓ اُنْزِلَ اِلَيْكَ وَمَا\u034Fٓ اُنْزِلَ مِنْ قَبْلِكَۚ وَبِالْاٰخِرَةِ هُمْ يُوْقِنُوْنَؕ';
    final clean4 = QuranArabicNormalizer.normalizeForIndoPak(dkBaqarah4);
    expect(clean4, dkBaqarah4);

    // Trailing ayah-end waqf/ruku marks split cleanly for crown placement above rosette.
    final splitLa = QuranArabicNormalizer.splitTrailingAyahWaqf(
      'هُدًي لِّلْمُتَّقِيْنَۙ',
    );
    expect(splitLa.body, 'هُدًي لِّلْمُتَّقِيْنَ');
    expect(splitLa.trailingWaqf, 'ۙ');

    final splitRuku = QuranArabicNormalizer.splitTrailingAyahWaqf(
      'وَلَا الضَّا࢜لِّيْنَࣖ',
    );
    expect(splitRuku.body, 'وَلَا الضَّا࢜لِّيْنَ');
    expect(splitRuku.trailingWaqf, 'ࣖ');

    // Standalone "وَ " tightens cleanly without wide gap.
    expect(
      QuranArabicNormalizer.tightenStandaloneWaw('بِالْغَيْبِ وَ يُقِيْمُوْنَ'),
      'بِالْغَيْبِ وَيُقِيْمُوْنَ',
    );
  });

  testWidgets('SurahOrnateHeader centers all elements horizontally and normalizes Arabic', (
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

    // Verify normalized Arabic title, Title-Case metadata, Play Audio CTA, and normalized Bismillah
    expect(find.text('سُورَةُ الْبَقَرَةِ'), findsOneWidget);
    expect(find.text('Al-Baqarah'), findsOneWidget);
    expect(find.text('The Cow'), findsOneWidget);
    expect(find.text('Surah 2 · Madani · 286 Ayahs'), findsOneWidget);
    expect(find.text('Play Audio'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيمِ'), findsOneWidget);

    // Verify horizontal centering (~195px on 390px screen)
    final titleCenter = tester.getCenter(find.text('Al-Baqarah'));
    final arabicCenter = tester.getCenter(find.text('سُورَةُ الْبَقَرَةِ'));
    final buttonCenter = tester.getCenter(find.byType(HubTouchFeedback));
    final bismillahCenter = tester.getCenter(
      find.text('بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيمِ'),
    );

    expect((titleCenter.dx - 195.0).abs(), lessThan(3.0));
    expect((arabicCenter.dx - 195.0).abs(), lessThan(3.0));
    expect((buttonCenter.dx - 195.0).abs(), lessThan(3.0));
    expect((bismillahCenter.dx - 195.0).abs(), lessThan(3.0));
  });
}
