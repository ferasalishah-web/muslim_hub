import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/features/sacred_share_studio/domain/sacred_share_text_builder.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';

void main() {
  test('builds heartfelt English and Urdu share messages with Play Store link', () {
    final enAyah = buildAyahPictureShareText();
    expect(enAyah, contains('Created with Muslim Hub:'));
    expect(enAyah, contains(playStoreUri.toString()));
    expect(enAyah.contains(' - '), isFalse);

    final urAyah = buildAyahPictureShareText(isUrdu: true);
    expect(urAyah, contains('مسلم ہب ایپ سے تیار کردہ:'));
    expect(urAyah, contains(playStoreUri.toString()));

    final enProphet = buildAyahPictureShareText(
      isAsma: true,
      isProphetNames: true,
    );
    expect(enProphet, contains('Prophet Muhammad ﷺ'));
    expect(enProphet, contains(playStoreUri.toString()));
  });
}
