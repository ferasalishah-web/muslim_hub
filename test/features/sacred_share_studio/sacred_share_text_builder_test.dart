import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:muslim_hub/features/sacred_share_studio/domain/sacred_share_text_builder.dart';

void main() {
  test('includes the Muslim Hub description and canonical installation link', () {
    final text = buildAyahPictureShareText();

    expect(
      text,
      contains(
        'Shared From Muslim Hub - Islamic App For Muslims.',
      ),
    );
    expect(text, contains('You Can Also Install The App:'));
    expect(text, contains(playStoreUri.toString()));
  });
}
