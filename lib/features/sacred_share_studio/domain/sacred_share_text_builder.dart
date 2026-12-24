import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';

/// Builds a warm, heartfelt, humanized share caption (zero dashes, exact EN/UR
/// localization) accompanied by the official Muslim Hub Play Store link.
String buildAyahPictureShareText({
  bool isUrdu = false,
  bool isAsma = false,
  bool isProphetNames = false,
}) {
  if (isUrdu) {
    if (isAsma && isProphetNames) {
      return 'نبی کریم ﷺ کے مبارک اسماء میں سے ایک خوبصورت یاددہانی۔ '
          'دعا ہے کہ اللہ تعالیٰ آپ کے دل کو سکون اور درود و سلام کی برکت عطا فرمائے۔\n\n'
          'مسلم ہب ایپ سے تیار کردہ:\n'
          '$playStoreUri';
    }
    if (isAsma) {
      return 'اللہ تعالیٰ کے پیارے اسماء الحسنیٰ میں سے ایک خوبصورت یاددہانی۔ '
          'دعا ہے کہ اللہ آپ کے دن کو رحمت، آسانی اور برکت سے بھر دے۔\n\n'
          'مسلم ہب ایپ سے تیار کردہ:\n'
          '$playStoreUri';
    }
    return 'قرآنِ مجید کی ایک خوبصورت آیت جو آج دل کو چھو گئی۔ '
        'دعا ہے کہ اللہ تعالیٰ آپ کے دن کو نور، سکون اور برکت سے بھر دے۔\n\n'
        'مسلم ہب ایپ سے تیار کردہ:\n'
        '$playStoreUri';
  }

  if (isAsma && isProphetNames) {
    return 'A blessed reflection from the beautiful names of Prophet Muhammad ﷺ. '
        'May Allah fill your heart with peace, love, and endless barakah.\n\n'
        'Created with Muslim Hub:\n'
        '$playStoreUri';
  }
  if (isAsma) {
    return 'Sharing a peaceful reflection from the beautiful names of Allah. '
        'May He fill your day with mercy, ease, and barakah.\n\n'
        'Created with Muslim Hub:\n'
        '$playStoreUri';
  }
  return 'A peaceful reminder from the Holy Qur\'an that touched my heart today. '
      'May Allah fill your day with light, ease, and barakah.\n\n'
      'Created with Muslim Hub:\n'
      '$playStoreUri';
}
