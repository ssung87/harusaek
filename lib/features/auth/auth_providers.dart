import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_repository.dart';
import 'user_repository.dart';

// TODO: Firebase Console → Authentication → Google 활성화 후 발급되는
// "웹 클라이언트 ID"를 여기에 채울 것.
// 예: '868952896956-xxxxxxxxxxxxxxxx.apps.googleusercontent.com'
const String googleServerClientId = '';

bool _googleSignInInitialized = false;

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  final instance = GoogleSignIn.instance;
  if (!_googleSignInInitialized) {
    _googleSignInInitialized = true;
    instance.initialize(
      serverClientId:
          googleServerClientId.isEmpty ? null : googleServerClientId,
    );
  }
  return instance;
});

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(firestore: ref.watch(firestoreProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    googleSignIn: ref.watch(googleSignInProvider),
  );
});

final authStateProvider = StreamProvider<User?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  return repo.authStateChanges().asyncMap((user) async {
    if (user != null) {
      await userRepo.ensureUserDocument(user.uid);
    }
    return user;
  });
});
