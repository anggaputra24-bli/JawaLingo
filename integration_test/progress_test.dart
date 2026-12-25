// U09, U10, dan U11 di perangkat dengan submitAttempt sungguhan di Firebase Emulator:
// flutter test integration_test/progress_test.dart -d emulator-5554
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/bootstrap.dart';
import 'package:jawalingo/core/clock.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/quiz/data/progress_repository.dart';
import 'package:jawalingo/features/quiz/domain/attempt.dart';
import 'package:jawalingo/features/quiz/domain/progress.dart';
import 'package:jawalingo/features/quiz/domain/progress_repository.dart';

import 'support.dart';

/// Server asli dengan jaringan yang bisa diputus sebelum atau sesudah hasil tercatat.
class CuttableRepository implements ProgressRepository {
  final _server = FirebaseProgressRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
    FirebaseFunctions.instanceFor(region: functionsRegion),
  );
  var requestLost = false;
  var responseLost = false;

  @override
  Stream<Progress> watchProgress(String userId) => _server.watchProgress(userId);

  @override
  Stream<List<AttemptRecord>> watchAttempts(String userId) => _server.watchAttempts(userId);

  @override
  Future<void> checkConnection(String userId) => _server.checkConnection(userId);

  @override
  Future<AttemptResult> submitAttempt(String userId, Attempt attempt) async {
    if (requestLost) throw SubmitFailure.network;
    final result = await _server.submitAttempt(userId, attempt);
    if (responseLost) throw SubmitFailure.network;
    return result;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initFirebase);

  final random = Random();
  late CuttableRepository repository;
  late DateTime now;
  late List<Override> overrides;
  setUp(() async {
    await FirebaseAuth.instance.signOut();
    repository = CuttableRepository();
    now = DateTime.now();
    overrides = [
      progressRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => now),
    ];
  });

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(JawalingoApp)));

  Future<void> start(WidgetTester tester, String id) async {
    await openSignIn(tester, overrides: overrides);
    await register(tester, '$id-${DateTime.now().millisecondsSinceEpoch}@example.com');
    await waitFor(tester, find.text('Halo, Raka!'));
  }

  /// Mengirim percobaan dengan [correct] jawaban benar pertama.
  Future<AttemptResult> submit(WidgetTester tester, String missionId, int correct) async {
    final content = await container(tester).read(contentProvider.future);
    return repository.submitAttempt(
      FirebaseAuth.instance.currentUser!.uid,
      Attempt(
        attemptId: List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join(),
        missionId: missionId,
        version: 1,
        answers: {
          for (final (i, q) in content.questionsOf(missionId).indexed)
            q.questionId: i < correct
                ? q.correctId
                : q.options.firstWhere((o) => o.optionId != q.correctId).optionId,
        },
        finishedAt: now,
      ),
    );
  }

  testWidgets('U09 rentetan 1, 1, 2, lalu 0', (tester) async {
    now = DateTime.utc(2026, 12, 14, 3); // Senin
    await start(tester, 'u09');
    int streak() => container(tester).read(progressProvider).requireValue.streakAt(now);
    void newDay(int days) {
      now = now.add(Duration(days: days));
      container(tester).invalidate(nowProvider);
    }

    for (final correct in [0, 2]) {
      await submit(tester, 'M01', correct);
      await waitFor(tester, find.text('1/1 kuis'));
      expect(streak(), 1);
    }
    newDay(1);
    await waitFor(tester, find.text('0/1 kuis'));
    await submit(tester, 'M01', 0);
    await waitFor(tester, find.text('1/1 kuis'));
    expect(streak(), 2);
    newDay(2);
    await waitFor(tester, find.text('0/1 kuis'));
    expect(streak(), 0);
  });

  testWidgets('U10 berhenti di 240 XP, level 5, tiga lencana', (tester) async {
    await start(tester, 'u10');
    for (var i = 1; i <= 8; i++) {
      await submit(tester, 'M0$i', i == 8 ? 2 : 3);
    }
    await waitFor(tester, find.text('230 XP'));
    expect((await submit(tester, 'M08', 3)).xpDelta, 10);
    final repeated = await submit(tester, 'M08', 3);
    expect(repeated.xpDelta, 0);
    expect(repeated.progress.level, 5);
    expect(repeated.progress.badges, hasLength(3));
    expect(repeated.progress.reachedTargetAt(now), isTrue);
    await waitFor(tester, find.text('240 XP'));
    await waitFor(tester, find.text('Pilih latihan'));
  });

  testWidgets('U11 putus sebelum tersimpan, buka ulang, kirim dua kali', (tester) async {
    await start(tester, 'u11');
    await tap(tester, 'Mulai belajar');
    await waitFor(tester, find.text('Mulai kuis'));
    await tap(tester, 'Mulai kuis');
    await waitFor(tester, find.text('1/3'));
    repository.requestLost = true;
    for (final (i, letter) in ['B', 'A', 'A'].indexed) {
      await tap(tester, letter);
      await tester.pumpAndSettle();
      await tap(tester, 'Periksa jawaban');
      await waitFor(tester, find.text(i == 2 ? 'Lihat hasil' : 'Soal berikutnya'));
      await tap(tester, i == 2 ? 'Lihat hasil' : 'Soal berikutnya');
      await tester.pumpAndSettle();
    }
    await waitFor(tester, find.textContaining('skor sementara 2/3'));

    // Dibuka ulang: hasil tertunda pulih, lalu tercatat tetapi jawaban server hilang.
    repository
      ..requestLost = false
      ..responseLost = true;
    await launch(tester, overrides: overrides);
    await waitFor(tester, find.textContaining('belum terkirim'));
    repository.responseLost = false;
    await tap(tester, 'Coba lagi');
    await waitFor(tester, find.text('20 XP'));
    await waitFor(tester, find.text('Kata sehari-hari'));
    expect(find.text('Menunggu sinkronisasi'), findsNothing);

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final firestore = FirebaseFirestore.instance;
    final attempts = await firestore.collection('users/$userId/attempts').get();
    expect(attempts.docs, hasLength(1));
    final progress = (await firestore.doc('progress/$userId').get()).data()!;
    expect(progress['correctAnswers'], hasLength(2));
    expect((progress['studyDays'] as Map).values, [1]);
  });
}
