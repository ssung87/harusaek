import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/core/theme/mood_colors.dart';
import 'package:harusaek/features/entry/entry_model.dart';
import 'package:harusaek/features/review/month_stats.dart';

Entry _entry(String date, Mood mood) =>
    Entry(date: date, text: 't', mood: mood, createdAt: DateTime(2026));

void main() {
  group('computeMonthStats', () {
    test('빈 달: 0 entries, dominant null', () {
      final stats = computeMonthStats(
        monthEntries: const {},
        year: 2026,
        month: 5,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.totalEntries, 0);
      expect(stats.dominantMood, isNull);
      expect(stats.daysInPeriod, 14);
    });

    test('진행 중인 달: 분모 = today.day', () {
      final stats = computeMonthStats(
        monthEntries: {
          '2026-05-01': _entry('2026-05-01', Mood.green),
          '2026-05-13': _entry('2026-05-13', Mood.green),
        },
        year: 2026,
        month: 5,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.daysInPeriod, 14);
      expect(stats.totalEntries, 2);
    });

    test('지난 달: 분모 = 해당 달 일수', () {
      final stats = computeMonthStats(
        monthEntries: const {},
        year: 2026,
        month: 2,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.daysInPeriod, 28);
    });

    test('윤년 2월: 29일', () {
      final stats = computeMonthStats(
        monthEntries: const {},
        year: 2024,
        month: 2,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.daysInPeriod, 29);
    });

    test('12월: 31일', () {
      final stats = computeMonthStats(
        monthEntries: const {},
        year: 2025,
        month: 12,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.daysInPeriod, 31);
    });

    test('dominantMood: 최다 색', () {
      final stats = computeMonthStats(
        monthEntries: {
          '2026-05-01': _entry('2026-05-01', Mood.green),
          '2026-05-02': _entry('2026-05-02', Mood.green),
          '2026-05-03': _entry('2026-05-03', Mood.red),
        },
        year: 2026,
        month: 5,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.dominantMood, Mood.green);
    });

    test('dominantMood: none 제외, 색만 있는 entry 0개면 null', () {
      final stats = computeMonthStats(
        monthEntries: {
          '2026-05-01': _entry('2026-05-01', Mood.none),
          '2026-05-02': _entry('2026-05-02', Mood.none),
        },
        year: 2026,
        month: 5,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.dominantMood, isNull);
      expect(stats.totalEntries, 2);
    });

    test('moodCounts: 모든 mood 카운트 0으로 초기화됨', () {
      final stats = computeMonthStats(
        monthEntries: {
          '2026-05-01': _entry('2026-05-01', Mood.red),
        },
        year: 2026,
        month: 5,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.moodCounts[Mood.red], 1);
      expect(stats.moodCounts[Mood.green], 0);
      expect(stats.moodCounts[Mood.none], 0);
    });

    test('동률: enum 순서로 결정 (red 우선)', () {
      final stats = computeMonthStats(
        monthEntries: {
          '2026-05-01': _entry('2026-05-01', Mood.red),
          '2026-05-02': _entry('2026-05-02', Mood.green),
        },
        year: 2026,
        month: 5,
        today: DateTime(2026, 5, 14),
      );
      expect(stats.dominantMood, Mood.red);
    });
  });
}
