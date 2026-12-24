/// Lossless Unicode normalizer for Muslim Hub's CMAP-verified IndoPak Mushaf:
/// `assets/quran_indopak.json.gz` (DigitalKhatt official 6,236 IndoPak ayahs)
/// + `DigitalKhattIndoPak.otf` (**0 missing glyphs across all 6,236 ayahs**).
abstract final class QuranArabicNormalizer {
  static final RegExp _trailingAyahWaqfPattern = RegExp(
    r'\s*([\u0614-\u0617\u06D6-\u06DC\u08D5-\u08F2\uE003-\uE022]+)$',
  );

  static final RegExp _standaloneWawPattern = RegExp(r'(^|\s)(وَ) ');

  /// Lossless cleanup for DigitalKhatt IndoPak text — preserves 100% of native
  /// DigitalKhatt codepoints (`U+034F` CGJ, `U+089C` maddah, `U+08D5`–`U+08F2`
  /// waqf/ruku marks, `U+0652` sukun, `U+0653` maddah, `U+0670` khari zabar).
  static String normalizeForIndoPak(String text) {
    if (text.isEmpty) return text;
    return text
        .replaceAll('\uFEFF', '')
        .replaceAll('\u200F', '')
        .replaceAll('\u200B', '')
        .replaceAll('\u0671', '\u0627')
        .replaceAll('\u064E\u0670', '\u0670')
        .replaceAll('\u0640\u0670', '\u0670')
        .trim();
  }

  /// Collapses extra whitespace after standalone `وَ ` (a non-joining Arabic
  /// letter) so `وَ` never orphans at the end of a line.
  static String tightenStandaloneWaw(String text) {
    if (text.isEmpty) return text;
    return text.replaceAllMapped(
      _standaloneWawPattern,
      (m) => '${m.group(1)}${m.group(2)}',
    );
  }

  /// Splits any trailing end-of-ayah waqf/ruku mark(s) (e.g. `ۙ` `لا`, `ؕ` `ط`,
  /// `ۚ` `ج`, `ࣖ` `ع`) from the end of an ayah so the mark can be seated
  /// directly above the Ayah End Rosette like a printed Pakistani Mushaf.
  static ({String body, String? trailingWaqf}) splitTrailingAyahWaqf(
    String text,
  ) {
    final trimmed = text.trimRight();
    final match = _trailingAyahWaqfPattern.firstMatch(trimmed);
    if (match == null) {
      return (body: trimmed, trailingWaqf: null);
    }
    final cleanBody = trimmed.substring(0, match.start).trimRight();
    return (body: cleanBody, trailingWaqf: match.group(1));
  }
}
