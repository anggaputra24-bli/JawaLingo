import 'attempt.dart';
import 'progress.dart';

/// Alasan server belum mencatat sebuah hasil.
enum SubmitFailure implements Exception {
  /// Koneksi atau server bermasalah; boleh dikirim ulang.
  network,

  /// Perlu masuk lagi ke akun yang sama.
  sessionExpired,

  /// Materi sudah berganti versi; hasil lama tidak bisa dinilai.
  outdated,

  /// Kiriman ditolak dan akan selalu ditolak.
  rejected,
}

/// Semua kegagalan dilempar sebagai [SubmitFailure].
abstract interface class ProgressRepository {
  Stream<Progress> watchProgress(String userId);

  /// Percobaan terakhir, yang terbaru lebih dulu.
  Stream<List<AttemptRecord>> watchAttempts(String userId);

  /// Aman dipanggil berkali-kali: server mencatat satu [Attempt.attemptId] hanya sekali.
  Future<AttemptResult> submitAttempt(String userId, Attempt attempt);

  /// Memastikan server bisa dihubungi sebelum kuis dimulai.
  Future<void> checkConnection(String userId);
}
