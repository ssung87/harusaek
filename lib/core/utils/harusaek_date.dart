class HarusaekDate {
  const HarusaekDate._();

  /// 오전 5시 기준 "오늘". 0~4시는 전날로 간주.
  static DateTime today([DateTime? now]) {
    final n = now ?? DateTime.now();
    final base = DateTime(n.year, n.month, n.day);
    return n.hour < 5 ? base.subtract(const Duration(days: 1)) : base;
  }

  /// Firestore document ID 형식: YYYY-MM-DD
  static String formatId(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  /// "YYYY-MM-DD" -> DateTime (시간 00:00)
  static DateTime parseId(String id) {
    final parts = id.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// 한국어 표시 형식: "2026년 5월 13일"
  static String formatKorean(DateTime date) {
    return '${date.year}년 ${date.month}월 ${date.day}일';
  }
}
