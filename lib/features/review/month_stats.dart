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

const Map<Mood, String> _moodLabels = {
  Mood.red: '빨강',
  Mood.orange: '주황',
  Mood.yellow: '노랑',
  Mood.green: '초록',
  Mood.blue: '파랑',
  Mood.none: '미선택',
};

/// 색 분포 기반의 한 달 종합 분석 문구.
/// 색-기록 3개 미만은 null (분석 부족).
String? generateMonthInsight(MonthStats stats) {
  final colorCounts = <Mood, int>{
    for (final m in Mood.values)
      if (m != Mood.none) m: stats.moodCounts[m] ?? 0,
  };
  final total = colorCounts.values.fold<int>(0, (a, b) => a + b);
  if (total < 3) return null;

  final sorted = colorCounts.entries
      .where((e) => e.value > 0)
      .toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  if (sorted.isEmpty) return null;

  final top = sorted.first;
  final topLabel = _moodLabels[top.key]!;
  final topRatio = top.value / total;
  final distinctColors = sorted.length;

  // 1) Headline
  final String headline;
  if (distinctColors == 1) {
    headline = '$topLabel만으로 채운 한결같은 한 달이었어요.';
  } else if (topRatio >= 0.6) {
    headline = '$topLabel으로 가득한 한 달이었네요.';
  } else if (distinctColors >= 4) {
    headline = '다양한 색이 어우러진 풍부한 한 달이었어요.';
  } else if (sorted.length >= 2 && sorted[1].value / total >= 0.3) {
    final secondLabel = _moodLabels[sorted[1].key]!;
    headline = '$topLabel과 $secondLabel가 함께한 한 달이었네요.';
  } else {
    headline = '$topLabel이 가장 많이 등장한 한 달이었어요.';
  }

  // 2) Optional nuance (한 줄만)
  final redCount = colorCounts[Mood.red] ?? 0;
  final greenCount = colorCounts[Mood.green] ?? 0;
  final yellowCount = colorCounts[Mood.yellow] ?? 0;
  final blueCount = colorCounts[Mood.blue] ?? 0;

  String? nuance;
  if (distinctColors == 5) {
    nuance = '5가지 색이 모두 등장한, 감정의 폭이 넓은 달이었어요.';
  } else if (redCount / total >= 0.3) {
    nuance = '빨강 비중이 높아 굴곡이 있었던 시간으로 보여요.';
  } else if ((greenCount + yellowCount) / total >= 0.6) {
    nuance = '초록과 노랑이 많아 따뜻하고 안정된 흐름이 느껴져요.';
  } else if (blueCount / total >= 0.4) {
    nuance = '파랑이 많이 흐른 차분한 시간이었네요.';
  }

  final percent = (topRatio * 100).round();
  final summary = '$topLabel ${top.value}일 · 전체의 $percent%';

  return [headline, summary, ?nuance].join('\n');
}
