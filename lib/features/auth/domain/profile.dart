class Profile {
  const Profile({
    required this.userId,
    required this.displayName,
    required this.onboardingDone,
    this.email = '',
    this.deleting = false,
  });

  final String userId;
  final String displayName;
  final bool onboardingDone;
  final String email;

  /// Penghapusan akun sudah dimulai server tetapi belum selesai.
  final bool deleting;
}
