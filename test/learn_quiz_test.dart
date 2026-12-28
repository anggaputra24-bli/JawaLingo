import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:jawalingo/core/aksara.dart';
import 'package:jawalingo/core/clock.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/auth/presentation/welcome_page.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/learn/presentation/learn_page.dart';
import 'package:jawalingo/features/learn/presentation/mission_page.dart';
import 'package:jawalingo/features/quiz/data/attempt_queue.dart';
import 'package:jawalingo/features/quiz/domain/attempt.dart';
import 'package:jawalingo/features/quiz/domain/progress.dart';
import 'package:jawalingo/features/quiz/domain/progress_repository.dart';
import 'package:jawalingo/features/quiz/presentation/pending_card.dart';
import 'package:jawalingo/features/quiz/presentation/quiz_page.dart';
import 'package:jawalingo/features/quiz/presentation/review_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'domain/progress_test.dart' show senin;
import 'support/fake_auth_repository.dart';
import 'support/fake_progress_repository.dart';

const keys = {
  'M01': 'BAC', 'M02': 'BAC', 'M03': 'CAB', 'M04': 'BAC', //
  'M05': 'ABC', 'M06': 'ABC', 'M07': 'CAB', 'M08': 'ABC',
  'M09': 'BCA', 'M10': 'CAB', 'M11': 'ABC', 'M12': 'BAC', 'M13': 'CBA',
};

/// Penyimpanan perangkat yang bisa dibuat gagal.
class FlakyStore extends PendingAttemptStore {
  var broken = false;

  @override
  Future<bool> write(String userId, Attempt attempt) async =>
      !broken && await super.write(userId, attempt);
}

