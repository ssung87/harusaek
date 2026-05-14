import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/features/streak/streak_calculator.dart';

void main() {
  group('milestoneFor', () {
    test('2→3 = 3', () => expect(milestoneFor(2, 3), 3));
    test('6→7 = 7', () => expect(milestoneFor(6, 7), 7));
    test('29→30 = 30', () => expect(milestoneFor(29, 30), 30));
    test('99→100 = 100', () => expect(milestoneFor(99, 100), 100));
    test('3→3 변화 없음 = null', () => expect(milestoneFor(3, 3), isNull));
    test('1→2 마일스톤 아님 = null', () => expect(milestoneFor(1, 2), isNull));
    test('3→1 리셋 = null', () => expect(milestoneFor(3, 1), isNull));
    test('재달성: 0→1 (예전 7→리셋 후 다시 시작) = null', () =>
        expect(milestoneFor(0, 1), isNull));
  });

  group('computeStreakUpdate', () {
    test('첫 기록: streak=1, max=1', () {
      final r = computeStreakUpdate(
        currentStreak: 0,
        currentMax: 0,
        lastEntryDate: null,
        currentGraceUsedAt: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 1);
      expect(r.maxStreak, 1);
      expect(r.lastEntryDate, '2026-05-13');
      expect(r.graceUsedAt, isNull);
    });

    test('같은 날 재저장: 변화 없음', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 10,
        lastEntryDate: '2026-05-13',
        currentGraceUsedAt: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 5);
      expect(r.maxStreak, 10);
      expect(r.lastEntryDate, '2026-05-13');
      expect(r.graceUsedAt, isNull);
    });

    test('어제 작성 있으면 streak+1, max 갱신', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 5,
        lastEntryDate: '2026-05-12',
        currentGraceUsedAt: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 6);
      expect(r.maxStreak, 6);
      expect(r.graceUsedAt, isNull);
    });

    test('어제 작성, 현재 max가 더 크면 max 유지', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 30,
        lastEntryDate: '2026-05-12',
        currentGraceUsedAt: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 6);
      expect(r.maxStreak, 30);
    });

    test('2일 갭(어제 결석) + 유예권 미사용 → 유예권 자동 사용, streak+1', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 5,
        lastEntryDate: '2026-05-11',
        currentGraceUsedAt: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 6);
      expect(r.maxStreak, 6);
      expect(r.graceUsedAt, '2026-05-13');
    });

    test('2일 갭 + 같은 달 유예권 이미 사용 → 리셋', () {
      final r = computeStreakUpdate(
        currentStreak: 10,
        currentMax: 20,
        lastEntryDate: '2026-05-11',
        currentGraceUsedAt: '2026-05-05',
        today: '2026-05-13',
      );
      expect(r.streakCount, 1);
      expect(r.maxStreak, 20);
      expect(r.graceUsedAt, '2026-05-05');
    });

    test('2일 갭 + 이전 달 유예권 사용 → 이번 달은 사용 가능', () {
      final r = computeStreakUpdate(
        currentStreak: 7,
        currentMax: 7,
        lastEntryDate: '2026-05-11',
        currentGraceUsedAt: '2026-04-20',
        today: '2026-05-13',
      );
      expect(r.streakCount, 8);
      expect(r.maxStreak, 8);
      expect(r.graceUsedAt, '2026-05-13');
    });

    test('3일 갭: 유예권 있어도 리셋', () {
      final r = computeStreakUpdate(
        currentStreak: 10,
        currentMax: 20,
        lastEntryDate: '2026-05-10',
        currentGraceUsedAt: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 1);
      expect(r.maxStreak, 20);
      expect(r.graceUsedAt, isNull);
    });

    test('월 경계: 5/31 다음날 6/1', () {
      final r = computeStreakUpdate(
        currentStreak: 7,
        currentMax: 7,
        lastEntryDate: '2026-05-31',
        currentGraceUsedAt: null,
        today: '2026-06-01',
      );
      expect(r.streakCount, 8);
      expect(r.maxStreak, 8);
    });

    test('연 경계: 12/31 다음날 1/1', () {
      final r = computeStreakUpdate(
        currentStreak: 100,
        currentMax: 100,
        lastEntryDate: '2025-12-31',
        currentGraceUsedAt: null,
        today: '2026-01-01',
      );
      expect(r.streakCount, 101);
      expect(r.maxStreak, 101);
    });

    test('월 경계 + 유예권: 5/31 결석, 6/2 저장 (1일 갭, 5월 유예권 사용 이력 있음) → 6월 분이라 사용 가능', () {
      final r = computeStreakUpdate(
        currentStreak: 30,
        currentMax: 30,
        lastEntryDate: '2026-05-30',
        currentGraceUsedAt: '2026-05-15',
        today: '2026-06-01',
      );
      expect(r.streakCount, 31);
      expect(r.graceUsedAt, '2026-06-01');
    });
  });
}
