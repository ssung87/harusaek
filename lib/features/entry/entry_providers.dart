import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/harusaek_date.dart';
import '../auth/auth_providers.dart';
import '../auth/user_repository.dart';
import 'entry_model.dart';
import 'entry_repository.dart';

final entryRepositoryProvider = Provider<EntryRepository>((ref) {
  return EntryRepository(firestore: ref.watch(firestoreProvider));
});

final todayDateIdProvider = Provider<String>((ref) {
  return HarusaekDate.formatId(HarusaekDate.today());
});

final todayEntryProvider = StreamProvider.autoDispose<Entry?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  final date = ref.watch(todayDateIdProvider);
  return ref.watch(entryRepositoryProvider).watchEntry(user.uid, date);
});

final userDocProvider = StreamProvider.autoDispose<UserDoc?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUserDoc(user.uid);
});

final yearEntriesProvider =
    StreamProvider.autoDispose.family<Map<String, Entry>, int>((ref, year) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const {});
  return ref.watch(entryRepositoryProvider).watchYearEntries(user.uid, year);
});
