// Kelancaran geser tab dalam mode profile, angkanya dicetak sebagai "UKUR":
// flutter drive --profile --driver=test_driver/integration_test.dart \
//   --target=integration_test/tab_smooth_test.dart -d emulator-5554
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jawalingo/app/bootstrap.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Frame digambar mengikuti layar, seperti saat dipakai pengguna.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  setUpAll(initFirebase);

  testWidgets('geser tab', (tester) async {
    tester.testTextInput.register();
    await FirebaseAuth.instance.signOut();
    await openSignIn(tester);
    await register(tester, 'geser-${DateTime.now().millisecondsSinceEpoch}@example.com');
    await tester.pump(const Duration(seconds: 2));

    Finder tab(String label) =>
        find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
    final screen = tester.getSize(find.byType(Scaffold).first);
    Future<void> swipe(int direction) async {
      await tester.timedDragFrom(
        Offset(screen.width * (direction > 0 ? 0.85 : 0.15), screen.height / 2),
        Offset(-direction * screen.width * 0.6, 0),
        const Duration(milliseconds: 250),
      );
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> measure(Future<void> Function() action, String name) async {
      final frames = <FrameTiming>[];
      void add(List<FrameTiming> timings) => frames.addAll(timings);
      binding.addTimingsCallback(add);
      await action();
      // Laporan frame datang berkelompok, paling lambat sekitar satu detik.
      await tester.pump(const Duration(milliseconds: 1200));
      binding.removeTimingsCallback(add);
      String stats(Duration Function(FrameTiming) of) {
        final ms = [for (final f in frames) of(f).inMicroseconds / 1000]..sort();
        String at(double q) => ms[((ms.length - 1) * q).round()].toStringAsFixed(1);
        return 'tengah ${at(.5)} p90 ${at(.9)} p99 ${at(.99)} maks ${at(1)} telat ${ms.where((m) => m > 16.7).length}';
      }

      // ignore: avoid_print
      print(
        'UKUR $name: ${frames.length} frame | UI ${stats((f) => f.buildDuration)} | gambar ${stats((f) => f.rasterDuration)}',
      );
    }

    int selected() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    await measure(() async {
      for (var i = 0; i < 4; i++) {
        await swipe(1);
      }
    }, 'geser_pertama');
    expect(selected(), 4);
    await measure(() async {
      for (final d in [-1, -1, -1, -1, 1, 1, 1, 1]) {
        await swipe(d);
      }
    }, 'geser_berikutnya');
    expect(selected(), 4);
    await measure(() async {
      for (final label in ['Beranda', 'Profil', 'Kamus', 'Belajar', 'Beranda']) {
        await tester.tap(tab(label));
        await tester.pump(const Duration(milliseconds: 600));
      }
    }, 'ketuk');
    expect(selected(), 0);
    await measure(() async {
      final distance = tester.getCenter(tab('Profil')) - tester.getCenter(tab('Beranda'));
      await tester.timedDrag(tab('Beranda'), distance, const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 600));
    }, 'tarik_penanda');
    expect(selected(), 4);

    // Pembanding: halaman kosong berwarna, untuk mengetahui batas emulatornya.
    await tester.pumpWidget(
      MaterialApp(
        home: PageView(children: [for (final c in Colors.primaries.take(5)) ColoredBox(color: c)]),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await measure(() async {
      for (final d in [1, 1, 1, 1, -1, -1, -1, -1]) {
        await swipe(d);
      }
    }, 'pembanding_kosong');
  });
}
