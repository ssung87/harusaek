import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/features/heatmap/year_grid.dart';

void main() {
  group('buildYearGrid', () {
    test('2026: 1월 1일은 목요일 → 첫 열 row 0~3 null, row 4 = 1/1', () {
      final grid = buildYearGrid(2026);
      // 일=0, 월=1, 화=2, 수=3, 목=4
      expect(grid.columns.first[0], isNull);
      expect(grid.columns.first[1], isNull);
      expect(grid.columns.first[2], isNull);
      expect(grid.columns.first[3], isNull);
      expect(grid.columns.first[4], DateTime(2026, 1, 1));
      expect(grid.columns.first[5], DateTime(2026, 1, 2));
      expect(grid.columns.first[6], DateTime(2026, 1, 3));
    });

    test('2026: 12월 31일은 목요일 → 마지막 열 row 4 = 12/31, row 5~6 null', () {
      final grid = buildYearGrid(2026);
      final last = grid.columns.last;
      expect(last[4], DateTime(2026, 12, 31));
      expect(last[5], isNull);
      expect(last[6], isNull);
    });

    test('2026: 53주 (365일 + 4일 패딩 = 369셀 → 53주)', () {
      expect(buildYearGrid(2026).weekCount, 53);
    });

    test('2024 윤년: 366일', () {
      final grid = buildYearGrid(2024);
      var count = 0;
      for (final col in grid.columns) {
        for (final cell in col) {
          if (cell != null) count++;
        }
      }
      expect(count, 366);
    });

    test('2024: 2월 29일 포함', () {
      final grid = buildYearGrid(2024);
      var found = false;
      for (final col in grid.columns) {
        for (final cell in col) {
          if (cell == DateTime(2024, 2, 29)) found = true;
        }
      }
      expect(found, isTrue);
    });

    test('2023 평년: 365일', () {
      final grid = buildYearGrid(2023);
      var count = 0;
      for (final col in grid.columns) {
        for (final cell in col) {
          if (cell != null) count++;
        }
      }
      expect(count, 365);
    });

    test('각 열은 정확히 7행', () {
      final grid = buildYearGrid(2026);
      for (final col in grid.columns) {
        expect(col.length, 7);
      }
    });

    test('2023: 1월 1일은 일요일 → 첫 열 row 0 = 1/1, 패딩 없음', () {
      final grid = buildYearGrid(2023);
      expect(grid.columns.first[0], DateTime(2023, 1, 1));
    });
  });
}
