import 'package:flutter/widgets.dart';

/// Shared, consistent brand naming for the 16-Line Indo-Pak Mushaf
/// across Home, Quran Hub, Bookmarks, and the standalone reader index.
abstract final class HafiziQuranLabels {
  static String title(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ur'
          ? 'حفظی قرآن'
          : 'Hafizi Quran';

  static String subtitle(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ur'
          ? '۱۶ سطری انڈو پاک مصحف'
          : '16-Line Indo-Pak Mushaf';

  static String shortSubtitle(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ur'
          ? '۱۶ سطری مصحف'
          : '16-Line Mushaf';

  static String bookmarksSectionTitle(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ur'
          ? 'حفظی قرآن کی نشانیاں'
          : 'Hafizi Quran Bookmarks';
}

