import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../learn/data/learn_data.dart';
import '../domain/attempt.dart';
import '../domain/progress.dart';
import '../domain/progress_repository.dart';

/// Penyimpanan hasil tertunda di perangkat, paling banyak satu per akun.
class PendingAttemptStore {
  String _key(String userId) => 'pending_attempt_$userId';

  Future<Attempt?> read(String userId) async {
    final json = (await SharedPreferences.getInstance()).getString(_key(userId));
    return json == null ? null : Attempt.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  /// Mengembalikan false jika perangkat gagal menyimpan.
  Future<bool> write(String userId, Attempt attempt) async =>
      (await SharedPreferences.getInstance()).setString(_key(userId), jsonEncode(attempt));

  Future<void> clear(String userId) async =>
      (await SharedPreferences.getInstance()).remove(_key(userId));
}

final pendingAttemptStoreProvider = Provider((ref) => PendingAttemptStore());

class AttemptQueueState {
  const AttemptQueueState({this.pending, this.sending = false, this.failure, this.confirmed});

  /// Hasil yang belum dikonfirmasi server.
  final Attempt? pending;
  final bool sending;
  final SubmitFailure? failure;

  /// Hasil terakhir yang sudah dikonfirmasi selama aplikasi terbuka.
  final ({String attemptId, AttemptResult result})? confirmed;
}

final attemptQueueProvider = AsyncNotifierProvider<AttemptQueue, AttemptQueueState>(
  AttemptQueue.new,
  retry: (_, _) => null,
);

/// Menyimpan hasil kuis di perangkat lebih dulu, lalu mengirimnya sampai server mengonfirmasi.
/// Kiriman ulang aman karena server mengenali ID percobaannya.
class AttemptQueue extends AsyncNotifier<AttemptQueueState> {
  static const retryDelay = Duration(seconds: 15);

  Timer? _retryTimer;
  Future<void>? _inFlight;

  @override
  Future<AttemptQueueState> build() async {
    final userId = ref.watch(currentUserIdProvider);
    final lifecycle = AppLifecycleListener(onResume: _retryAutomatically);
    ref
      ..onDispose(lifecycle.dispose)
      ..onDispose(() => _retryTimer?.cancel());
    if (userId == null) return const AttemptQueueState();

    final pending = await ref.watch(pendingAttemptStoreProvider).read(userId);
    if (pending != null) _schedule(Duration.zero);
    return AttemptQueueState(pending: pending);
  }

  /// Menyimpan [attempt] lalu mulai mengirimnya. Mengembalikan false jika perangkat gagal menyimpan.
  Future<bool> add(Attempt attempt) async {
    final userId = ref.read(currentUserIdProvider)!;
    final pending = (await future).pending;
    if (pending != null && pending.attemptId != attempt.attemptId) {
      throw StateError('Masih ada hasil yang menunggu.');
    }
    if (!await ref.read(pendingAttemptStoreProvider).write(userId, attempt)) return false;
    state = AsyncData(AttemptQueueState(pending: attempt));
    unawaited(send());
    return true;
  }

  /// Mengirim hasil tertunda. Selesai saat kirimannya berhasil atau gagal, termasuk kiriman yang
  /// sudah berjalan sebelumnya.
  Future<void> send() => _inFlight ??= _send().whenComplete(() => _inFlight = null);

  Future<void> _send() async {
    final attempt = state.value?.pending;
    if (attempt == null) return;
    _retryTimer?.cancel();

    // Diambil sebelum menunggu: ref tidak bisa dipakai lagi jika akun berganti di tengah kiriman.
    final userId = ref.read(currentUserIdProvider)!;
    final store = ref.read(pendingAttemptStoreProvider);
    final repository = ref.read(progressRepositoryProvider);
    state = AsyncData(AttemptQueueState(pending: attempt, sending: true));
    AttemptQueueState next;
    try {
      final result = await repository.submitAttempt(userId, attempt);
      // Dihapus hanya setelah server mengonfirmasi.
      await store.clear(userId);
      next = AttemptQueueState(confirmed: (attemptId: attempt.attemptId, result: result));
    } on SubmitFailure catch (failure) {
      next = AttemptQueueState(pending: attempt, failure: failure);
    }
    // Akunnya sudah berganti saat menunggu: jangan menimpa antrean akun lain.
    if (!ref.mounted || ref.read(currentUserIdProvider) != userId) return;
    state = AsyncData(next);
    if (next.failure == SubmitFailure.network) _schedule(retryDelay);
  }

  /// Membuang hasil yang tidak bisa dinilai lagi. Panggil hanya setelah pengguna setuju.
  Future<void> discard() async {
    await ref.read(pendingAttemptStoreProvider).clear(ref.read(currentUserIdProvider)!);
    state = const AsyncData(AttemptQueueState());
  }

  void _schedule(Duration delay) {
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, _retryAutomatically);
  }

  void _retryAutomatically() {
    final failure = state.value?.failure;
    if (failure == null || failure == SubmitFailure.network) send();
  }
}
