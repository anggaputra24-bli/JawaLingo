import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:jawalingo/core/aksara.dart';
import 'package:jawalingo/core/clock.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/auth_repository.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/auth/presentation/sign_in_page.dart';
import 'package:jawalingo/features/auth/presentation/welcome_page.dart';
import 'package:jawalingo/features/culture/presentation/article_page.dart';
import 'package:jawalingo/features/culture/presentation/culture_page.dart';
import 'package:jawalingo/features/dictionary/presentation/dictionary_page.dart';
import 'package:jawalingo/features/dictionary/presentation/word_page.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/profile/presentation/delete_account_page.dart';
import 'package:jawalingo/features/profile/presentation/profile_page.dart';
import 'package:jawalingo/features/profile/presentation/settings_page.dart';
import 'package:jawalingo/features/quiz/data/attempt_queue.dart';
import 'package:jawalingo/features/quiz/domain/attempt.dart';
import 'package:jawalingo/features/quiz/domain/progress_repository.dart';
import 'package:jawalingo/features/quiz/presentation/review_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'domain/progress_test.dart' show senin;
import 'support/fake_auth_repository.dart';
import 'support/fake_progress_repository.dart';

const raka = Profile(userId: 'a', displayName: 'Raka', onboardingDone: true, email: 'a@email.com');
const sari = Profile(userId: 'b', displayName: 'Sari', onboardingDone: true, email: 'b@email.com');

