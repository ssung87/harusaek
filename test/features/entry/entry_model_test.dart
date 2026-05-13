import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/core/theme/mood_colors.dart';
import 'package:harusaek/features/entry/entry_model.dart';

void main() {
  group('Entry round-trip', () {
    test('toFirestore / fromMap 유지', () {
      final original = Entry(
        date: '2026-05-13',
        text: '오늘은 좋았다',
        mood: Mood.green,
        createdAt: DateTime(2026, 5, 13, 10),
      );

      final map = original.toFirestore();
      final restored = Entry.fromMap('2026-05-13', map);

      expect(restored.date, original.date);
      expect(restored.text, original.text);
      expect(restored.mood, original.mood);
      expect(restored.photoUrl, isNull);
      expect(restored.createdAt, original.createdAt);
    });

    test('photoUrl 포함 round-trip', () {
      final original = Entry(
        date: '2026-05-13',
        text: 'with photo',
        mood: Mood.blue,
        photoUrl: 'https://example.com/p.jpg',
        createdAt: DateTime(2026, 5, 13, 10),
      );

      final restored = Entry.fromMap('2026-05-13', original.toFirestore());

      expect(restored.photoUrl, 'https://example.com/p.jpg');
    });
  });

  group('Entry.fromMap', () {
    test('mood 누락 시 none', () {
      final entry = Entry.fromMap('2026-05-13', {
        'text': 'no mood',
        'createdAt': Timestamp.fromDate(DateTime(2026, 5, 13)),
      });
      expect(entry.mood, Mood.none);
    });

    test('알 수 없는 mood 문자열은 none', () {
      final entry = Entry.fromMap('2026-05-13', {
        'text': '',
        'mood': 'purple',
        'createdAt': Timestamp.fromDate(DateTime(2026, 5, 13)),
      });
      expect(entry.mood, Mood.none);
    });

    test('text 누락 시 빈 문자열', () {
      final entry = Entry.fromMap('2026-05-13', {
        'mood': 'red',
        'createdAt': Timestamp.fromDate(DateTime(2026, 5, 13)),
      });
      expect(entry.text, '');
    });
  });

  group('Entry.copyWith', () {
    test('text만 변경', () {
      final original = Entry(
        date: '2026-05-13',
        text: 'old',
        mood: Mood.red,
        createdAt: DateTime(2026, 5, 13),
      );
      final updated = original.copyWith(text: 'new');
      expect(updated.text, 'new');
      expect(updated.mood, Mood.red);
      expect(updated.date, '2026-05-13');
    });
  });
}
