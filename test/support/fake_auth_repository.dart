import 'dart:async';

import 'package:jawalingo/features/auth/domain/auth_repository.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';

/// Pengganti Firebase di memori untuk tes tampilan.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.profile});

  Profile? profile;
  AuthFailure? failure;
  Object? profileError;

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
  }).where((p) => p != null).cast<Profile>();

  @override
  Future<void> signUp({required String name, required String email, required String password}) =>
      _run(
        'signUp $name $email',
        () => Profile(userId: 'baru', displayName: name.trim(), onboardingDone: false),
      );

  @override
  Future<void> signIn({required String email, required String password}) => _run(
    'signIn $email',
    () => const Profile(userId: 'lama', displayName: 'Raka', onboardingDone: true),
  );

  @override
  Future<void> sendPasswordReset(String email) => _run('reset $email');

  @override
  Future<void> completeOnboarding(String userId) => _run(
    'onboarding $userId',
    () => Profile(userId: userId, displayName: profile!.displayName, onboardingDone: true),
  );

  @override
  Future<void> signOut() => _run('signOut', () => null);
}