void main() {
  late FakeAuthRepository auth;
  late FakeProgressRepository repository;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    auth = FakeAuthRepository(profile: raka);
    auth.accounts.addAll({raka.email: raka, sari.email: sari});
    repository = FakeProgressRepository();
  });

  Attempt attempt(String userId, String missionId, String letters, {DateTime? at}) => Attempt(
    attemptId: '$userId-$missionId-$letters',
    missionId: missionId,
    version: 1,
    answers: {for (var i = 0; i < 3; i++) '$missionId-Q0${i + 1}': letters[i]},
    finishedAt: at ?? senin,
  );

  Future<void> open(
    WidgetTester tester, {
    String? tab,
    double width = 390,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          progressRepositoryProvider.overrideWithValue(repository),
          contentProvider.overrideWith((ref) => testContent),
          clockProvider.overrideWithValue(() => senin),
        ],
        child: const JawalingoApp(),
      ),
    );
    await tester.pumpAndSettle();
    if (tab != null) {
      await tester.tap(find.byKey(AppBottomNav.tabKey(tab)));
      await tester.pumpAndSettle();
    }
  }

  /// Menggulir daftar terdepan sampai [label] terlihat, lalu mengetuknya.
  Future<void> tap(WidgetTester tester, String label) async {
    if (find.text(label).hitTestable().evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(label),
        150,
        scrollable: find
            .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .last,
      );
      await tester.ensureVisible(find.text(label).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  double scrollOffset(WidgetTester tester, Type page) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(page),
              matching: find.byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              ),
            )
            .first,
      )
      .position
      .pixels;

  Future<void> signIn(WidgetTester tester, String email) async {
    if (find.byType(WelcomePage).evaluate().isNotEmpty) await tap(tester, 'Mulai');
    await tester.enterText(find.byType(TextField).at(0), email);
    await tester.enterText(find.byType(TextField).at(1), 'rahasia1');
    await tap(tester, 'Masuk');
  }

  testWidgets('U07 cari " NEDHA ", buka detail, kembali, lalu "xyzxyz"', (tester) async {
    await open(tester, tab: 'Kamus');
    await tester.enterText(find.byType(TextField), ' NEDHA ');
    await tester.pumpAndSettle();
    expect(find.text('Hasil pencarian'), findsOneWidget);
    expect(find.text('ꦩꦔꦤ꧀  ·  ꦤꦼꦝ'), findsOneWidget);
    await tap(tester, 'Krama');
    expect(find.text('ꦤꦼꦝ'), findsOneWidget);
    await tap(tester, 'Semua');
    await tap(tester, 'Makan');
    expect(find.byType(WordPage), findsOneWidget);
    for (final text in ['Mangan', 'Nedha', 'Dhahar', 'Kula sampun nedha.', 'Saya sudah makan.']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.textContaining('Gunakan dhahar saat menghormati'), findsOneWidget);
    for (final aksara in ['ꦩꦔꦤ꧀', 'ꦤꦼꦝ', 'ꦝꦲꦂ']) {
      expect(find.text(aksara), findsOneWidget);
    }
    expect(find.textContaining('menunggu tinjauan'), findsOneWidget);

    await back(tester);
    expect(find.text(' NEDHA '), findsOneWidget);
    expect(find.text('Hasil pencarian'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyzxyz');
    await tester.pumpAndSettle();
    expect(find.text('Kata belum tersedia'), findsOneWidget);
    await tap(tester, 'Hapus pencarian');
    expect(find.text('Daftar kata'), findsOneWidget);
    expect(find.text('Air'), findsOneWidget);
  });

  testWidgets('kembali dari detail memulihkan penyaring dan posisi gulir', (tester) async {
    await open(tester, tab: 'Kamus');
    await tap(tester, 'Krama');
    await tester.scrollUntilVisible(
      find.text('Maos'),
      200,
      scrollable: find
          .descendant(of: find.byType(DictionaryPage), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    final offset = scrollOffset(tester, DictionaryPage);
    expect(offset, greaterThan(300));

    for (final leave in [() => back(tester), () => tap(tester, 'Kembali ke kamus')]) {
      await tester.tap(find.text('Maos'));
      await tester.pumpAndSettle();
      expect(find.byType(WordPage), findsOneWidget);
      await leave();
      expect(find.byType(WordPage), findsNothing);
      expect(scrollOffset(tester, DictionaryPage), offset);
      expect(find.text('Maos').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('U08 tiga bacaan, enam istilah, posisi baca pulih', (tester) async {
    await open(tester, tab: 'Budaya', width: 320, textScale: 1.5);
    for (final (article, terms) in [
      ('Batik tulis', ['Canting', 'Lilin batik']),
      ('Wayang kulit', ['Dalang', 'Wayang']),
      ('Gamelan', ['Gong', 'Kendang']),
    ]) {
      await tap(tester, article);
      expect(find.byType(ArticlePage), findsOneWidget);
      expect(find.textContaining('Sumber:'), findsOneWidget);
      for (final term in terms) {
        await tester.ensureVisible(find.text(term));
        await tester.pumpAndSettle();
        final offset = scrollOffset(tester, ArticlePage);
        expect(offset, greaterThan(0));
        await tap(tester, term);
        expect(find.text('ISTILAH BUDAYA'), findsOneWidget);
        await tap(tester, 'Kembali ke bacaan');
        expect(scrollOffset(tester, ArticlePage), offset);
      }
      await back(tester);
      expect(find.byType(CulturePage), findsOneWidget);
    }
  });

  testWidgets('20 aksara: urut, dan huruf yang diketuk tampil besar', (tester) async {
    expect(
      aksaraNglegena.map((letter) => letter.$2).join(' '),
      'ha na ca ra ka da ta sa wa la pa dha ja ya nya ma ga ba tha nga',
    );
    await open(tester, tab: 'Budaya');
    await tap(tester, 'Kenali 20 aksara Jawa');
    expect(find.text('Huruf ke-1 dari 20'), findsOneWidget);
    for (final (glyph, sound) in aksaraNglegena.skip(1)) {
      expect(find.text(glyph, skipOffstage: false), findsOneWidget, reason: sound);
    }
    await tap(tester, 'dha');
    expect(find.text('Huruf ke-12 dari 20', skipOffstage: false), findsOneWidget);
    expect(find.text('ꦝ', skipOffstage: false), findsNWidgets(2), reason: 'di kartu dan di tabel');
  });

  testWidgets('angka Jawa: sepuluh angka, dan contohnya diapit pada pangkat', (tester) async {
    for (final (glyph, digit) in angkaJawa) {
      expect(glyph.runes.single, 0xA9D0 + int.parse(digit));
    }
    expect(angkaJawa.toSet(), hasLength(10));
    expect(tulisAngkaJawa(2006), '꧇꧒꧐꧐꧖꧇');

    await open(tester, tab: 'Budaya');
    await tap(tester, 'Kenali angka Jawa');
    await tap(tester, '8');
    expect(find.text('꧘', skipOffstage: false), findsNWidgets(2), reason: 'di kartu dan di tabel');
    await tester.scrollUntilVisible(find.text('꧇꧒꧘꧇'), 100);
    expect(find.text('Umuré 28 tahun'), findsOneWidget);
  });

  testWidgets('kuis budaya menjelaskan prasyarat jika M08 terkunci', (tester) async {
    await open(tester, tab: 'Budaya');
    await tap(tester, 'Batik tulis');
    await tap(tester, 'Coba kuis budaya');
    expect(find.textContaining('Luluskan Misi 07 dulu'), findsOneWidget);
    await back(tester);
    expect(find.byType(ArticlePage), findsOneWidget);
  });

  testWidgets('U03 ubah nama A, keluar, masuk sebagai B, batal lalu hapus B', (tester) async {
    await repository.submitAttempt('a', attempt('a', 'M01', 'BAC'));
    await open(tester, tab: 'Profil');
    expect(find.text('Level 1  ·  30 XP'), findsOneWidget);
    await tap(tester, 'Pengaturan akun');
    await tester.enterText(find.byType(TextField).first, '   ');
    await tap(tester, 'Simpan perubahan');
    expect(find.text('Nama belum diisi.'), findsOneWidget);
    expect(auth.calls, isEmpty);
    await tester.enterText(find.byType(TextField).first, ' Raka Putra ');
    await tap(tester, 'Simpan perubahan');
    expect(auth.accounts[raka.email]!.displayName, 'Raka Putra');

    await tap(tester, 'Keluar dari akun');
    await tap(tester, 'Batal');
    expect(find.byType(SettingsPage), findsOneWidget);
    await tap(tester, 'Keluar dari akun');
    await tap(tester, 'Keluar');
    expect(find.byType(WelcomePage), findsOneWidget);

    await signIn(tester, sari.email);
    expect(find.text('Halo, Sari!'), findsOneWidget);
    expect(find.text('0 XP'), findsOneWidget);
    await tester.tap(find.byKey(AppBottomNav.tabKey('Profil')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Raka'), findsNothing);
    await tap(tester, 'Riwayat belajar');
    expect(find.text('Belum ada riwayat'), findsOneWidget);
    await back(tester);

    await tap(tester, 'Pengaturan akun');
    await tap(tester, 'Hapus akun');
    await tap(tester, 'Batal');
    expect(find.byType(SettingsPage), findsOneWidget);
    await tap(tester, 'Hapus akun');
    await tap(tester, 'Hapus akun');
    expect(find.byType(DeleteAccountPage), findsOneWidget);
    await tap(tester, 'Batal');
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(auth.accounts, contains(sari.email));

    await tap(tester, 'Pengaturan akun');
    await tap(tester, 'Hapus akun');
    await tap(tester, 'Hapus akun');
    await tap(tester, 'Hapus permanen');
    expect(find.text('Kata sandi belum diisi.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'rahasia1');
    await tap(tester, 'Hapus permanen');
    expect(find.byType(SignInPage), findsOneWidget);
    expect(auth.accounts, isNot(contains(sari.email)));

    await signIn(tester, raka.email);
    expect(find.text('Halo, Raka Putra!'), findsOneWidget);
    expect(find.text('30 XP'), findsOneWidget);
  });

  testWidgets('keluar ditahan sampai hasil tertunda terkirim', (tester) async {
    repository.failure = SubmitFailure.network;
    await PendingAttemptStore().write('a', attempt('a', 'M01', 'BAC'));
    await open(tester, tab: 'Profil');
    await tap(tester, 'Pengaturan akun');
    await tap(tester, 'Keluar dari akun');
    expect(find.text('Hasil kuis belum terkirim'), findsOneWidget);
    await tap(tester, 'Kirim lalu keluar');
    expect(find.textContaining('Kamu belum keluar'), findsOneWidget);
    expect(auth.calls, isEmpty);
    expect(await PendingAttemptStore().read('a'), isNotNull);

    repository.failure = null;
    await tap(tester, 'Keluar dari akun');
    await tap(tester, 'Kirim lalu keluar');
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(repository.progressOf('a').xp, 30);
    expect(await PendingAttemptStore().read('a'), isNull);
  });

  testWidgets('penghapusan gagal di tengah: ada status dan bisa dilanjutkan', (tester) async {
    auth.profile = const Profile(
      userId: 'a',
      displayName: '',
      onboardingDone: true,
      email: 'a@email.com',
      deleting: true,
    );
    await open(tester);
    expect(find.text('Penghapusan belum selesai'), findsOneWidget);
    await back(tester);
    expect(find.byType(DeleteAccountPage), findsOneWidget);

    auth.failure = AuthFailure.deletionIncomplete;
    await tester.enterText(find.byType(TextField), 'rahasia1');
    await tap(tester, 'Lanjutkan penghapusan');
    expect(find.textContaining('belum terhapus seluruhnya'), findsOneWidget);
    auth.failure = null;
    await tap(tester, 'Lanjutkan penghapusan');
    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('riwayat membuka jawaban percobaan itu', (tester) async {
    await repository.submitAttempt(
      'a',
      attempt('a', 'M01', 'BBA', at: senin.subtract(const Duration(days: 7))),
    );
    await repository.submitAttempt('a', attempt('a', 'M01', 'BAC'));
    await open(tester, tab: 'Profil');
    await tap(tester, 'Riwayat belajar');
    expect(find.text('Minggu ini'), findsOneWidget);
    expect(find.text('Sebelumnya'), findsOneWidget);
    expect(find.text('Misi 01  ·  3/3 benar  ·  +20 XP'), findsOneWidget);
    await tap(tester, 'Misi 01  ·  1/3 benar  ·  +10 XP');
    expect(find.byType(ReviewPage), findsOneWidget);
    expect(find.text('Jawabanmu tepat!'), findsOneWidget);
    expect(find.text('Belum tepat. Jawabannya C.'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('kamus, budaya, dan profil rapi di $width dp dengan teks 150%', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await repository.submitAttempt('a', attempt('a', 'M01', 'BAC'));
      await open(tester, tab: 'Kamus', width: width, textScale: 1.5);
      await check();
      await tester.enterText(find.byType(TextField), 'ma');
      await tester.pumpAndSettle();
      await check();
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      // Teks yang separuh tertutup menu bawah tidak bisa diukur kontrasnya.
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await check();
      await tap(tester, 'Hapus pencarian');
      await tap(tester, 'Akan');
      await check();
      await back(tester);
      await tester.drag(find.byType(ListView).last, const Offset(0, 5000));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Budaya'));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Budaya')).selected, isTrue);
      await tester.tap(find.byKey(AppBottomNav.tabKey('Budaya')));
      await tester.pumpAndSettle();
      await check();
      await tap(tester, 'Wayang kulit');
      await check();
      await back(tester);
      await tap(tester, 'Kenali 20 aksara Jawa');
      await check();
      await tap(tester, 'nga');
      await check();
      await back(tester);
      await tap(tester, 'Kenali angka Jawa');
      await check();
      await tap(tester, '0');
      await check();
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await check();
      await tester.drag(find.byType(ListView), const Offset(0, 4000));
      await tester.pumpAndSettle();
      await back(tester);
      await tester.tap(find.byKey(AppBottomNav.tabKey('Profil')));
      await tester.pumpAndSettle();
      await check();
      for (final page in ['Lihat semua', 'Riwayat belajar', 'Pengaturan akun']) {
        await tap(tester, page);
        await check();
        if (page != 'Pengaturan akun') await back(tester);
      }
      await tap(tester, 'Hapus akun');
      await check();
      await tap(tester, 'Hapus akun');
      await check();
      semantics.dispose();
    });
  }
}
