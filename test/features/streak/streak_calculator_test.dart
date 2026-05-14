import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/features/streak/streak_calculator.dart';

void main() {
  group('computeStreakUpdate', () {
    test('첫 기록: streak=1, max=1', () {
      final r = computeStreakUpdate(
        currentStreak: 0,
        currentMax: 0,
        lastEntryDate: null,
        today: '2026-05-13',
      );
      expect(r.streakCount, 1);
      expect(r.maxStreak, 1);
      expect(r.lastEntryDate, '2026-05-13');
    });

    test('같은 날 재저장: 변화 없음', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 10,
        lastEntryDate: '2026-05-13',
        today: '2026-05-13',
      );
      expect(r.streakCount, 5);
      expect(r.maxStreak, 10);
      expect(r.lastEntryDate, '2026-05-13');
    });

    test('어제 작성 있으면 streak+1, max 갱신', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 5,
        lastEntryDate: '2026-05-12',
        today: '2026-05-13',
      );
      expect(r.streakCount, 6);
      expect(r.maxStreak, 6);
    });

    test('어제 작성, 현재 max가 더 크면 max 유지', () {
      final r = computeStreakUpdate(
        currentStreak: 5,
        currentMax: 30,
        lastEntryDate: '2026-05-12',
        today: '2026-05-13',
      );
      expect(r.streakCount, 6);
      expect(r.maxStreak, 30);
    });

    test('2일 갭: streak=1, max는 유지', () {
      final r = computeStreakUpdate(
        currentStreak: 10,
        currentMax: 20,
        lastEntryDate: '2026-05-10',
        today: '2026-05-13',
      );
      expect(r.streakCount, 1);
      expect(r.maxStreak, 20);
    });

    test('월 경계: 5/31 다음날 6/1', () {
      final r = computeStreakUpdate(
        currentStreak: 7,
        currentMax: 7,
        lastEntryDate: '2026-05-31',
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
        today: '2026-01-01',
      );
      expect(r.streakCount, 101);
      expect(r.maxStreak, 101);
    });
  });
}
