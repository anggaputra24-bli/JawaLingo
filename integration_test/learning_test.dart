// U04-U08 dan N02 di perangkat dengan submitAttempt sungguhan di Firebase Emulator:
// flutter test integration_test/learning_test.dart -d emulator-5554
//
// Memakai satu akun baru dari awal sampai akhir, jadi urutan ujinya berarti.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jawalingo/app/bootstrap.dart';
import 'package:jawalingo/features/culture/presentation/article_page.dart';
import 'package:jawalingo/features/dictionary/presentation/word_page.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/learn/presentation/learn_page.dart';
import 'package:jawalingo/features/quiz/domain/progress.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initFirebase);

  Progress progress(WidgetTester tester) => container(tester).read(progressProvider).requireValue;

  Future<int> attemptCount() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final saved = await FirebaseFirestore.instance.collection('users/$userId/attempts').get();
    return saved.docs.length;
  }

  /// Menggulir layar terdepan sampai [label] ada, lalu mengetuknya.
  Future<void> open(WidgetTester tester, String label) async {
    if (find.text(label).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(label),
        150,
        scrollable: find
            .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .last,
      );
    }
    await tap(tester, label);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await launch(tester);
    await waitFor(tester, find.byType(NavigationBar));
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String letters) async {
    for (final (i, letter) in letters.split('').indexed) {
      final next = i == letters.length - 1 ? 'Lihat hasil' : 'Soal berikutnya';
      await open(tester, letter);
      await open(tester, 'Periksa jawaban');
      await waitFor(tester, find.text(next));
      await open(tester, next);
    }
  }

  testWidgets('U04 akun baru: M02 menyebut prasyarat, membaca M01 tidak menambah riwayat', (
    tester,
  ) async {
    await FirebaseAuth.instance.signOut();
    await openSignIn(tester);
    await register(tester, 'u04-${DateTime.now().millisecondsSinceEpoch}@example.com');
    await open(tester, 'Belajar');
    await open(tester, 'Kata sehari-hari');
    await waitFor(tester, find.textContaining('Luluskan Misi 01 dulu dengan minimal 2'));
    expect(find.text('Mulai kuis'), findsNothing);
    await open(tester, 'Buka Misi 01');
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Nuwun sewu.'), findsOneWidget);
    await back(tester);
    expect(find.byType(LearnPage), findsOneWidget);
    expect(progress(tester).xp, 0);
    expect(await attemptCount(), 0);
  });

  testWidgets('U06 XP 10, 20, 20; terbaik 2/3; M02 tetap terbuka', (tester) async {
    await openTab(tester, 'Belajar');
    await open(tester, 'Salam dan sapaan');
    await open(tester, 'Mulai kuis');
    for (final (letters, delta, total, again) in [
      ('BBA', '+10', 10, 'Ulangi kuis'),
      ('BAA', '+10', 20, 'Ulangi latihan'),
      ('ABA', '+0', 20, 'Tinjau jawaban'),
    ]) {
      await waitFor(tester, find.text('1/3'));
      await answer(tester, letters);
      await waitFor(tester, find.text(delta));
      expect(progress(tester).xp, total);
      await open(tester, again);
    }
    for (final key in ['B', 'A', 'C']) {
      expect(find.text('Belum tepat. Jawabannya $key.', skipOffstage: false), findsOneWidget);
    }
    expect(progress(tester).bestScores['M01'], 2);
    expect(progress(tester).isPassed('M01'), isTrue);
    expect(await attemptCount(), 3);
  });

  testWidgets('U05 M05-Q02: C diganti B, Periksa dua kali, skor bertambah sekali', (tester) async {
    await openTab(tester, 'Belajar');
    final repository = container(tester).read(progressRepositoryProvider);
    for (final missionId in ['M02', 'M03', 'M04']) {
      await submitTo(tester, repository, missionId, 3, DateTime.now());
    }
    await tester.pumpAndSettle();
    await open(tester, 'Unggah-ungguh basa');
    await waitFor(tester, find.text('Mulai kuis'));
    await open(tester, 'Mulai kuis');
    await waitFor(tester, find.text('1/3'));
    await open(tester, 'B'); // salah
    await open(tester, 'Periksa jawaban');
    await open(tester, 'Soal berikutnya');

    await open(tester, 'C');
    await open(tester, 'B');
    final check = find.widgetWithText(FilledButton, 'Periksa jawaban');
    await tester.ensureVisible(check);
    await tester.pumpAndSettle();
    await tester.tap(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Jawabanmu tepat!'), findsOneWidget);
    expect(find.textContaining('tindakanmu sendiri dengan nedha'), findsOneWidget);
    await open(tester, 'Soal berikutnya');
    await answer(tester, 'A'); // salah
    await waitFor(tester, find.text('+10'));
    expect(progress(tester).bestScores['M05'], 1);
  });

  testWidgets('U07 cari " NEDHA ", detail, kembali, lalu "xyzxyz"', (tester) async {
    await openTab(tester, 'Kamus');
    await tester.enterText(find.byType(TextField), ' NEDHA ');
    await tester.pumpAndSettle();
    await open(tester, 'Makan');
    expect(find.byType(WordPage), findsOneWidget);
    expect(find.text('Kula sampun nedha.'), findsOneWidget);
    await back(tester);
    expect(find.text(' NEDHA '), findsOneWidget);
    await enter(tester, find.byType(TextField), 'xyzxyz');
    await tester.pumpAndSettle();
    expect(find.text('Kata belum tersedia'), findsOneWidget);
    await open(tester, 'Hapus pencarian');
    expect(find.text('Daftar kata'), findsOneWidget);
  });

  testWidgets('U08 tiga bacaan dan enam istilah; posisi baca pulih', (tester) async {
    await openTab(tester, 'Budaya');
    double offset() => tester
        .state<ScrollableState>(
          find.descendant(of: find.byType(ArticlePage), matching: find.byType(Scrollable)).first,
        )
        .position
        .pixels;
    for (final (article, terms) in [
      ('Batik tulis', ['Canting', 'Lilin batik']),
      ('Wayang kulit', ['Dalang', 'Wayang']),
      ('Gamelan', ['Gong', 'Kendang']),
    ]) {
      await open(tester, article);
      for (final term in terms) {
        await tester.ensureVisible(find.text(term).last);
        await tester.pumpAndSettle();
        final before = offset();
        await open(tester, term);
        expect(find.text('ISTILAH BUDAYA'), findsOneWidget);
        await open(tester, 'Kembali ke bacaan');
        expect(offset(), before);
      }
      await back(tester);
    }
  });

  testWidgets('N02 sepuluh pencarian, paling sedikit 9 di bawah 300 ms', (tester) async {
    await openTab(tester, 'Kamus');
    final times = <String, int>{};
    for (final word in [
      'makan', 'nedha', 'dhahar', 'griya', 'toya', //
      'maos', 'abrit', 'gong', 'a', 'xyzxyz',
    ]) {
      final watch = Stopwatch()..start();
      await tester.enterText(find.byType(TextField), word);
      await tester.pump();
      times[word] = watch.elapsedMilliseconds;
      expect(
        find.text(word == 'xyzxyz' ? 'Kata belum tersedia' : 'Hasil pencarian'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    }
    // ignore: avoid_print
    print('N02 ms: $times');
    expect(times.values.where((ms) => ms < 300).length, greaterThanOrEqualTo(9));
  });
}
