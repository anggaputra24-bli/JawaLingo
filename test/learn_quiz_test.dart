import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/core/aksara.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/learn/presentation/learn_page.dart';
import 'package:jawalingo/features/learn/presentation/mission_page.dart';
import 'package:jawalingo/features/quiz/data/progress_repository.dart';
import 'package:jawalingo/features/quiz/domain/attempt.dart';
import 'package:jawalingo/features/quiz/domain/progress.dart';
import 'package:jawalingo/features/quiz/presentation/quiz_page.dart';
import 'package:jawalingo/features/quiz/presentation/review_page.dart';
import 'package:material_ui/material_ui.dart';

import 'domain/progress_test.dart' show senin;
import 'support/fake_auth_repository.dart';

const keys = {
  'M01': 'BAC', 'M02': 'BAC', 'M03': 'CAB', 'M04': 'BAC', //
  'M05': 'ABC', 'M06': 'ABC', 'M07': 'CAB', 'M08': 'ABC',
};

void main() {
  late MemoryProgressRepository repository;
  late ProviderContainer container;
  setUp(() => repository = MemoryProgressRepository());

  Progress progress() => container.read(progressProvider).requireValue;

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Membuka tab Belajar dengan [passed] misi pertama sudah lulus sempurna.
  Future<void> open(
    WidgetTester tester, {
    int passed = 0,
    double width = 390,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            profile: const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true),
          ),
        ),
        progressRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final content = (await tester.runAsync(() => container.read(contentProvider.future)))!;
    for (final MapEntry(key: missionId, value: answers) in keys.entries.take(passed)) {
      await repository.submitAttempt(
        'a',
        Attempt(
          attemptId: missionId,
          missionId: missionId,
          version: 1,
          answers: {for (var i = 0; i < 3; i++) '$missionId-Q0${i + 1}': answers[i]},
          finishedAt: senin,
        ),
        content.questionsOf(missionId),
      );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const JawalingoApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belajar').last);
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
      await tap(tester, i == letters.length - 1 ? 'Lihat hasil' : 'Lanjut');
    }
  }

  testWidgets('U04 M02 menyebut prasyarat; membaca materi tidak menambah progres', (tester) async {
    await open(tester);
    expect(find.text('Luluskan Misi 01 dulu'), findsOneWidget);
    expect(find.text('MISI 01 / TERSEDIA'), findsOneWidget);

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
    await tap(tester, 'Lanjut');

    final check = find.widgetWithText(FilledButton, 'Periksa jawaban');
    expect(tester.widget<FilledButton>(check).onPressed, isNull, reason: 'belum memilih');
    await tap(tester, 'C');
    await tap(tester, 'B');
    await tester.tap(check);
    await tester.tap(check); // ketukan ganda sebelum layar digambar ulang
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget, reason: 'belum pindah soal');
    expect(find.text('Bener! Jawabanmu tepat.'), findsOneWidget);
    expect(find.textContaining('tindakanmu sendiri dengan nedha'), findsOneWidget);
    await tap(tester, 'C'); // sudah terkunci
    expect(find.text('Bener! Jawabanmu tepat.'), findsOneWidget);

    await tap(tester, 'Lanjut');
    await answer(tester, 'A');
    expect(find.text('Apik tenan!'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    expect(progress().xp, 12 * 10 + 20);
  });

  testWidgets('U06 XP 10, 20, 20; terbaik 2/3; tinjauan sesuai sesi', (tester) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');

    await answer(tester, 'BBA');
    expect(find.text('Coba lagi, yuk!'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
    expect(find.text('Pelajari lagi'), findsOneWidget);
    expect(progress().xp, 10);

    await tap(tester, 'Ulangi kuis');
    await answer(tester, 'BAA');
    expect(find.text('Lanjut ke Misi 02'), findsOneWidget);
    expect(progress().xp, 20);

    await tap(tester, 'Ulangi kuis');
    await answer(tester, 'ABA');
    expect(find.text('+0'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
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
    expect(find.text('MISI 01 / LULUS'), findsOneWidget);
    expect(find.text('MISI 02 / TERSEDIA'), findsOneWidget);
  });

  testWidgets('kembali saat kuis: tetap belajar mempertahankan pilihan, keluar membuangnya', (
    tester,
  ) async {
    await open(tester);
    await openQuiz(tester, 'Salam dan sapaan');
    expect(find.byType(NavigationBar), findsNothing);
    await tap(tester, 'B');
    await tap(tester, 'Periksa jawaban');
    await tap(tester, 'Lanjut');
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

  testWidgets('M08 lulus tidak menawarkan misi berikutnya', (tester) async {
    await open(tester, passed: 7);
    await openQuiz(tester, 'Jelajah budaya');
    await answer(tester, 'ABC');
    expect(find.text('Kembali ke daftar misi'), findsOneWidget);
    expect(progress().xp, 240);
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

  for (final width in [320.0, 430.0]) {
    testWidgets('layar belajar rapi di $width dp dengan teks 150%', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      await open(tester, passed: 4, width: width, textScale: 1.5);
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
      await tap(tester, 'Lanjut');
      await answer(tester, 'BC');
      await check();
      await tap(tester, 'Tinjau jawaban');
      await check();
      semantics.dispose();
    });
  }
}
