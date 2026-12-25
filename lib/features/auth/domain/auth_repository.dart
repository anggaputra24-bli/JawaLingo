import 'profile.dart';

enum AuthFailure implements Exception {
  wrongCredentials('Belum bisa masuk. Periksa email dan kata sandi, lalu coba lagi.'),
  emailInUse('Email ini sudah dipakai. Masuk, atau daftar dengan email lain.'),
  weakPassword('Kata sandi terlalu mudah ditebak. Coba yang lebih panjang.'),
  invalidEmail('Format email belum benar. Contoh: nama@email.com'),
  network('Tidak ada koneksi. Periksa internetmu, lalu coba lagi.'),
  wrongPassword('Kata sandi belum tepat. Coba lagi.'),
  deletionIncomplete(
    'Akunmu belum terhapus seluruhnya. Periksa koneksi, lalu coba lagi untuk melanjutkan.',
  ),
  tooManyRequests('Terlalu banyak percobaan. Tunggu sebentar, lalu coba lagi.'),
  unknown('Ada kendala. Coba lagi sebentar lagi.');

  const AuthFailure(this.message);

  final String message;
}

/// Akun dan profil. Setiap Future melempar [AuthFailure] jika gagal.
abstract interface class AuthRepository {
  /// ID akun yang sedang masuk, atau null.
  Stream<String?> watchUserId();

  Stream<Profile> watchProfile(String userId);

  Future<void> signUp({required String name, required String email, required String password});

  Future<void> signIn({required String email, required String password});

  /// Berhasil juga untuk email yang tidak terdaftar, supaya keberadaan akun tidak bocor.
  Future<void> sendPasswordReset(String email);

  Future<void> completeOnboarding(String userId);

  /// Butuh koneksi, supaya nama yang belum tercatat di server tidak tampak tersimpan.
  Future<void> updateName(String userId, String name);

  /// Keluar sekaligus menghapus salinan data akun di perangkat.
  Future<void> signOut();

  /// Memverifikasi ulang [password], menghapus akun lewat server, lalu keluar. Jika gagal di tengah,
  /// panggil lagi untuk melanjutkan.
  Future<void> deleteAccount(String password);
}
