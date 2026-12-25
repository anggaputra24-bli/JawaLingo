import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../quiz/data/progress_repository.dart' show functionsRegion;
import '../domain/auth_repository.dart';
import '../domain/profile.dart';
import 'firebase_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
    FirebaseFunctions.instanceFor(region: functionsRegion),
  ),
);

final _userIdProvider = StreamProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).watchUserId(),
  retry: (_, _) => null,
);

/// Profil akun yang sedang masuk, atau null jika belum masuk. Berpindah akun membuat ulang
/// langganan ini, jadi data akun lama tidak terbawa.
final sessionProvider = StreamProvider<Profile?>((ref) async* {
  final repository = ref.watch(authRepositoryProvider);
  final userId = await ref.watch(_userIdProvider.future);
  if (userId == null) {
    yield null;
  } else {
    yield* repository.watchProfile(userId);
  }
}, retry: (_, _) => null);
