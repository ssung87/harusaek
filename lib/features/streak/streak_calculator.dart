import '../../core/utils/harusaek_date.dart';

class StreakResult {
  const StreakResult({
    required this.streakCount,
    required this.maxStreak,
    required this.lastEntryDate,
    required this.graceUsedAt,
  });

  final int streakCount;
  final int maxStreak;
  final String lastEntryDate;
  final String? graceUsedAt;

  @override
  bool operator ==(Object other) =>
      other is StreakResult &&
      other.streakCount == streakCount &&
      other.maxStreak == maxStreak &&
      other.lastEntryDate == lastEntryDate &&
      other.graceUsedAt == graceUsedAt;

  @override
  int get hashCode =>
      Object.hash(streakCount, maxStreak, lastEntryDate, graceUsedAt);
}

/// 오늘 entry 저장 시점에 호출되는 순수 계산 함수.
/// - 같은 날 재저장: 변화 없음
/// - 어제 작성 있음(gap=1): streak+1
/// - 1일 갭(gap=2, 어제 결석) + 유예권 사용 가능: streak+1, graceUsedAt=today
/// - 그 외(2+일 갭 또는 같은 달 유예권 이미 사용): streak=1
/// 유예권은 월 1회 한정. graceUsedAt이 today와 같은 달이면 이미 사용한 것.
StreakResult computeStreakUpdate({
  required int currentStreak,
  required int currentMax,
  required String? lastEntryDate,
  required String? currentGraceUsedAt,
  required String today,
}) {
  if (lastEntryDate == today) {
    return StreakResult(
      streakCount: currentStreak,
      maxStreak: currentMax,
      lastEntryDate: today,
      graceUsedAt: currentGraceUsedAt,
    );
  }

  final int newStreak;
  String? newGraceUsedAt = currentGraceUsedAt;

  if (lastEntryDate == null) {
    newStreak = 1;
  } else {
    final gapDays = HarusaekDate.parseId(today)
        .difference(HarusaekDate.parseId(lastEntryDate))
        .inDays;
    if (gapDays == 1) {
      newStreak = currentStreak + 1;
    } else if (gapDays == 2 && _canUseGrace(currentGraceUsedAt, today)) {
      newStreak = currentStreak + 1;
      newGraceUsedAt = today;
    } else {
      newStreak = 1;
    }
  }

  final newMax = newStreak > currentMax ? newStreak : currentMax;

  return StreakResult(
    streakCount: newStreak,
    maxStreak: newMax,
    lastEntryDate: today,
    graceUsedAt: newGraceUsedAt,
  );
}

bool _canUseGrace(String? graceUsedAt, String today) {
  if (graceUsedAt == null) return true;
  return graceUsedAt.substring(0, 7) != today.substring(0, 7);
}
