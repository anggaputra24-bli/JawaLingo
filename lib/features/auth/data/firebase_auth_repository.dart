import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/firestore_cache.dart';
import '../domain/auth_repository.dart';
import '../domain/profile.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore, this._functions);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  /// Nama dari formulir daftar, dipakai saat profil dibuat.
  String? _newUserName;

  /// Akun yang sedang dihapus dari perangkat ini; profilnya yang hilang tidak boleh dibuat lagi.
  String? _deletingUserId;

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
              // Profil yang sedang dihapus tinggal berisi penandanya.
              displayName: data['displayName'] as String? ?? '',
              onboardingDone: data['onboardingDone'] as bool? ?? true,
              email: _auth.currentUser?.email ?? '',
              deleting: data['deleting'] as bool? ?? false,
            ),
          );
        }
        if (snapshot.metadata.isFromCache || _deletingUserId == userId) return null;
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
  Future<void> updateName(String userId, String name) => _guard(() async {
    // Transaksi langsung gagal saat offline, sedangkan update biasa menunggu tanpa batas.
    await _firestore
        .runTransaction((transaction) async {
          transaction.update(_profile(userId), {'displayName': name.trim()});
        })
        .timeout(const Duration(seconds: 15));
  });

  @override
  Future<void> signOut() => _guard(() async {
    await _auth.signOut();
    await _clearDeviceCopy();
  });

  /// Menghapus dokumen akun lama yang tersimpan untuk pemakaian offline.
  Future<void> _clearDeviceCopy() async {
    try {
      await _firestore.terminate();
      await _firestore.clearPersistence();
    } on FirebaseException catch (e) {
      // Aturan server dan sesi baru tetap mencegah akun lain membacanya lewat aplikasi.
      if (kDebugMode) debugPrint('Salinan lokal belum terhapus: ${e.code}');
    }
  }

  @override
  Future<void> deleteAccount(String password) => _guard(() async {
    final user = _auth.currentUser!;
    _deletingUserId = user.uid;
    try {
      if (await _identityExists(user)) {
        try {
          await user.reauthenticateWithCredential(
            EmailAuthProvider.credential(email: user.email!, password: password),
          );
        } on FirebaseAuthException catch (e) {
          const wrong = {'invalid-credential', 'wrong-password', 'INVALID_LOGIN_CREDENTIALS'};
          throw wrong.contains(e.code) ? AuthFailure.wrongPassword : e;
        }
        await user.getIdToken(true); // membawa waktu verifikasi terbaru ke server
        try {
          await _functions
              .httpsCallable(
                'deleteAccount',
                options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
              )
              .call<void>();
        } on FirebaseFunctionsException catch (e) {
          if (kDebugMode) debugPrint('deleteAccount gagal: ${e.code} ${e.message}');
          throw AuthFailure.deletionIncomplete;
        }
      }
      await _auth.signOut();
      await _clearDeviceCopy();
    } finally {
      _deletingUserId = null;
    }
  });

  /// False jika server sudah menghapus akunnya tetapi jawabannya tidak sampai ke perangkat.
  Future<bool> _identityExists(User user) async {
    try {
      await user.reload();
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'user-token-expired') return false;
      rethrow;
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on TimeoutException {
      throw AuthFailure.network;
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
