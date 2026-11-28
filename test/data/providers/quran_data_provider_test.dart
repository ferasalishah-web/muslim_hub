import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';

void main() {
  test('parseGzippedQuranData successfully decodes quran.json.gz', () async {
    final file = File('assets/quran.json.gz');
    expect(file.existsSync(), isTrue);
    final bytes = await file.readAsBytes();
    final quranData = parseGzippedQuranData(bytes);

    expect(quranData.surah, isNotEmpty);
    expect(quranData.surah.length, 114);
    expect(quranData.surah.first.englishName, 'Al-Faatiha');
  });
}
