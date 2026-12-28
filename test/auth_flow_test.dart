import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/auth_repository.dart';
import 'package:jawalingo/features/auth/domain/auth_validation.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/auth/presentation/sign_in_page.dart';
import 'package:jawalingo/features/auth/presentation/sign_up_page.dart';
import 'package:jawalingo/features/auth/presentation/welcome_page.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/onboarding/presentation/onboarding_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_progress_repository.dart';

void main() {
  late FakeAuthRepository repository;
  setUp(() => repository = FakeAuthRepository());

  Future<void> open(
    WidgetTester tester, {
    double width = 390,
    double textScale = 1,
    bool settle = true,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          progressRepositoryProvider.overrideWithValue(FakeProgressRepository()),
          contentProvider.overrideWith((ref) => testContent),
        ],
        child: const JawalingoApp(),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder field(int index) => find.byType(TextField).at(index);

  Future<void> openSignIn(WidgetTester tester) async {
    await open(tester);
    await tap(tester, 'Mulai');
  }

  group('validasi', () {
    test('nama 2-30 karakter tanpa menghitung spasi tepi', () {
      for (final name in ['', '   ', ' R ', 'x' * 31]) {
        expect(validateName(name), isNotNull, reason: '"$name"');
      }
      for (final name in ['Al', '  Raka  ', 'x' * 30]) {
        expect(validateName(name), isNull, reason: '"$name"');
      }
    });

    test('email dan sandi', () {
      for (final email in ['', 'raka', 'raka@', 'raka@email', 'ra ka@email.com']) {
        expect(validateEmail(email), isNotNull, reason: email);
      }
      expect(validateEmail(' raka@email.com '), isNull);
      expect(validateNewPassword('12345'), isNotNull);
      expect(validateNewPassword('123456'), isNull);
      expect(validateConfirmation('rahasia', 'rahasi'), isNotNull);
      expect(validateConfirmation('rahasia', 'rahasia'), isNull);
    });
  });

  testWidgets('daftar: konfirmasi salah ditolak, lalu Lewati membuka Beranda', (tester) async {
    await openSignIn(tester);
    await tap(tester, 'Buat akun baru');
    await tester.enterText(field(0), '  Raka  ');
    await tester.enterText(field(1), 'raka@email.com');
    await tester.enterText(field(2), 'rahasia1');
    await tester.enterText(field(3), 'rahasia2');
    await tap(tester, 'Daftar');
    expect(find.text('Kata sandi tidak sama.'), findsOneWidget);
    expect(repository.calls, isEmpty);

    await tester.enterText(field(3), 'rahasia1');
    await tap(tester, 'Daftar');
    expect(find.byType(OnboardingPage), findsOneWidget);

    await tap(tester, 'Lewati');
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(repository.calls.last, 'onboarding baru');
  });

  testWidgets('Ayo belajar di pengenalan juga membuka Beranda', (tester) async {
    repository.profile = const Profile(userId: 'a', displayName: 'Raka', onboardingDone: false);
    await open(tester);
    await tap(tester, 'Ayo belajar');
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(repository.calls, ['onboarding a']);
  });

  testWidgets('gagal masuk memberi pesan umum dan mempertahankan email', (tester) async {
    await openSignIn(tester);
    repository.failure = AuthFailure.wrongCredentials;
    await tester.enterText(field(0), 'raka@email.com');
    await tester.enterText(field(1), 'keliru');
    await tap(tester, 'Masuk');
    expect(
      find.text('Belum bisa masuk. Periksa email dan kata sandi, lalu coba lagi.'),
      findsOneWidget,
    );
    expect(find.text('raka@email.com'), findsOneWidget);

    repository.failure = null;
    await tap(tester, 'Masuk');
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('sandi bisa ditampilkan lalu disembunyikan lagi', (tester) async {
    final semantics = tester.ensureSemantics();
    await openSignIn(tester);
    bool hidden() => tester.widget<TextField>(field(1)).obscureText;
    await tester.enterText(field(1), 'rahasia1');
    expect(hidden(), isTrue, reason: 'awalnya tersembunyi');
    expect(find.bySemanticsLabel(RegExp('Kata sandi')), findsWidgets);

    await tester.tap(find.byTooltip('Tampilkan sandi'));
    await tester.pumpAndSettle();
    expect(hidden(), isFalse);
    expect(find.text('rahasia1'), findsOneWidget, reason: 'isinya tidak hilang');

    await tester.tap(find.byTooltip('Sembunyikan sandi'));
    await tester.pumpAndSettle();
    expect(hidden(), isTrue);
    semantics.dispose();
  });

  testWidgets('ketukan ganda hanya mengirim satu permintaan', (tester) async {
    await openSignIn(tester);
    repository.pending = Completer();
    await tester.enterText(field(0), 'raka@email.com');
    await tester.enterText(field(1), 'rahasia1');
    // Dua ketukan sebelum layar sempat digambar ulang.
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Memproses…'), findsOneWidget);
    expect(repository.calls, ['signIn raka@email.com']);
    repository.pending!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('panduan bisa dibaca sebelum masuk dan mengarah ke halaman masuk', (tester) async {
    await openSignIn(tester);
    await tap(tester, 'Lihat panduan belajar');
    expect(find.text('Cara belajar'), findsOneWidget);
    await tap(tester, 'Pilih misi');
    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('Pilih misi di panduan membuka Belajar jika sudah masuk', (tester) async {
    repository.profile = const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true);
    await open(tester);
    GoRouter.of(tester.element(find.byType(AppBottomNav))).push('/panduan');
    await tester.pumpAndSettle();
    await tap(tester, 'Pilih misi');
    expect(find.text('Sinau basa'), findsOneWidget);
  });

  testWidgets('lupa sandi menampilkan pesan netral lalu kembali ke halaman masuk', (tester) async {
    await openSignIn(tester);
    await tap(tester, 'Lupa kata sandi?');
    await tester.enterText(field(0), 'bukan-email');
    await tap(tester, 'Kirim tautan');
    expect(repository.calls, isEmpty);
    await tester.enterText(field(0), 'raka@email.com');
    await tap(tester, 'Kirim tautan');
    expect(
      find.text(
        'Jika email terdaftar, kamu akan menerima petunjuk untuk membuat kata sandi baru. '
        'Cek juga folder spam.',
      ),
      findsOneWidget,
    );
    await tap(tester, 'Gunakan email lain');
    expect(find.text('raka@email.com'), findsOneWidget);
    await tap(tester, 'Kirim tautan');
    await tap(tester, 'Kembali ke halaman masuk');
    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('sesi lama langsung ke Beranda; keluar kembali ke pembuka', (tester) async {
    repository.profile = const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true);
    await open(tester);
    expect(find.byType(AppBottomNav), findsOneWidget);
    GoRouter.of(tester.element(find.byType(AppBottomNav))).push('/pengaturan');
    await tester.pumpAndSettle();
    await tap(tester, 'Keluar dari akun');
    await tap(tester, 'Keluar');
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('server tidak menjawab: setelah 10 detik ada pesan dan bisa dicoba lagi', (
    tester,
  ) async {
    const message = 'Server belum terjangkau. Periksa koneksimu, lalu coba lagi.';
    repository
      ..profile = const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true)
      ..profileHangs = true;
    await open(tester, settle: false);
    await tester.pump(const Duration(seconds: 9));
    expect(find.text(message), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(message), findsOneWidget);

    repository.profileHangs = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('profil gagal dimuat: ada pesan dan tombol coba lagi', (tester) async {
    repository
      ..profile = const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true)
      ..profileError = AuthFailure.network;
    await open(tester);
    expect(find.text('Data akunmu belum bisa dimuat.'), findsOneWidget);
    repository.profileError = null;
    await tap(tester, 'Coba lagi');
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('halaman akun rapi di $width dp dengan teks 150%', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> check(Type page) async {
        expect(find.byType(page), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await open(tester, width: width, textScale: 1.5);
      await check(WelcomePage);
      await tap(tester, 'Mulai');
      await tap(tester, 'Masuk'); // memunculkan pesan kesalahan kolom
      await check(SignInPage);
      await tap(tester, 'Buat akun baru');
      await tap(tester, 'Daftar');
      await check(SignUpPage);
      await tester.enterText(field(0), 'Raka');
      await tester.enterText(field(1), 'raka@email.com');
      await tester.enterText(field(2), 'rahasia1');
      await tester.enterText(field(3), 'rahasia1');
      await tap(tester, 'Daftar');
      await check(OnboardingPage);
      semantics.dispose();
    });
  }
}
