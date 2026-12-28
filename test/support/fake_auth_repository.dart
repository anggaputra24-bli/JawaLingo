import 'dart:async';

import 'package:jawalingo/features/auth/domain/auth_repository.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';

/// Pengganti Firebase di memori untuk tes tampilan.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.profile});

  Profile? profile;

  /// Akun yang bisa dimasuki, menurut email. Email lain masuk sebagai Raka.
  final accounts = <String, Profile>{};
  AuthFailure? failure;
  Object? profileError;

  /// Server data tidak terjangkau: profil tidak pernah datang dan tidak ada error.
  bool profileHangs = false;

  /// Jika diisi, permintaan menggantung sampai completer ini selesai.
  Completer<void>? pending;
  final calls = <String>[];
  final _changes = StreamController<void>.broadcast(sync: true);

  Future<void> _run(String call, [Profile? Function()? next]) async {
    calls.add(call);
    await pending?.future;
    if (failure case final failure?) throw failure;
    if (next != null) {
      profile = next();
      _changes.add(null);
    }
  }

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<String?> watchUserId() => _watch(() => profile?.userId).distinct();

  @override
  Stream<Profile> watchProfile(String userId) => _watch(() {
    if (profileError case final error?) throw error;
    return profile;
  }).where((p) => p != null && !profileHangs).cast<Profile>();

  @override
  Future<void> signUp({required String name, required String email, required String password}) =>
      _run(
        'signUp $name $email',
        () => Profile(userId: 'baru', displayName: name.trim(), onboardingDone: false),
      );

  @override
  Future<void> signIn({required String email, required String password}) => _run(
    'signIn $email',
    () =>
        accounts[email] ?? const Profile(userId: 'lama', displayName: 'Raka', onboardingDone: true),
  );

  @override
  Future<void> sendPasswordReset(String email) => _run('reset $email');

  @override
  Future<void> completeOnboarding(String userId) => _run(
    'onboarding $userId',
    () => Profile(userId: userId, displayName: profile!.displayName, onboardingDone: true),
  );

  @override
  Future<void> updateName(String userId, String name) => _run('nama $name', () {
    final renamed = Profile(
      userId: userId,
      displayName: name.trim(),
      onboardingDone: true,
      email: profile!.email,
    );
    accounts[profile!.email] = renamed;
    return renamed;
  });

  @override
  Future<void> deleteAccount(String password) => _run('hapus $password', () {
    accounts.remove(profile!.email);
    return null;
  });

  @override
  Future<void> signOut() => _run('signOut', () => null);
}
