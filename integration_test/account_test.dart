// U03 di perangkat dengan deleteAccount sungguhan di Firebase Emulator:
// flutter test integration_test/account_test.dart -d emulator-5554
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jawalingo/app/bootstrap.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:jawalingo/features/auth/presentation/sign_in_page.dart';
import 'package:jawalingo/features/profile/presentation/delete_account_page.dart';
import 'package:jawalingo/features/profile/presentation/settings_page.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initFirebase);
  setUp(() => FirebaseAuth.instance.signOut());

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byKey(AppBottomNav.tabKey('Profil')));
    await waitFor(tester, find.text('Pengaturan akun'));
    await tap(tester, 'Pengaturan akun');
    await waitFor(tester, find.byType(SettingsPage));
  }

  testWidgets('U03 ubah nama A, keluar, masuk sebagai B, batal lalu hapus B', (tester) async {
    final run = DateTime.now().millisecondsSinceEpoch;
    final (a, b) = ('u03a-$run@example.com', 'u03b-$run@example.com');
    await openSignIn(tester);
    await register(tester, a);
    final userA = FirebaseAuth.instance.currentUser!.uid;
    await openSettings(tester);
    await fill(tester, ['Raka Putra']);
    await tap(tester, 'Simpan perubahan');
    await waitFor(tester, find.text('Nama tersimpan.'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await signOut(tester);

    // Salinan data A di perangkat sudah hilang.
    await expectLater(
      FirebaseFirestore.instance.doc('users/$userA').get(const GetOptions(source: Source.cache)),
      throwsA(isA<FirebaseException>()),
    );

    await tap(tester, 'Mulai');
    await waitFor(tester, find.byType(SignInPage));
    await register(tester, b);
    final userB = FirebaseAuth.instance.currentUser!.uid;
    await tester.tap(find.byKey(AppBottomNav.tabKey('Profil')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Raka Putra'), findsNothing);

    await openSettings(tester);
    await tap(tester, 'Hapus akun');
    await waitFor(tester, find.text('Hapus akun ini?'));
    await tap(tester, 'Batal');
    await waitFor(tester, find.byType(SettingsPage));
    expect(FirebaseAuth.instance.currentUser?.uid, userB);

    await tap(tester, 'Hapus akun');
    await waitFor(tester, find.text('Hapus akun ini?'));
    await tap(tester, 'Hapus akun');
    await waitFor(tester, find.byType(DeleteAccountPage));
    await fill(tester, ['keliru123']);
    await tap(tester, 'Hapus permanen');
    await waitFor(tester, find.text('Kata sandi belum tepat. Coba lagi.'));
    await fill(tester, ['rahasia1']);
    await tap(tester, 'Hapus permanen');
    await waitFor(tester, find.byType(SignInPage));
    expect(FirebaseAuth.instance.currentUser, isNull);

    // B tidak bisa masuk lagi, sedangkan A utuh.
    await fill(tester, [b, 'rahasia1']);
    await tap(tester, 'Masuk');
    await waitFor(tester, find.textContaining('Belum bisa masuk.'));
    await fill(tester, [a, 'rahasia1']);
    await tap(tester, 'Masuk');
    await waitFor(tester, find.text('Halo, Raka Putra!'));
    expect(find.byType(AppBottomNav), findsOneWidget);
  });
}
