import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// A place to open the 16-line Mushaf reader at: a page and optional line.
@immutable
class HafiziPagePosition {
  const HafiziPagePosition(this.page, [this.line]);

  final int page;
  final int? line;

  @override
  bool operator ==(Object other) =>
      other is HafiziPagePosition && other.page == page && other.line == line;

  @override
  int get hashCode => Object.hash(page, line);

  @override
  String toString() => 'HafiziPagePosition($page, $line)';
}

/// The four quarters of a juz: start, rub' (1/4), nisf (1/2), and thalatha (3/4).
enum JuzQuarter { start, rub, nisf, thalatha }

/// Page metadata and indexing for the authentic 548-page 16-line Indo-Pak Mushaf.
class HafiziQuranData {
  const HafiziQuranData({
    required this.surahStartPages,
    required this.juzStartPages,
    required this.juzQuarters,
  });

  /// Canonical instance with pre-calculated 16-line Mushaf page boundaries.
  static final instance = HafiziQuranData(
    surahStartPages: _surahStarts,
    juzStartPages: _juzStarts,
    juzQuarters: _quarters.map((p) => HafiziPagePosition(p)).toList(growable: false),
  );

  /// First page of surah n is `surahStartPages[n - 1]`.
  final List<int> surahStartPages;

  /// First page of juz n is `juzStartPages[n - 1]`.
  final List<int> juzStartPages;

  /// Where each quarter of each juz begins: juz n's quarters are
  /// `juzQuarters[(n - 1) * 4]` onwards, in [JuzQuarter] order.
  final List<HafiziPagePosition> juzQuarters;

  /// Total printed reading pages in the 16-line Hafizi Mushaf (Pages 1 to 548).
  int get pageCount => 548;

  HafiziPagePosition juzQuarter(int juz, JuzQuarter quarter) =>
      juzQuarters[(juz - 1) * 4 + quarter.index];

  /// The page position that opens [surah].
  HafiziPagePosition surahStart(int surah) {
    final page = surahStartPages[surah - 1];
    return HafiziPagePosition(page);
  }

  /// Calculates which Juz is on [page].
  int juzForPage(int page) => _lastStartAtOrBefore(juzStartPages, page);

  /// Calculates which Surah is on [page].
  int surahForPage(int page) => _lastStartAtOrBefore(surahStartPages, page);

  static int _lastStartAtOrBefore(List<int> starts, int page) {
    var number = 1;
    for (var i = 0; i < starts.length; i++) {
      if (starts[i] <= page) number = i + 1;
    }
    return number;
  }

  static const List<int> _surahStarts = [
    1, 2, 45, 69, 96, 115, 136, 159, 168, 187, 199, 212, 224, 230, 235, 240, 254, 264,
    275, 281, 290, 299, 308, 315, 324, 330, 339, 347, 357, 364, 370, 373, 376, 385,
    391, 396, 401, 408, 412, 420, 429, 434, 440, 446, 448, 452, 456, 460, 463, 466,
    468, 471, 473, 475, 478, 481, 484, 488, 491, 495, 497, 499, 500, 502, 504, 506,
    508, 510, 512, 514, 516, 518, 520, 521, 523, 524, 526, 528, 529, 530, 532, 532,
    533, 534, 535, 536, 537, 537, 538, 539, 540, 540, 541, 541, 542, 542, 543, 543,
    544, 544, 544, 545, 545, 545, 546, 546, 546, 546, 547, 547, 547, 547, 548, 548,
  ];

  static const List<int> _juzStarts = [
    1, 20, 38, 56, 74, 92, 110, 128, 146, 164, 182, 200, 218, 236, 254, 272, 290, 308,
    326, 344, 362, 380, 398, 416, 434, 452, 470, 488, 508, 528,
  ];

  static const List<int> _quarters = [
    1, 7, 10, 15, 20, 24, 29, 34, 38, 41, 46, 51, 56, 60, 65, 69, 74, 79, 83, 87, 92,
    96, 101, 105, 110, 113, 119, 123, 128, 131, 136, 141, 146, 150, 155, 159, 164, 168,
    173, 176, 182, 186, 190, 195, 200, 203, 208, 212, 218, 222, 226, 231, 236, 240, 245,
    249, 254, 258, 263, 268, 272, 276, 281, 286, 290, 294, 299, 303, 308, 312, 317, 321,
    326, 330, 334, 339, 344, 348, 353, 357, 362, 367, 372, 376, 380, 384, 388, 393, 398,
    402, 406, 411, 416, 420, 424, 429, 434, 438, 442, 447, 452, 457, 462, 465, 470, 474,
    478, 483, 488, 493, 499, 504, 508, 512, 518, 523, 528, 532, 537, 541,
  ];
}

/// Provides pre-calculated 16-line Mushaf boundaries instantly.
final sixteenLineQuranProvider = FutureProvider<HafiziQuranData>((ref) async {
  return HafiziQuranData.instance;
});
