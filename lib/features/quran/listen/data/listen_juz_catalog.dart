import 'package:flutter/foundation.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';

/// Audio metadata for each of the 30 Juz so users can listen to any Juz
/// seamlessly across its constituent Surahs.
@immutable
class ListenJuzInfo {
  const ListenJuzInfo({
    required this.number,
    required this.nameEn,
    required this.startSurah,
    required this.endSurah,
  });

  final int number;
  final String nameEn;
  final int startSurah;
  final int endSurah;

  String get nameUr => JuzNamesProvider.getUrduName(number);

  List<int> get surahNumbers => [
    for (var s = startSurah; s <= endSurah; s++) s,
  ];
}

const List<ListenJuzInfo> kListenJuzCatalog = <ListenJuzInfo>[
  ListenJuzInfo(number: 1, nameEn: 'Alif Lam Meem', startSurah: 1, endSurah: 2),
  ListenJuzInfo(number: 2, nameEn: 'Sayaqool', startSurah: 2, endSurah: 2),
  ListenJuzInfo(number: 3, nameEn: 'Tilkal Rusul', startSurah: 2, endSurah: 3),
  ListenJuzInfo(number: 4, nameEn: 'Lan Tanaloo', startSurah: 3, endSurah: 4),
  ListenJuzInfo(number: 5, nameEn: 'Wal Mohsanat', startSurah: 4, endSurah: 4),
  ListenJuzInfo(number: 6, nameEn: 'La Yuhibbullah', startSurah: 4, endSurah: 5),
  ListenJuzInfo(number: 7, nameEn: 'Wa Iza Samiu', startSurah: 5, endSurah: 6),
  ListenJuzInfo(number: 8, nameEn: 'Wa Lau Annana', startSurah: 6, endSurah: 7),
  ListenJuzInfo(number: 9, nameEn: 'Qalal Malao', startSurah: 7, endSurah: 8),
  ListenJuzInfo(number: 10, nameEn: 'Wa A\'lamu', startSurah: 8, endSurah: 9),
  ListenJuzInfo(number: 11, nameEn: 'Yatazeroon', startSurah: 9, endSurah: 11),
  ListenJuzInfo(number: 12, nameEn: 'Wa Mamin Da\'abat', startSurah: 11, endSurah: 12),
  ListenJuzInfo(number: 13, nameEn: 'Wa Ma Ubrioo', startSurah: 12, endSurah: 14),
  ListenJuzInfo(number: 14, nameEn: 'Rubama', startSurah: 15, endSurah: 16),
  ListenJuzInfo(number: 15, nameEn: 'Subhanallazi', startSurah: 17, endSurah: 18),
  ListenJuzInfo(number: 16, nameEn: 'Qal Alam', startSurah: 18, endSurah: 20),
  ListenJuzInfo(number: 17, nameEn: 'Aqtarabo', startSurah: 21, endSurah: 22),
  ListenJuzInfo(number: 18, nameEn: 'Qadd Aflaha', startSurah: 23, endSurah: 25),
  ListenJuzInfo(number: 19, nameEn: 'Wa Qalallazina', startSurah: 25, endSurah: 27),
  ListenJuzInfo(number: 20, nameEn: 'A\'man Khalaq', startSurah: 27, endSurah: 29),
  ListenJuzInfo(number: 21, nameEn: 'Utlu Ma Oohi', startSurah: 29, endSurah: 33),
  ListenJuzInfo(number: 22, nameEn: 'Wa Manyaqnut', startSurah: 33, endSurah: 36),
  ListenJuzInfo(number: 23, nameEn: 'Wa Mali', startSurah: 36, endSurah: 39),
  ListenJuzInfo(number: 24, nameEn: 'Faman Azlam', startSurah: 39, endSurah: 41),
  ListenJuzInfo(number: 25, nameEn: 'Elahe Yuruddo', startSurah: 41, endSurah: 45),
  ListenJuzInfo(number: 26, nameEn: 'Ha\'a Meem', startSurah: 46, endSurah: 51),
  ListenJuzInfo(number: 27, nameEn: 'Qala Fama Khatbukum', startSurah: 51, endSurah: 57),
  ListenJuzInfo(number: 28, nameEn: 'Qadd Sami Allah', startSurah: 58, endSurah: 66),
  ListenJuzInfo(number: 29, nameEn: 'Tabarakallazi', startSurah: 67, endSurah: 77),
  ListenJuzInfo(number: 30, nameEn: 'Amma Yatasa\'aloon', startSurah: 78, endSurah: 114),
];

