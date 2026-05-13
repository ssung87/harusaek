/// GitHub-style 7-row × N-column grid for a calendar year.
///
/// 행: 일=0, 월=1, ..., 토=6
/// 열: 1월 1일이 속한 주를 첫 열로, 12월 31일이 속한 주를 마지막 열로.
/// 1월 1일 이전·12월 31일 이후 셀은 null.
class YearGrid {
  const YearGrid({required this.year, required this.columns});

  final int year;

  /// columns[col][row=0..6] = DateTime or null (해당 연도 외 패딩 셀)
  final List<List<DateTime?>> columns;

  int get weekCount => columns.length;
}

YearGrid buildYearGrid(int year) {
  final firstDay = DateTime(year, 1, 1);
  final lastDay = DateTime(year, 12, 31);
  final daysInYear = lastDay.difference(firstDay).inDays + 1;

  // DateTime.weekday: 월=1, ..., 일=7. 일=0 기준으로 변환.
  final firstDayRow = firstDay.weekday % 7;
  final totalCells = firstDayRow + daysInYear;
  final weekCount = (totalCells + 6) ~/ 7;

  final columns = <List<DateTime?>>[];
  for (var w = 0; w < weekCount; w++) {
    final week = <DateTime?>[];
    for (var r = 0; r < 7; r++) {
      final dayOffset = w * 7 + r - firstDayRow;
      if (dayOffset < 0 || dayOffset >= daysInYear) {
        week.add(null);
      } else {
        week.add(firstDay.add(Duration(days: dayOffset)));
      }
    }
    columns.add(week);
  }

  return YearGrid(year: year, columns: columns);
}
