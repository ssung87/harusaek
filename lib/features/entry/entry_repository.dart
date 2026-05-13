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
}
