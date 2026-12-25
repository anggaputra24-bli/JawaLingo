import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/firestore_cache.dart';
import '../domain/attempt.dart';
import '../domain/progress.dart';
import '../domain/progress_repository.dart';

const functionsRegion = 'asia-southeast2';
const _timeout = Duration(seconds: 10);

class FirebaseProgressRepository implements ProgressRepository {
  FirebaseProgressRepository(this._auth, this._firestore, this._functions);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  /// Progres dari jawaban submitAttempt. Langganan Firestore bisa terlambat menyusul setelah koneksi
  /// pulih, padahal misi berikutnya harus langsung terbuka.
  final _confirmed = StreamController<(String, Progress)>.broadcast();

  DocumentReference<Map<String, dynamic>> _document(String userId) =>
      _firestore.collection('progress').doc(userId);

  @override
  Stream<Progress> watchProgress(String userId) => Stream.multi((controller) {
    final subscriptions = [
      watchCacheFirst(_document(userId)).listen(
        (snapshot) => controller.add(_parseProgress(snapshot.data() ?? const {})),
        onError: controller.addError,
      ),
      _confirmed.stream.where((event) => event.$1 == userId).listen((e) => controller.add(e.$2)),
    ];
    controller.onCancel = () => Future.wait(subscriptions.map((s) => s.cancel()));
  });

  // shortcut: hanya 50 percobaan terakhir, tambahkan halaman jika riwayat lama perlu dibuka.
  @override
  Stream<List<AttemptRecord>> watchAttempts(String userId) => _firestore
      .collection('users/$userId/attempts')
      .orderBy('finishedAt', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (snapshot) => [
          for (final document in snapshot.docs)
            (
              attempt: Attempt.fromJson(document.data()),
              score: (document['score'] as num).toInt(),
              xpDelta: (document['xpDelta'] as num).toInt(),
            ),
        ],
      );

  @override
  Future<AttemptResult> submitAttempt(String userId, Attempt attempt) => _guard(() async {
    await _requireSession(userId);
    final response = await _functions
        .httpsCallable('submitAttempt', options: HttpsCallableOptions(timeout: _timeout))
        .call<Map<Object?, Object?>>(attempt.toJson());
    final progress = _parseProgress(response.data['progress']! as Map);
    _confirmed.add((userId, progress));
    return (
      progress: progress,
      score: (response.data['score']! as num).toInt(),
      xpDelta: (response.data['xpDelta']! as num).toInt(),
    );
  });

  @override
  Future<void> checkConnection(String userId) => _guard(() async {
    await _requireSession(userId);
    await _document(userId).get(const GetOptions(source: Source.server));
  });

  /// Token diperbarui di sini supaya sesi yang berakhir dikenali, bukan dianggap gangguan jaringan.
  Future<void> _requireSession(String userId) async {
    final user = _auth.currentUser;
    if (user?.uid != userId) throw SubmitFailure.sessionExpired;
    await user!.getIdToken();
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(_timeout + const Duration(seconds: 2));
    } on TimeoutException {
      throw SubmitFailure.network;
    } on FirebaseFunctionsException catch (e) {
      // Tanpa ini, kesalahan konfigurasi terlihat seperti gangguan jaringan.
      if (kDebugMode) debugPrint('submitAttempt gagal: ${e.code} ${e.message}');
      final details = e.details;
      throw switch (e.code) {
        'unauthenticated' => SubmitFailure.sessionExpired,
        'failed-precondition' when details is Map && details['reason'] == 'version' =>
          SubmitFailure.outdated,
        'failed-precondition' || 'already-exists' || 'invalid-argument' => SubmitFailure.rejected,
        _ => SubmitFailure.network,
      };
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'user-token-expired' ||
        'invalid-user-token' ||
        'user-disabled' ||
        'user-not-found' => SubmitFailure.sessionExpired,
        _ => SubmitFailure.network,
      };
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'unauthenticated' || 'permission-denied' => SubmitFailure.sessionExpired,
        _ => SubmitFailure.network,
      };
    }
  }
}

Progress _parseProgress(Map<Object?, Object?> data) {
  Map<String, Object?> section(String name) =>
      Map<String, Object?>.from(data[name] as Map? ?? const {});
  return Progress(
    correctQuestionIds: section('correctAnswers').keys.toSet(),
    bestScores: section('missions').map(
      (missionId, mission) => MapEntry(missionId, ((mission! as Map)['bestScore'] as num).toInt()),
    ),
    studyDates: {for (final day in section('studyDays').keys) DateTime.parse('${day}T00:00:00Z')},
  );
}