void main() {
  late FakeProgressRepository repository;
  late DateTime now;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeProgressRepository();
    now = senin;
  });

  Progress progress() => repository.progressOf('a');

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Membuka aplikasi dari awal di Beranda.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              profile: const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true),
            ),
          ),
          progressRepositoryProvider.overrideWithValue(repository),
          contentProvider.overrideWith((ref) => testContent),
          clockProvider.overrideWithValue(() => now),
          pendingAttemptStoreProvider.overrideWithValue(FlakyStore()),
        ],
        child: const JawalingoApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Mengirim percobaan langsung ke server palsu, dengan huruf jawaban berurutan.
  Future<void> submit(String missionId, String letters, {String? id}) => repository.submitAttempt(
    'a',
    Attempt(
      attemptId: id ?? '$missionId-$letters-$now',
      missionId: missionId,
      version: 1,
      answers: {for (var i = 0; i < 3; i++) '$missionId-Q0${i + 1}': letters[i]},
      finishedAt: now,
    ),
  );

  /// Membuka tab Belajar dengan [passed] misi pertama sudah lulus sempurna.
  Future<void> open(
    WidgetTester tester, {
    int passed = 0,
    double width = 390,
    double textScale = 1,
    String tab = 'Belajar',
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final MapEntry(key: missionId, value: letters) in keys.entries.take(passed)) {
      await submit(missionId, letters);
    }
    await launch(tester);
    await tester.tap(find.byKey(AppBottomNav.tabKey(tab)));
    await tester.pumpAndSettle();
  }

  Future<void> openQuiz(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(
      find.text(title),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, title);
    await tap(tester, 'Mulai kuis');
  }

  Future<void> answer(WidgetTester tester, String letters) async {
    for (final (i, letter) in letters.split('').indexed) {
      await tap(tester, letter);
      await tap(tester, 'Periksa jawaban');
      await tap(tester, i == letters.length - 1 ? 'Lihat hasil' : 'Soal berikutnya');
    }
  }

  testWidgets('U04 M02 menyebut prasyarat; membaca materi tidak menambah progres', (tester) async {
    await open(tester);
    expect(find.text('Terkunci · Luluskan Misi 01 dulu'), findsOneWidget);
    expect(find.text('Tersedia · Mulai latihan'), findsOneWidget);

    await tap(tester, 'Kata sehari-hari');
    expect(find.textContaining('Luluskan Misi 01 dulu dengan minimal 2'), findsOneWidget);
    expect(find.text('Mulai kuis'), findsNothing);

    await tap(tester, 'Buka Misi 01');
    expect(find.text('Salam dan sapaan'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Nuwun sewu.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LearnPage), findsOneWidget);
    expect(find.byType(MissionPage), findsNothing);
    expect(progress().xp, 0);
    expect(progress().studyDates, isEmpty);
  });

  testWidgets('U05 pilih C, ubah ke B, Periksa dua kali: hanya B yang tercatat', (tester) async {
    await open(tester, passed: 4);
    await openQuiz(tester, 'Unggah-ungguh basa');
    await tap(tester, 'A');
    await tap(tester, 'Periksa jawaban');
    await tap(tester, 'Soal berikutnya');

    final check = find.widgetWithText(FilledButton, 'Periksa jawaban');
    expect(tester.widget<FilledButton>(check).onPressed, isNull, reason: 'belum memilih');
    await tap(tester, 'C');
    await tap(tester, 'B');
    await tester.tap(check);
    await tester.tap(check); // ketukan ganda sebelum layar digambar ulang
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget, reason: 'belum pindah soal');
    expect(find.text('Jawabanmu tepat!'), findsOneWidget);
    expect(find.textContaining('tindakanmu sendiri dengan nedha'), findsOneWidget);
    await tap(tester, 'C'); // sudah terkunci
    expect(find.text('Jawabanmu tepat!'), findsOneWidget);

    await tap(tester, 'Soal berikutnya');
    await answer(tester, 'A');
    expect(find.text('Apik tenan!'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    expect(progress().xp, 12 * 10 + 20);
  });

  testWidgets('U06 XP 10, 20, 20; terbaik 2/3; tinjauan sesuai sesi', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');

    await answer(tester, 'BBA');
    expect(find.text('Ayo coba lagi!'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
    expect(find.text('Pelajari lagi'), findsOneWidget);
    expect(progress().xp, 10);

    await tap(tester, 'Ulangi kuis');
    await answer(tester, 'BAA');
    expect(find.text('Lanjut ke misi 02'), findsOneWidget);
    expect(progress().xp, 20);

    await tap(tester, 'Ulangi latihan');
    await answer(tester, 'ABA');
    expect(find.text('+0'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.textContaining('Nilai terbaik 2/3'), findsOneWidget);
    expect(find.textContaining('misi ini tetap lulus'), findsOneWidget);
    expect(progress().xp, 20);

    await tap(tester, 'Tinjau jawaban');
    expect(find.byType(ReviewPage), findsOneWidget);
    for (final key in ['B', 'A', 'C']) {
      expect(find.text('Belum tepat. Jawabannya $key.'), findsOneWidget);
    }
    await tap(tester, 'Ulangi kuis');
    expect(find.text('1/3'), findsOneWidget);
    expect(progress().xp, 20, reason: 'meninjau tidak memberi XP');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Keluar dari kuis');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Lulus · 2/3'), findsOneWidget);
    expect(find.text('Tersedia · Lanjutkan latihan'), findsOneWidget);
  });

  testWidgets('kembali saat kuis: tetap belajar mempertahankan pilihan, keluar membuangnya', (
    tester,
  ) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    expect(find.byType(AppBottomNav), findsNothing);
    await tap(tester, 'B');
    await tap(tester, 'Periksa jawaban');
    await tap(tester, 'Soal berikutnya');
    await tap(tester, 'A');

    // Aplikasi sempat ke latar belakang.
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Tetap belajar');
    expect(find.text('2/3'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Periksa jawaban')).onPressed,
      isNotNull,
      reason: 'pilihan masih ada',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Keluar dari kuis');
    expect(find.byType(QuizPage), findsNothing);
    expect(progress().studyDates, isEmpty);
  });

  testWidgets('M13 lulus tidak menawarkan misi berikutnya', (tester) async {
    await open(tester, passed: 12);
    await openQuiz(tester, 'Aksara ba, tha, dan nga');
    await answer(tester, 'CBA');
    expect(find.text('Kembali ke beranda'), findsOneWidget);
    expect(progress().xp, 390);
  });

  testWidgets('soal aksara dibacakan sebagai ciri visual', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, passed: 6);
    await openQuiz(tester, 'Aksara Jawa');
    for (final (letter, glyph) in [('A', 'ꦤ'), ('B', 'ꦕ'), ('C', 'ꦲ')]) {
      expect(find.bySemanticsLabel('$letter, ${aksaraLabel(glyph)}'), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('U09 rentetan 1, 1, 2, lalu 0; target kosong lagi pada hari baru', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, tab: 'Beranda');
    void expectHome({required int streak, required int target}) {
      expect(find.bySemanticsLabel(RegExp('(^|\\n)$streak hari belajar beruntun')), findsOneWidget);
      expect(find.text('$target/1 kuis'), findsOneWidget);
    }

    Future<void> resume() async {
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    expectHome(streak: 0, target: 0);
    expect(find.text('Mulai belajar'), findsOneWidget);
    for (final letters in ['CCC', 'BAC']) {
      await submit('M01', letters);
      await tester.pumpAndSettle();
      expectHome(streak: 1, target: 1);
    }
    expect(find.text('Kata sehari-hari'), findsOneWidget, reason: 'rekomendasi menjadi M02');

    now = now.add(const Duration(days: 1));
    await resume();
    expectHome(streak: 1, target: 0);
    await submit('M01', 'CCC');
    await tester.pumpAndSettle();
    expectHome(streak: 2, target: 1);

    now = now.add(const Duration(days: 2));
    await resume();
    expectHome(streak: 0, target: 0);
    expect(find.bySemanticsLabel(RegExp('Selasa, sudah belajar')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Kamis, hari ini, belum belajar')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('target kosong saat tengah malam WIB tanpa membuka ulang aplikasi', (tester) async {
    now = DateTime.utc(2026, 12, 21, 16, 59); // 23.59 WIB
    await open(tester, passed: 1, tab: 'Beranda');
    expect(find.text('1/1 kuis'), findsOneWidget);
    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('0/1 kuis'), findsOneWidget);
  });

  testWidgets('U10 berhenti di 390 XP, level 8, tiga lencana; latihan tetap memenuhi target', (
    tester,
  ) async {
    await open(tester, passed: 12);
    await submit('M13', 'CBB');
    await tester.pumpAndSettle();
    expect(progress().xp, 380);
    await openQuiz(tester, 'Aksara ba, tha, dan nga');
    await answer(tester, 'CBA');
    expect(find.text('+10'), findsOneWidget);
    expect(progress().xp, 390);
    expect(progress().level, 8);
    expect(progress().badges, hasLength(3));

    now = now.add(const Duration(days: 1));
    await tap(tester, 'Ulangi latihan');
    await answer(tester, 'CBA');
    expect(find.text('+0'), findsOneWidget);
    expect(progress().xp, 390);
    expect(progress().reachedTargetAt(now), isTrue);

    await tap(tester, 'Kembali ke beranda');
    expect(find.text('Pilih latihan'), findsOneWidget);
    expect(find.text('390 XP'), findsOneWidget);
  });

  testWidgets('U11 putus sebelum tersimpan, buka ulang, lalu tercatat sekali', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    repository.failure = SubmitFailure.network; // putus di tengah kuis
    await answer(tester, 'BAA');
    expect(find.text('Menunggu sinkronisasi'), findsOneWidget);
    expect(find.textContaining('skor sementara 2/3'), findsOneWidget);
    await tap(tester, 'Kembali ke daftar misi');
    expect(progress().xp, 0);
    expect(find.text('Terkunci · Luluskan Misi 01 dulu'), findsOneWidget);
    await tap(tester, 'Salam dan sapaan');
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Mulai kuis')).onPressed,
      isNull,
      reason: 'kuis baru menunggu hasil lama',
    );

    await launch(tester);
    expect(find.byType(PendingCard), findsOneWidget);
    expect(find.text('Menunggu sinkronisasi'), findsOneWidget);
    repository.failure = null;
    repository.faults.add(Fault.responseLost); // tercatat, tetapi jawabannya hilang
    await tap(tester, 'Coba lagi');
    expect(find.text('Menunggu sinkronisasi'), findsOneWidget);
    await tester.pump(AttemptQueue.retryDelay); // coba lagi otomatis
    await tester.pumpAndSettle();
    expect(find.text('Menunggu sinkronisasi'), findsNothing);
    expect(find.text('20 XP'), findsOneWidget);
    expect(repository.attempts['a'], hasLength(1));
    expect(progress().studyDates, hasLength(1));
    expect(find.text('Kata sehari-hari'), findsOneWidget);
  });

  testWidgets('kuis baru butuh koneksi', (tester) async {
    await open(tester);
    repository.failure = SubmitFailure.network;
    await openQuiz(tester, 'Salam dan sapaan');
    expect(find.textContaining('Kuis baru butuh koneksi'), findsOneWidget);
    repository.failure = null;
    await tap(tester, 'Coba lagi');
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('N02 server lambat: status tampil dan kirim ganda dicegah', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    final hold = repository.hold = Completer<void>();
    for (final letter in ['B', 'A']) {
      await tap(tester, letter);
      await tap(tester, 'Periksa jawaban');
      await tap(tester, 'Soal berikutnya');
    }
    await tap(tester, 'C');
    final check = find.widgetWithText(FilledButton, 'Periksa jawaban');
    await tester.tap(check);
    await tester.tap(check);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Menyimpan…'), findsOneWidget);
    expect(repository.requests, 1);
    hold.complete();
    await tester.pumpAndSettle();
    await tap(tester, 'Lihat hasil');
    expect(find.text('+30'), findsOneWidget);
    expect(progress().xp, 30);
  });

  testWidgets('hasil yang terkirim belakangan mengubah layar hasil', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    repository.faults.add(Fault.requestLost);
    await answer(tester, 'BAC');
    expect(find.text('Kuismu selesai!'), findsOneWidget);
    await tap(tester, 'Coba lagi');
    expect(find.text('Apik tenan!'), findsOneWidget);
    expect(find.text('+30'), findsOneWidget);
  });

  testWidgets('versi materi ditolak: jelaskan, minta persetujuan, lalu buka materi', (
    tester,
  ) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    repository.failure = SubmitFailure.outdated;
    await answer(tester, 'BAC');
    expect(find.textContaining('sudah diperbarui'), findsOneWidget);
    await tap(tester, 'Buang dan ulangi kuis');
    await tap(tester, 'Simpan dulu');
    expect(find.textContaining('sudah diperbarui'), findsOneWidget);
    await tap(tester, 'Buang dan ulangi kuis');
    await tap(tester, 'Buang hasil');
    expect(find.byType(MissionPage), findsOneWidget);
    expect(find.text('Menunggu sinkronisasi'), findsNothing);
    expect(progress().xp, 0);
  });

  testWidgets('sesi berakhir: diminta masuk lagi', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    repository.failure = SubmitFailure.sessionExpired;
    await answer(tester, 'BAC');
    expect(find.textContaining('akun yang sama'), findsOneWidget);
    await tap(tester, 'Masuk lagi');
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('perangkat gagal menyimpan: layar bertahan dan bisa dicoba lagi', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    final container = ProviderScope.containerOf(tester.element(find.byType(QuizPage)));
    final store = container.read(pendingAttemptStoreProvider) as FlakyStore..broken = true;
    for (final letter in ['B', 'A', 'C']) {
      await tap(tester, letter);
      await tap(tester, 'Periksa jawaban');
      if (letter != 'C') await tap(tester, 'Soal berikutnya');
    }
    expect(find.textContaining('Hasil belum tersimpan di HP'), findsOneWidget);
    expect(repository.requests, 0);
    store.broken = false;
    await tap(tester, 'Coba simpan lagi');
    await tap(tester, 'Lihat hasil');
    expect(find.text('+30'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('layar belajar rapi di $width dp dengan teks 150%', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await open(tester, passed: 4, width: width, textScale: 1.5, tab: 'Beranda');
      await check();
      await tap(tester, 'Target harian');
      await tester.scrollUntilVisible(
        find.text('Lanjutkan misi 05'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await check();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppBottomNav.tabKey('Belajar')));
      await tester.pumpAndSettle();
      await check();
      await openQuiz(tester, 'Unggah-ungguh basa');
      await check();
      await tap(tester, 'C');
      await tap(tester, 'Periksa jawaban');
      expect(find.text('Belum tepat. Jawabannya A.'), findsOneWidget);
      await check();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await check();
      await tap(tester, 'Tetap belajar');
      await tap(tester, 'Soal berikutnya');
      repository.faults.add(Fault.requestLost);
      await answer(tester, 'BC');
      expect(find.text('Menunggu sinkronisasi'), findsOneWidget);
      await check();
      await tap(tester, 'Coba lagi');
      await check();
      await tester.scrollUntilVisible(
        find.text('Tinjau jawaban'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(tester, 'Tinjau jawaban');
      await check();
      semantics.dispose();
    });
  }
}
