import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/quiz/data/attempt_queue.dart';
import 'package:jawalingo/features/quiz/domain/attempt.dart';
import 'package:jawalingo/features/quiz/domain/progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'domain/progress_test.dart' show senin;
import 'support/fake_auth_repository.dart';
import 'support/fake_progress_repository.dart';

final attempt = Attempt(
  attemptId: 'a' * 32,
  missionId: 'M01',
  version: 1,
  answers: const {'M01-Q01': 'B', 'M01-Q02': 'A', 'M01-Q03': 'A'}, // 2 benar
  finishedAt: senin,
);

void main() {
  late FakeProgressRepository server;
  late ProviderContainer app;

  /// Membuka aplikasi dari awal; hanya isi penyimpanan perangkat yang bertahan.
  Future<void> openApp({String userId = 'a'}) async {
    app = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            profile: Profile(userId: userId, displayName: 'Raka', onboardingDone: true),
          ),
        ),
        progressRepositoryProvider.overrideWithValue(server),
      ],
    );
    app.listen(attemptQueueProvider, (_, _) {});
    await app.read(sessionProvider.future);
    await app.read(attemptQueueProvider.future);
  }

  AttemptQueue queue() => app.read(attemptQueueProvider.notifier);
  AttemptQueueState state() => app.read(attemptQueueProvider).requireValue;
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));
  Future<bool> stored() async =>
      (await SharedPreferences.getInstance()).getString('pending_attempt_a') != null;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = FakeProgressRepository();
    await openApp();
  });
  tearDown(() => app.dispose());

  Future<void> reopen() async {
    app.dispose();
    await openApp();
    await settle();
  }

  Future<void> add() async {
    expect(await queue().add(attempt), isTrue);
    await settle();
  }

  Future<void> send() async {
    await queue().send();
    await settle();
  }

  const lost = Fault.requestLost;
  const unanswered = Fault.responseLost;
  final simulations = <String, (List<Fault>, Future<void> Function())>{
    '1 tanpa gangguan': ([], () => add()),
    '2 permintaan hilang, coba lagi': (
      [lost],
      () async {
        await add();
        await send();
      },
    ),
    '3 jawaban server hilang, coba lagi': (
      [unanswered],
      () async {
        await add();
        await send();
      },
    ),
    '4 putus tiga kali': (
      [lost, unanswered, lost],
      () async {
        await add();
        for (var i = 0; i < 3; i++) {
          await send();
        }
      },
    ),
    '5 permintaan hilang, aplikasi ditutup dan dibuka lagi': (
      [lost],
      () async {
        await add();
        await reopen();
      },
    ),
    '6 jawaban hilang, aplikasi ditutup dan dibuka lagi': (
      [unanswered],
      () async {
        await add();
        await reopen();
      },
    ),
    '7 aplikasi ditutup saat kiriman berjalan': (
      [],
      () async {
        final hold = server.hold = Completer<void>();
        await add();
        app.dispose();
        hold.complete();
        await settle();
        await openApp();
        await settle();
      },
    ),
    '8 tombol Coba lagi diketuk dua kali': (
      [lost],
      () async {
        await add();
        await Future.wait([queue().send(), queue().send()]);
      },
    ),
    '9 dibuka ulang dua kali dengan jaringan buruk': (
      [unanswered, unanswered, lost],
      () async {
        await add();
        await reopen();
        await reopen();
        await send();
      },
    ),
    '10 hasil yang sama dimasukkan dan dikirim dua kali': (
      [unanswered],
      () async {
        await add();
        await add();
        await send();
      },
    ),
  };
  for (final MapEntry(key: name, value: (faults, run)) in simulations.entries) {
    test('simulasi gangguan $name', () async {
      server.faults.addAll(faults);
      await run();
      expect(server.attempts['a'], hasLength(1));
      expect(server.progressOf('a').xp, 20);
      expect(server.progressOf('a').studyDates, hasLength(1));
      expect(server.faults, isEmpty, reason: 'semua gangguan terjadi');
      expect(state().pending, isNull);
      expect(await stored(), isFalse);
    });
  }

  test('hasil tetap di perangkat sampai server mengonfirmasi', () async {
    server.faults.add(lost);
    await add();
    expect(state().failure, SubmitFailure.network);
    expect(await stored(), isTrue);
    expect(server.progressOf('a').xp, 0);
  });

  test('hanya satu hasil tertunda per akun', () async {
    server.failure = SubmitFailure.network;
    await add();
    final other = Attempt(
      attemptId: 'b' * 32,
      missionId: 'M01',
      version: 1,
      answers: attempt.answers,
      finishedAt: senin,
    );
    await expectLater(queue().add(other), throwsStateError);
    expect(state().pending!.attemptId, attempt.attemptId);
  });

  test('sesi berakhir: antrean tidak terlihat akun lain dan pulih di akun yang sama', () async {
    server.failure = SubmitFailure.sessionExpired;
    await add();
    final before = server.requests;
    app.dispose();
    server.failure = null;
    await openApp(userId: 'b');
    await settle();
    expect(state().pending, isNull);
    expect(server.requests, before);

    app.dispose();
    await openApp();
    await settle();
    expect(server.progressOf('a').xp, 20);
    expect(server.progressOf('b').xp, 0);
  });

  test('versi ditolak: disimpan sampai pengguna membuangnya', () async {
    server.failure = SubmitFailure.outdated;
    await add();
    expect(state().failure, SubmitFailure.outdated);
    expect(await stored(), isTrue);
    await queue().discard();
    expect(state().pending, isNull);
    expect(await stored(), isFalse);
  });
}
