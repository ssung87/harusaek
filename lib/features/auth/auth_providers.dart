import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_repository.dart';
import 'user_repository.dart';

const String googleServerClientId =
    '868952896956-ungmteqaa31arcr1bm57kmc7e3hjam26.apps.googleusercontent.com';

bool _googleSignInInitialized = false;

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  final instance = GoogleSignIn.instance;
  if (!_googleSignInInitialized) {
    _googleSignInInitialized = true;
    instance.initialize(serverClientId: googleServerClientId);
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
