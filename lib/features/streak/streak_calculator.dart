import '../../core/utils/harusaek_date.dart';

class StreakResult {
  const StreakResult({
    required this.streakCount,
    required this.maxStreak,
    required this.lastEntryDate,
  });

  final int streakCount;
  final int maxStreak;
  final String lastEntryDate;

  @override
  bool operator ==(Object other) =>
      other is StreakResult &&
      other.streakCount == streakCount &&
      other.maxStreak == maxStreak &&
      other.lastEntryDate == lastEntryDate;

  @override
  int get hashCode => Object.hash(streakCount, maxStreak, lastEntryDate);
}

/// 오늘 entry 저장 시점에 호출되는 순수 계산 함수.
/// - 같은 날 재저장: 변화 없음
/// - 어제 작성 있음: streak+1, max 갱신 가능
/// - 갭(2일 이상) 또는 첫 기록: streak=1, max는 유지
StreakResult computeStreakUpdate({
  required int currentStreak,
  required int currentMax,
  required String? lastEntryDate,
  required String today,
}) {
  if (lastEntryDate == today) {
    return StreakResult(
      streakCount: currentStreak,
      maxStreak: currentMax,
      lastEntryDate: today,
    );
  }

  final yesterday = HarusaekDate.formatId(
    HarusaekDate.parseId(today).subtract(const Duration(days: 1)),
  );

  final newStreak = (lastEntryDate == yesterday) ? currentStreak + 1 : 1;
  final newMax = newStreak > currentMax ? newStreak : currentMax;

  return StreakResult(
    streakCount: newStreak,
    maxStreak: newMax,
    lastEntryDate: today,
  );
}
