import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';

class MonthlyScoreAggregate {
  final int month;
  final String monthShort;
  final int averageScore;
  final int farzPrayed;
  final int quranPages;
  final int rawatibRakats;

  const MonthlyScoreAggregate({
    required this.month,
    required this.monthShort,
    required this.averageScore,
    required this.farzPrayed,
    required this.quranPages,
    required this.rawatibRakats,
  });
}

class AmalWeeklyInsights {
  final DateTime weekStart;
  final DateTime weekEnd;
  final List<DailyAmalRecord> days;
  final int totalFarz;
  final int jamaatCount;
  final int aloneCount;
  final int qadhaCount;
  final int missedFarzCount;
  final int totalRawatibRakats;
  final int totalQuranPages;
  final int totalFastingDays;
  final int totalSadaqahDays;
  final int averageScore;
  final int currentStreak;
  final int bestStreak;

  const AmalWeeklyInsights({
    required this.weekStart,
    required this.weekEnd,
    required this.days,
    required this.totalFarz,
    required this.jamaatCount,
    required this.aloneCount,
    required this.qadhaCount,
    this.missedFarzCount = 0,
    required this.totalRawatibRakats,
    required this.totalQuranPages,
    required this.totalFastingDays,
    required this.totalSadaqahDays,
    required this.averageScore,
    required this.currentStreak,
    required this.bestStreak,
  });

  double get farzPunctualityRate => totalFarz > 0 ? (totalFarz / 35.0).clamp(0.0, 1.0) : 0.0;
  double get jamaatPercentage => totalFarz > 0 ? ((jamaatCount / totalFarz) * 100).clamp(0.0, 100.0) : 0.0;
}

class AmalMonthlyInsights {
  final int year;
  final int month;
  final String monthName;
  final List<DailyAmalRecord> days;
  final int totalFarz;
  final int jamaatCount;
  final int aloneCount;
  final int qadhaCount;
  final int missedFarzCount;
  final int totalRawatibRakats;
  final int totalQuranPages;
  final int totalFastingDays;
  final int totalSadaqahDays;
  final int averageScore;
  final int bestDayScore;
  final int activeDaysCount;
  final double monthOverMonthDiff;

  const AmalMonthlyInsights({
    required this.year,
    required this.month,
    required this.monthName,
    required this.days,
    required this.totalFarz,
    required this.jamaatCount,
    required this.aloneCount,
    required this.qadhaCount,
    required this.missedFarzCount,
    required this.totalRawatibRakats,
    required this.totalQuranPages,
    required this.totalFastingDays,
    required this.totalSadaqahDays,
    required this.averageScore,
    required this.bestDayScore,
    required this.activeDaysCount,
    required this.monthOverMonthDiff,
  });

  int get daysInMonth => days.length;
  int get possibleFarz => daysInMonth * 5;
  double get farzCompletionRate => possibleFarz > 0 ? (totalFarz / possibleFarz).clamp(0.0, 1.0) : 0.0;
}

class AmalYearlyInsights {
  final int year;
  final List<MonthlyScoreAggregate> monthlyTrends;
  final int yearlyAverageScore;
  final int totalFarz;
  final int totalJamaatCount;
  final int totalAloneCount;
  final int totalDailyQadhaCount;
  final int totalMissedFarzCount;
  final int totalRawatibRakats;
  final int totalQuranPagesRead;
  final int totalQadhaUmriPrayedThisYear;
  final int longestStreakDays;
  final String mostConsistentMonth;
  final int totalFastingDays;
  final int totalSadaqahDays;

  const AmalYearlyInsights({
    required this.year,
    required this.monthlyTrends,
    required this.yearlyAverageScore,
    required this.totalFarz,
    required this.totalJamaatCount,
    this.totalAloneCount = 0,
    this.totalDailyQadhaCount = 0,
    this.totalMissedFarzCount = 0,
    required this.totalRawatibRakats,
    required this.totalQuranPagesRead,
    required this.totalQadhaUmriPrayedThisYear,
    required this.longestStreakDays,
    required this.mostConsistentMonth,
    required this.totalFastingDays,
    required this.totalSadaqahDays,
  });

  double get totalKhatams => totalQuranPagesRead / 604.0;
  double get jamaatPercentage => totalFarz > 0 ? ((totalJamaatCount / totalFarz) * 100).clamp(0.0, 100.0) : 0.0;
}

