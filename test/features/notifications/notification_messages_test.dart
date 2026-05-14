import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/features/notifications/notification_messages.dart';

void main() {
  group('dailyReminderMessages', () {
    test('30개 정의됨', () {
      expect(dailyReminderMessages, hasLength(30));
    });

    test('모든 메시지 비어있지 않음', () {
      for (final m in dailyReminderMessages) {
        expect(m.trim(), isNotEmpty);
      }
    });
  });

  group('pickMessageForDate', () {
    test('1월 1일은 인덱스 0', () {
      expect(
        pickMessageForDate(DateTime(2026, 1, 1)),
        dailyReminderMessages[0],
      );
    });

    test('같은 날은 같은 메시지', () {
      final a = pickMessageForDate(DateTime(2026, 5, 14));
      final b = pickMessageForDate(DateTime(2026, 5, 14, 23, 59));
      expect(a, b);
    });

    test('연속된 날은 다음 메시지로 회전', () {
      final a = pickMessageForDate(DateTime(2026, 5, 14));
      final b = pickMessageForDate(DateTime(2026, 5, 15));
      expect(a, isNot(b));
    });

    test('30일 후 같은 메시지로 돌아옴', () {
      final a = pickMessageForDate(DateTime(2026, 5, 14));
      final b = pickMessageForDate(DateTime(2026, 5, 14).add(const Duration(days: 30)));
      expect(a, b);
    });
  });
}
