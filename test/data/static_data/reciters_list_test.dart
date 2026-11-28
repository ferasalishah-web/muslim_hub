import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';

void main() {
  group('SurahReciter Tests', () {
    test('contains Abdul Wali Al-Arkani with valid metadata and MP3Quran CDN URLs', () {
      final arkani = SurahReciter.abdulwaliarkani;
      expect(arkani.name, 'Abdul Wali Al-Arkani');
      expect(arkani.arabicName, 'عبد الولي الأركاني');
      expect(arkani.image, startsWith('https://'));
      expect(
        arkani.getSurahLink(1),
        'https://cdn.mp3quran.net/audio/abdulwali-arkani/r1/001.mp3',
      );
      expect(
        arkani.getSurahLink(114),
        'https://cdn.mp3quran.net/audio/abdulwali-arkani/r1/114.mp3',
      );
    });

    test('verifies all SurahReciters have non-empty Arabic names and valid URLs', () {
      for (final reciter in SurahReciter.values) {
        expect(reciter.name.isNotEmpty, isTrue);
        expect(reciter.arabicName.isNotEmpty, isTrue);
        expect(reciter.image.startsWith('https://'), isTrue);

        final linkSurah1 = reciter.getSurahLink(1);
        final linkSurah114 = reciter.getSurahLink(114);

        expect(linkSurah1.startsWith('https://'), isTrue);
        expect(linkSurah1.endsWith('.mp3'), isTrue);
        expect(linkSurah114.startsWith('https://'), isTrue);
        expect(linkSurah114.endsWith('.mp3'), isTrue);
      }
    });

    test('verifies MP3Quran reciters use 3-digit zero-padding', () {
      expect(
        SurahReciter.saadalghamdi.getSurahLink(2),
        'https://cdn.mp3quran.net/audio/saad-ghamdi/r1/002.mp3',
      );
      expect(
        SurahReciter.minshawi.getSurahLink(18),
        'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/018.mp3',
      );
      expect(
        SurahReciter.raadalkurdi.getSurahLink(55),
        'https://cdn.mp3quran.net/audio/raad-kurdi/r1/055.mp3',
      );
      expect(
        SurahReciter.nasserqatami.getSurahLink(112),
        'https://cdn.mp3quran.net/audio/nasser-qatami/r1/112.mp3',
      );
      expect(
        SurahReciter.mahermuaiqly.getSurahLink(36),
        'https://server12.mp3quran.net/maher/036.mp3',
      );
    });
  });

  group('Reciter Exact Ayah-by-Ayah Playback & Authentic Voice Tests', () {
    test('verifies all reciters produce their OWN authentic audio with no mismatch', () {
      const globalAyahNumber = 22;
      const surahNumber = 2;
      const ayahInSurah = 15;

      for (final reciter in Reciter.values) {
        final url = reciter.getAyahLink(
          globalAyahNumber,
          surahNumber: surahNumber,
          ayahInSurah: ayahInSurah,
        );

        // Every reciter must link to their own authentic voice endpoint:
        switch (reciter) {
          case Reciter.saadalghamdi:
            expect(url, 'https://everyayah.com/data/Ghamadi_40kbps/002015.mp3');
            break;
          case Reciter.nasserqatami:
            expect(url, 'https://everyayah.com/data/Nasser_Alqatami_128kbps/002015.mp3');
            break;
          case Reciter.yasseraldousary:
            expect(url, 'https://everyayah.com/data/Yasser_Ad-Dussary_128kbps/002015.mp3');
            break;
          case Reciter.minshawi:
            expect(url, 'https://cdn.islamic.network/quran/audio/128/ar.minshawi/22.mp3');
            break;
          case Reciter.mahermuaiqly:
            expect(url, 'https://cdn.islamic.network/quran/audio/64/ar.mahermuaiqly/22.mp3');
            break;
          default:
            expect(
              url,
              'https://cdn.islamic.network/quran/audio/${reciter.bitrate}/${reciter.identifier}/22.mp3',
            );
            break;
        }
      }
    });

    test('resolves surah and ayah automatically when optional params omitted', () {
      expect(
        Reciter.saadalghamdi.getAyahLink(22),
        'https://everyayah.com/data/Ghamadi_40kbps/002015.mp3',
      );
      expect(
        Reciter.nasserqatami.getAyahLink(22),
        'https://everyayah.com/data/Nasser_Alqatami_128kbps/002015.mp3',
      );
      expect(
        Reciter.minshawi.getAyahLink(22),
        'https://cdn.islamic.network/quran/audio/128/ar.minshawi/22.mp3',
      );
    });

    test('verifies Reciter list is strictly sorted A-Z by English name', () {
      final names = Reciter.values.map((r) => r.englishName.toLowerCase()).toList();
      final sortedNames = [...names]..sort();
      expect(names, equals(sortedNames));
    });
  });
}
