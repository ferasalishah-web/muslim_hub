import 'package:flutter/material.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/l10n/app_localizations_en.dart';
import 'package:muslim_hub/l10n/app_localizations_ur.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get loc {
    final localization = AppLocalizations.of(this);
    if (localization != null) return localization;

    return Localizations.localeOf(this).languageCode == 'ur'
        ? AppLocalizationsUr()
        : AppLocalizationsEn();
  }
}

extension SixteenLineLocalizationExt on AppLocalizations {
  bool get _isUr => localeName == 'ur';

  String get sixteenLineCredit => _isUr
      ? 'قرآنی متن اور خط: قرآن ڈبلیو بی ڈبلیو، لے آؤٹ: کیو یو ایل بذریعہ ترتیل'
      : 'Quran text and font: IndoPak v5.4 by QuranWBW, used with their permission. Layout: QUL by Tarteel.';

  String get sixteenLineGoTo => _isUr ? 'مقام منتخب کریں' : 'Go to';

  String sixteenLineGoToPageNumber(Object page) =>
      _isUr ? 'صفحہ $page پر جائیں' : 'Go to page $page';

  String get sixteenLineJuzNisf => _isUr ? 'آدھا (نصف)' : 'Half';

  String get sixteenLineJuzRub => _isUr ? 'پاؤ (ربع)' : 'Quarter';

  String get sixteenLineJuzSalasa => _isUr ? 'پونا (ثلاثہ)' : 'Third Quarter';

  String get sixteenLineJuzStart => _isUr ? 'شروع' : 'Start';

  String sixteenLineNoMatch(Object query) =>
      _isUr ? '”$query“ کے لیے کچھ نہیں ملا' : 'Nothing found for “$query”';

  String sixteenLinePageNumber(Object page) =>
      _isUr ? 'ورق $page' : 'Page $page';

  String get sixteenLineQuran => _isUr ? '۱۶ سطری قرآن' : '16 Line Quran';

  String get sixteenLineQuranSubtitle =>
      _isUr ? '۱۶ سطری تجویدی قرآن پڑھیں' : 'Read 16 Line Tajweedi Quran';

  String get sixteenLineSearchHint =>
      _isUr ? 'سورۃ، پارہ یا صفحہ نمبر تلاش کریں' : 'Surah, juz or page number';

  String get legalRetry => _isUr ? 'دوبارہ کوشش کریں' : 'Retry';
}
