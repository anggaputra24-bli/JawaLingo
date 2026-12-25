// Tiap fungsi mengembalikan pesan kesalahan, atau null jika isinya sah.

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateName(String value) {
  final length = value.trim().runes.length;
  if (length == 0) return 'Nama belum diisi.';
  if (length < 2 || length > 30) return 'Nama harus 2 sampai 30 karakter.';
  return null;
}

String? validateEmail(String value) {
  final email = value.trim();
  if (email.isEmpty) return 'Email belum diisi.';
  if (!_email.hasMatch(email)) return 'Format email belum benar. Contoh: nama@email.com';
  return null;
}

/// Untuk halaman masuk: sandi lama tidak dinilai panjangnya.
String? validatePasswordFilled(String value) => value.isEmpty ? 'Kata sandi belum diisi.' : null;

String? validateNewPassword(String value) {
  if (value.isEmpty) return 'Kata sandi belum diisi.';
  // Batas minimum Firebase Authentication.
  if (value.length < 6) return 'Kata sandi minimal 6 karakter.';
  return null;
}

String? validateConfirmation(String password, String confirmation) {
  if (confirmation.isEmpty) return 'Ulangi kata sandimu di sini.';
  if (confirmation != password) return 'Kata sandi tidak sama.';
  return null;
}
