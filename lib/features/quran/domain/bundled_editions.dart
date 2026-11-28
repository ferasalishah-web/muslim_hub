import 'package:muslim_hub/data/models/quran_edition.dart';

final List<QuranEdition> bundledPopularEditions = [
  QuranEdition(
    identifier: 'en.asad',
    name: 'Muhammad Asad',
    englishName: 'Muhammad Asad',
    format: 'text',
    type: 'translation',
    language: 'en',
  ),
  QuranEdition(
    identifier: 'en.sahih',
    name: 'Saheeh International',
    englishName: 'Saheeh International',
    format: 'text',
    type: 'translation',
    language: 'en',
  ),
  QuranEdition(
    identifier: 'ur.jalandhry',
    name: 'فتح محمد جالندھری',
    englishName: 'Fateh Muhammad Jalandhry',
    format: 'text',
    type: 'translation',
    language: 'ur',
  ),
  QuranEdition(
    identifier: 'ur.junagarhi',
    name: 'محمد جوناگڑھی',
    englishName: 'Muhammad Junagarhi',
    format: 'text',
    type: 'translation',
    language: 'ur',
  ),
  QuranEdition(
    identifier: 'ur.maududi',
    name: 'ابوالاعلی مودودی',
    englishName: 'Abul Aala Maududi',
    format: 'text',
    type: 'translation',
    language: 'ur',
  ),
  QuranEdition(
    identifier: 'en.pickthall',
    name: 'Pickthall',
    englishName: 'Pickthall',
    format: 'text',
    type: 'translation',
    language: 'en',
  ),
  QuranEdition(
    identifier: 'en.yusufali',
    name: 'Abdullah Yusuf Ali',
    englishName: 'Abdullah Yusuf Ali',
    format: 'text',
    type: 'translation',
    language: 'en',
  ),
  QuranEdition(
    identifier: 'en.transliteration',
    name: 'English Transliteration',
    englishName: 'English Transliteration',
    format: 'text',
    type: 'transliteration',
    language: 'en',
  ),
];

String resolveEditionDisplayName(
  String editionId, {
  required bool isUrdu,
  List<QuranEdition>? loadedEditions,
}) {
  if (loadedEditions != null && loadedEditions.isNotEmpty) {
    final match = loadedEditions
        .where((e) => e.identifier == editionId)
        .firstOrNull;
    if (match != null) {
      return isUrdu ? match.name : match.englishName;
    }
  }
  final bundled = bundledPopularEditions
      .where((e) => e.identifier == editionId)
      .firstOrNull;
  if (bundled != null) {
    return isUrdu ? bundled.name : bundled.englishName;
  }
  return editionId;
}

