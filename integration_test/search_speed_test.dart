// N02 dalam mode profile, yang dikompilasi seperti rilis:
// flutter drive --profile --driver=test_driver/integration_test.dart \
//   --target=integration_test/search_speed_test.dart -d emulator-5554
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jawalingo/app/bootstrap.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initFirebase);

  testWidgets('N02 sepuluh pencarian, paling sedikit 9 di bawah 300 ms', (tester) async {
    // Di mode profile, enterText hanya mengisi kolom lewat papan ketik uji.
    tester.testTextInput.register();
    await FirebaseAuth.instance.signOut();
    await openSignIn(tester);
    await register(tester, 'n02-${DateTime.now().millisecondsSinceEpoch}@example.com');
    await tester.tap(find.byKey(AppBottomNav.tabKey('Kamus')));
    await tester.pumpAndSettle();

    for (var round = 1; round <= 3; round++) {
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
      print('N02 putaran $round, ms: $times');
      expect(times.values.where((ms) => ms < 300).length, greaterThanOrEqualTo(9));
    }
  });
}
