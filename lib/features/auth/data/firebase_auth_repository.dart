import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/firestore_cache.dart';
import '../domain/auth_repository.dart';
import '../domain/profile.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Nama dari formulir daftar, dipakai saat profil dibuat.
  String? _newUserName;

  DocumentReference<Map<String, dynamic>> _profile(String userId) =>
      _firestore.collection('users').doc(userId);

  @override
  Stream<String?> watchUserId() => _auth.authStateChanges().map((user) => user?.uid).distinct();

  /// Profil dibuat di sini, bukan di [signUp], supaya akun yang koneksinya putus di tengah
  /// pendaftaran tetap mendapat profil saat masuk lagi.
  ///
  /// Sengaja bukan `async*`: generator baru berhenti pada data berikutnya, sehingga setelah keluar
  /// akun langganannya masih hidup dan ditolak server.
  @override
  Stream<Profile> watchProfile(String userId) =>
      watchCacheFirst(_profile(userId)).asyncExpand((snapshot) {
        final data = snapshot.data();
        if (data != null) {
          return Stream.value(
            Profile(
              userId: userId,
              displayName: data['displayName'] as String,
              onboardingDone: data['onboardingDone'] as bool,
            ),
          );
        }
        if (snapshot.metadata.isFromCache) return null;
        return Stream.fromFuture(_createProfile(userId)).expand((_) => const <Profile>[]);
      });

  Future<void> _createProfile(String userId) => _profile(userId).set({
    'displayName': _newUserName ?? _auth.currentUser?.displayName ?? 'Pelajar',
    'onboardingDone': false,
    'createdAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> signUp({required String name, required String email, required String password}) =>
      _guard(() async {
        _newUserName = name.trim();
        try {
          final credential = await _auth.createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
          await credential.user!.updateDisplayName(name.trim());
        } on FirebaseAuthException {
          // Akun sudah jadi tetapi nama cadangannya gagal disimpan: pendaftaran tetap berhasil.
          if (_auth.currentUser == null) rethrow;
        }
      });

  @override
  Future<void> signIn({required String email, required String password}) => _guard(() async {
    _newUserName = null;
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  });

  @override
  Future<void> sendPasswordReset(String email) => _guard(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> completeOnboarding(String userId) =>
      _guard(() => _profile(userId).update({'onboardingDone': true}));

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'user-disabled' ||
        'INVALID_LOGIN_CREDENTIALS' => AuthFailure.wrongCredentials,
        'email-already-in-use' => AuthFailure.emailInUse,
        'weak-password' => AuthFailure.weakPassword,
        'invalid-email' => AuthFailure.invalidEmail,
        'network-request-failed' || 'unavailable' => AuthFailure.network,
        'too-many-requests' => AuthFailure.tooManyRequests,
        _ => AuthFailure.unknown,
      };
    }
  }
}
