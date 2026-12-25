// Langkah bersama untuk uji penerimaan dengan Firebase Emulator.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/features/auth/presentation/sign_in_page.dart';
import 'package:jawalingo/features/auth/presentation/welcome_page.dart';
import 'package:jawalingo/features/onboarding/presentation/onboarding_page.dart';
import 'package:material_ui/material_ui.dart';

/// Menunggu jaringan sungguhan sampai [finder] muncul.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
  expect(finder, findsOneWidget);
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  // Papan ketik bisa masih bergerak dan menutupi tombolnya.
  for (var i = 0; i < 30; i++) {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    if (target.hitTestable().evaluate().isNotEmpty) break;
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.tap(target);
  await tester.pump();
}

Future<void> fill(WidgetTester tester, List<String> values) async {
  for (final (i, value) in values.indexed) {
    await tester.enterText(find.byType(TextField).at(i), value);
  }
  await tester.pump();
}

/// Membuka aplikasi dari awal, seperti setelah ditutup.
Future<void> launch(WidgetTester tester, {List<Override> overrides = const []}) => tester
    .pumpWidget(ProviderScope(key: UniqueKey(), overrides: overrides, child: const JawalingoApp()));

Future<void> openSignIn(WidgetTester tester, {List<Override> overrides = const []}) async {
  await launch(tester, overrides: overrides);
  await waitFor(tester, find.text('Mulai'));
  await tap(tester, 'Mulai');
  await waitFor(tester, find.byType(SignInPage));
}

Future<void> register(WidgetTester tester, String email) async {
  await tap(tester, 'Buat akun baru');
  await waitFor(tester, find.text('Daftar'));
  await fill(tester, ['  Raka  ', email, 'rahasia1', 'rahasia1']);
  await tap(tester, 'Daftar');
  await waitFor(tester, find.byType(OnboardingPage));
  await tap(tester, 'Lewati');
  await waitFor(tester, find.byType(NavigationBar));
}

Future<void> signOut(WidgetTester tester) async {
  await tap(tester, 'Profil');
  await tester.pumpAndSettle();
  await waitFor(tester, find.text('Pengaturan akun'));
  await tap(tester, 'Pengaturan akun');
  await waitFor(tester, find.text('Keluar dari akun'));
  await tap(tester, 'Keluar dari akun');
  await waitFor(tester, find.text('Keluar dari akun?'));
  await tap(tester, 'Keluar');
  await waitFor(tester, find.byType(WelcomePage));
  await waitFor(tester, find.text('Mulai'));
}
