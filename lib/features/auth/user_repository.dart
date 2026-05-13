import 'package:cloud_firestore/cloud_firestore.dart';

class UserRepository {
  UserRepository({required this.firestore});

  final FirebaseFirestore firestore;

  Future<void> ensureUserDocument(String uid) async {
    final ref = firestore.collection('users').doc(uid);
    final snapshot = await ref.get();
    if (snapshot.exists) return;
    await ref.set({
      'createdAt': FieldValue.serverTimestamp(),
      'streakCount': 0,
      'maxStreak': 0,
      'lastEntryDate': null,
    });
  }
}
