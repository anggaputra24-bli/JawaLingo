// U01 dan U02 dengan Firebase Emulator. Nyalakan emulatornya dulu, lalu:
// flutter test integration_test -d emulator-5554
// atau di Chrome: flutter run -d chrome integration_test/auth_test.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/bootstrap.dart';
import 'package:jawalingo/features/auth/presentation/sign_in_page.dart';
import 'package:jawalingo/features/auth/presentation/welcome_page.dart';
import 'package:jawalingo/features/onboarding/presentation/onboarding_page.dart';
import 'package:material_ui/material_ui.dart';

/// Alamat laptop; dari dalam emulator Android namanya 10.0.2.2.
const _authHost = kIsWeb ? 'http://localhost:9099' : 'http://10.0.2.2:9099';

Future<String> _get(Uri uri) async {
  final response = await http.get(uri);
  expect(response.statusCode, 200, reason: response.body);
  return response.body;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initFirebase);
  setUp(() => FirebaseAuth.instance.signOut());

  final run = DateTime.now().millisecondsSinceEpoch;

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
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pump();
  }

  Future<void> fill(WidgetTester tester, List<String> values) async {
    for (final (i, value) in values.indexed) {
      await tester.enterText(find.byType(TextField).at(i), value);
    }
    await tester.pump();
  }

  Future<void> openSignIn(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), child: const JawalingoApp()));
    await waitFor(tester, find.text('Mulai'));
    await tap(tester, 'Mulai');
    await waitFor(tester, find.byType(SignInPage));
  }

  Future<void> register(WidgetTester tester, String email) async {
    await tap(tester, 'Buat akun');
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
    await tap(tester, 'Keluar');
    await waitFor(tester, find.byType(WelcomePage));
    await waitFor(tester, find.text('Mulai'));
  }

  testWidgets('U01 daftar, lewati panduan, dan masuk kembali', (tester) async {
    final email = 'u01-$run@example.com';
    await openSignIn(tester);

    await tap(tester, 'Buat akun');
    await waitFor(tester, find.text('Daftar'));
    await fill(tester, ['Raka', email, 'rahasia1', 'rahasia2']);
    await tap(tester, 'Daftar');
    await waitFor(tester, find.text('Kata sandi tidak sama.'));
    expect(FirebaseAuth.instance.currentUser, isNull);
    await tap(tester, 'Sudah punya akun');
    await tester.pumpAndSettle();

    await register(tester, email);
    final user = FirebaseAuth.instance.currentUser!;
    final profile = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    expect(profile.data(), containsPair('displayName', 'Raka'));
    expect(profile.data(), containsPair('onboardingDone', true));

    await signOut(tester);
    await tap(tester, 'Mulai');
    await waitFor(tester, find.byType(SignInPage));
    await fill(tester, [email, 'rahasia1']);
    await tap(tester, 'Masuk');
    // Langsung ke Beranda: panduan tidak berulang.
    await waitFor(tester, find.byType(NavigationBar));
    expect(find.byType(OnboardingPage), findsNothing);

    // Aplikasi dibuka ulang: sesi bertahan.
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), child: const JawalingoApp()));
    await waitFor(tester, find.byType(NavigationBar));
  });

  testWidgets('U02 sandi keliru, pemulihan, lalu masuk dengan sandi baru', (tester) async {
    final email = 'u02-$run@example.com';
    await openSignIn(tester);
    await register(tester, email);
    await signOut(tester);

    await tap(tester, 'Mulai');
    await waitFor(tester, find.byType(SignInPage));
    const failed = 'Belum bisa masuk. Periksa email dan kata sandi, lalu coba lagi.';
    await fill(tester, [email, 'keliru123']);
    await tap(tester, 'Masuk');
    await waitFor(tester, find.text(failed));

    // Email yang tidak terdaftar mendapat jawaban yang sama persis.
    for (final address in ['tidak-ada-$run@example.com', email]) {
      await tap(tester, 'Lupa kata sandi?');
      await waitFor(tester, find.text('Kirim petunjuk'));
      await fill(tester, [address]);
      await tap(tester, 'Kirim petunjuk');
      await waitFor(tester, find.textContaining('Jika email terdaftar'));
      await tap(tester, 'Kembali ke halaman masuk');
      await waitFor(tester, find.byType(SignInPage));
    }

    // Membuka tautan pemulihan dari "kotak masuk" emulator.
    final inbox = jsonDecode(
      await _get(Uri.parse('$_authHost/emulator/v1/projects/demo-jawalingo/oobCodes')),
    );
    final mail = (inbox['oobCodes'] as List).lastWhere((m) => m['email'] == email);
    final link = Uri.parse(mail['oobLink'] as String);
    await _get(
      Uri.parse(_authHost).replace(
        path: link.path,
        queryParameters: {...link.queryParameters, 'newPassword': 'sandibaru1'},
      ),
    );

    await fill(tester, [email, 'rahasia1']);
    await tap(tester, 'Masuk');
    await waitFor(tester, find.text(failed));
    await fill(tester, [email, 'sandibaru1']);
    await tap(tester, 'Masuk');
    await waitFor(tester, find.byType(NavigationBar));
  });
}
