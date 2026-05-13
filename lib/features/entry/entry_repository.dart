import 'package:cloud_firestore/cloud_firestore.dart';

import 'entry_model.dart';

class EntryRepository {
  EntryRepository({required this.firestore});

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> _entries(String uid) {
    return firestore.collection('users').doc(uid).collection('entries');
  }

  Stream<Entry?> watchEntry(String uid, String date) {
    return _entries(uid).doc(date).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return Entry.fromFirestore(snapshot);
    });
  }

  Future<void> saveEntry(String uid, Entry entry) {
    return _entries(uid).doc(entry.date).set(
          entry.toFirestore(),
          SetOptions(merge: true),
        );
  }

  /// 연도 전체 entry stream. key = "YYYY-MM-DD".
  Stream<Map<String, Entry>> watchYearEntries(String uid, int year) {
    final start = '$year-01-01';
    final end = '$year-12-31';
    return _entries(uid)
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: start)
        .where(FieldPath.documentId, isLessThanOrEqualTo: end)
        .snapshots()
        .map((snap) {
      final result = <String, Entry>{};
      for (final doc in snap.docs) {
        result[doc.id] = Entry.fromFirestore(doc);
      }
      return result;
    });
  }
}
