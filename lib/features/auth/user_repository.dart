import 'package:cloud_firestore/cloud_firestore.dart';

import '../streak/streak_calculator.dart';

class UserDoc {
  const UserDoc({
    required this.streakCount,
    required this.maxStreak,
    required this.lastEntryDate,
    required this.graceUsedAt,
  });

  final int streakCount;
  final int maxStreak;
  final String? lastEntryDate;
  final String? graceUsedAt;

  factory UserDoc.fromMap(Map<String, dynamic> data) {
    return UserDoc(
      streakCount: (data['streakCount'] as num?)?.toInt() ?? 0,
      maxStreak: (data['maxStreak'] as num?)?.toInt() ?? 0,
      lastEntryDate: data['lastEntryDate'] as String?,
      graceUsedAt: data['graceUsedAt'] as String?,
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
      'graceUsedAt': null,
    });
  }

  Stream<UserDoc?> watchUserDoc(String uid) {
    return _userRef(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return UserDoc.fromMap(data);
    });
  }

  /// 오늘 entry 저장 직후 호출. 현재 user doc을 읽어 streak/유예권을 갱신한다.
  /// 이번 호출에서 유예권을 새로 소모했으면 true 반환 (UI에서 토스트용).
  Future<bool> applyEntryStreak(String uid, String today) async {
    final ref = _userRef(uid);
    final snap = await ref.get();
    final data = snap.data() ?? const {};

    final priorGrace = data['graceUsedAt'] as String?;
    final result = computeStreakUpdate(
      currentStreak: (data['streakCount'] as num?)?.toInt() ?? 0,
      currentMax: (data['maxStreak'] as num?)?.toInt() ?? 0,
      lastEntryDate: data['lastEntryDate'] as String?,
      currentGraceUsedAt: priorGrace,
      today: today,
    );

    final unchanged = result.streakCount == data['streakCount'] &&
        result.maxStreak == data['maxStreak'] &&
        result.lastEntryDate == data['lastEntryDate'] &&
        result.graceUsedAt == priorGrace;
    if (unchanged) return false;

    await ref.set({
      'streakCount': result.streakCount,
      'maxStreak': result.maxStreak,
      'lastEntryDate': result.lastEntryDate,
      'graceUsedAt': result.graceUsedAt,
    }, SetOptions(merge: true));

    return result.graceUsedAt == today && priorGrace != today;
  }
}
