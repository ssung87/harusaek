import 'package:cloud_firestore/cloud_firestore.dart';

import '../streak/streak_calculator.dart';

class UserDoc {
  const UserDoc({
    required this.streakCount,
    required this.maxStreak,
    required this.lastEntryDate,
  });

  final int streakCount;
  final int maxStreak;
  final String? lastEntryDate;

  factory UserDoc.fromMap(Map<String, dynamic> data) {
    return UserDoc(
      streakCount: (data['streakCount'] as num?)?.toInt() ?? 0,
      maxStreak: (data['maxStreak'] as num?)?.toInt() ?? 0,
      lastEntryDate: data['lastEntryDate'] as String?,
    );
  }
}

class UserRepository {
  UserRepository({required this.firestore});

  final FirebaseFirestore firestore;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      firestore.collection('users').doc(uid);

  Future<void> ensureUserDocument(String uid) async {
    final ref = _userRef(uid);
    final snapshot = await ref.get();
    if (snapshot.exists) return;
    await ref.set({
      'createdAt': FieldValue.serverTimestamp(),
      'streakCount': 0,
      'maxStreak': 0,
      'lastEntryDate': null,
    });
  }

  Stream<UserDoc?> watchUserDoc(String uid) {
    return _userRef(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return UserDoc.fromMap(data);
    });
  }

  /// 오늘 entry 저장 직후 호출. 현재 user doc을 읽어 streak를 갱신한다.
  Future<void> applyEntryStreak(String uid, String today) async {
    final ref = _userRef(uid);
    final snap = await ref.get();
    final data = snap.data() ?? const {};

    final result = computeStreakUpdate(
      currentStreak: (data['streakCount'] as num?)?.toInt() ?? 0,
      currentMax: (data['maxStreak'] as num?)?.toInt() ?? 0,
      lastEntryDate: data['lastEntryDate'] as String?,
      today: today,
    );

    if (result.streakCount == data['streakCount'] &&
        result.maxStreak == data['maxStreak'] &&
        result.lastEntryDate == data['lastEntryDate']) {
      return;
    }

    await ref.set({
      'streakCount': result.streakCount,
      'maxStreak': result.maxStreak,
      'lastEntryDate': result.lastEntryDate,
    }, SetOptions(merge: true));
  }
}
