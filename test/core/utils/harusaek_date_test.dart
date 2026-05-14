import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/core/utils/harusaek_date.dart';

void main() {
  group('HarusaekDate.today', () {
    test('05:00 이후는 당일', () {
      final result = HarusaekDate.today(DateTime(2026, 5, 13, 5));
      expect(result, DateTime(2026, 5, 13));
    });

    test('정오는 당일', () {
      final result = HarusaekDate.today(DateTime(2026, 5, 13, 12, 30));
      expect(result, DateTime(2026, 5, 13));
    });

    test('04:59는 전날', () {
      final result = HarusaekDate.today(DateTime(2026, 5, 13, 4, 59));
      expect(result, DateTime(2026, 5, 12));
    });

    test('00:00 자정은 전날', () {
      final result = HarusaekDate.today(DateTime(2026, 5, 13, 0));
      expect(result, DateTime(2026, 5, 12));
    });

    test('월 경계: 06:01 1일은 당월 1일', () {
      final result = HarusaekDate.today(DateTime(2026, 6, 1, 6, 1));
      expect(result, DateTime(2026, 6, 1));
    });

    test('월 경계: 04:00 1일은 전월 마지막날', () {
      final result = HarusaekDate.today(DateTime(2026, 6, 1, 4));
      expect(result, DateTime(2026, 5, 31));
    });

    test('연 경계: 04:00 1월 1일은 전년 12월 31일', () {
      final result = HarusaekDate.today(DateTime(2026, 1, 1, 4));
      expect(result, DateTime(2025, 12, 31));
    });
  });

  group('HarusaekDate.formatId', () {
    test('한자리 월/일 zero-pad', () {
      expect(HarusaekDate.formatId(DateTime(2026, 5, 3)), '2026-05-03');
    });

    test('두자리 월/일', () {
      expect(HarusaekDate.formatId(DateTime(2026, 12, 25)), '2026-12-25');
    });
  });

  group('HarusaekDate.parseId', () {
    test('기본 파싱', () {
      expect(HarusaekDate.parseId('2026-05-13'), DateTime(2026, 5, 13));
    });

    test('한자리 패딩 입력도 round-trip', () {
      expect(HarusaekDate.parseId('2026-05-03'), DateTime(2026, 5, 3));
    });

    test('formatId / parseId round-trip', () {
      final original = DateTime(2026, 12, 31);
      expect(HarusaekDate.parseId(HarusaekDate.formatId(original)), original);
    });
  });

  group('HarusaekDate.formatKorean', () {
    test('포맷', () {
      expect(HarusaekDate.formatKorean(DateTime(2026, 5, 13)), '2026년 5월 13일');
    });
  });
}
