import '../../core/theme/mood_colors.dart';
import '../entry/entry_model.dart';

class MonthStats {
  const MonthStats({
    required this.moodCounts,
    required this.totalEntries,
    required this.daysInPeriod,
    required this.dominantMood,
  });

  /// 6개 Mood 각각의 카운트. 없는 키는 0.
  final Map<Mood, int> moodCounts;

  /// 이번 달 작성된 entry 총 개수.
  final int totalEntries;

  /// 분모: 진행 중인 달이면 today.day, 그 외엔 해당 달 일수.
  final int daysInPeriod;

  /// 가장 많이 나온 mood (none 제외). 동률 시 Mood enum 순서로 결정.
  /// 색이 있는 entry가 하나도 없으면 null.
  final Mood? dominantMood;
}

MonthStats computeMonthStats({
  required Map<String, Entry> monthEntries,
  required int year,
  required int month,
  required DateTime today,
}) {
  final counts = <Mood, int>{for (final m in Mood.values) m: 0};
  for (final entry in monthEntries.values) {
    counts[entry.mood] = (counts[entry.mood] ?? 0) + 1;
  }

  final isCurrentMonth = today.year == year && today.month == month;
  final isPastMonth = today.year > year ||
      (today.year == year && today.month > month);
  final int daysInPeriod;
  if (isCurrentMonth) {
    daysInPeriod = today.day;
  } else if (isPastMonth) {
    daysInPeriod = _daysInMonth(year, month);
  } else {
    daysInPeriod = _daysInMonth(year, month);
  }

  Mood? dominant;
  int dominantCount = 0;
  for (final mood in Mood.values) {
    if (mood == Mood.none) continue;
    final c = counts[mood] ?? 0;
    if (c > dominantCount) {
      dominant = mood;
      dominantCount = c;
    }
  }

  return MonthStats(
    moodCounts: counts,
    totalEntries: monthEntries.length,
    daysInPeriod: daysInPeriod,
    dominantMood: dominant,
  );
}

int _daysInMonth(int year, int month) {
  final firstOfNext = month == 12
      ? DateTime(year + 1, 1, 1)
      : DateTime(year, month + 1, 1);
  return firstOfNext.subtract(const Duration(days: 1)).day;
}
