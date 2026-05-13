import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/theme/mood_colors.dart';

class Entry {
  const Entry({
    required this.date,
    required this.text,
    required this.mood,
    required this.createdAt,
    this.photoUrl,
  });

  final String date;
  final String text;
  final Mood mood;
  final String? photoUrl;
  final DateTime createdAt;

  factory Entry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    return Entry.fromMap(snapshot.id, snapshot.data()!);
  }

  factory Entry.fromMap(String id, Map<String, dynamic> data) {
    return Entry(
      date: id,
      text: (data['text'] as String?) ?? '',
      mood: _moodFromString(data['mood'] as String?),
      photoUrl: data['photoUrl'] as String?,
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'mood': mood.name,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Entry copyWith({String? text, Mood? mood, String? photoUrl}) {
    return Entry(
      date: date,
      text: text ?? this.text,
      mood: mood ?? this.mood,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
    );
  }

  static Mood _moodFromString(String? value) {
    if (value == null) return Mood.none;
    return Mood.values.firstWhere(
      (m) => m.name == value,
      orElse: () => Mood.none,
    );
  }
}
