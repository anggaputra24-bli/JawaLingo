import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/theme.dart';
import 'package:jawalingo/core/widgets/app_button.dart';
import 'package:jawalingo/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child, {bool reduceMotion = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
            child: page!,
          ),
          home: Scaffold(body: ListView(children: [child, const SizedBox(height: 2000)])),
        ),
      );

  double scale(WidgetTester tester) =>
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

  testWidgets('tombol mengecil saat ditekan, kembali saat dilepas, dan tetap bekerja', (
    tester,
  ) async {
    var taps = 0;
    await show(tester, AppButton(label: 'Mulai', onPressed: () => taps++));
    final finger = await tester.startGesture(tester.getCenter(find.text('Mulai')));
    await tester.pump();
    expect(scale(tester), lessThan(1));
    await finger.up();
    await tester.pumpAndSettle();
    expect(scale(tester), 1);
    expect(taps, 1);
  });

  testWidgets('kartu kembali ke ukuran semula saat jari mulai menggulir', (tester) async {
    await show(tester, AppCard(onTap: () {}, child: const Text('Kartu')));
    final finger = await tester.startGesture(tester.getCenter(find.text('Kartu')));
    await tester.pump();
    expect(scale(tester), lessThan(1));
    await finger.moveBy(const Offset(0, -40));
    await tester.pump();
    expect(scale(tester), 1);
    await finger.up();
  });

  testWidgets('tidak bergerak jika nonaktif atau animasi HP dimatikan', (tester) async {
    for (final (child, reduceMotion) in [
      (const AppButton(label: 'Uji', onPressed: null), false),
      (const AppCard(child: Text('Uji')), false),
      (AppButton(label: 'Uji', onPressed: () {}), true),
    ]) {
      await show(tester, child, reduceMotion: reduceMotion);
      final finger = await tester.startGesture(tester.getCenter(find.text('Uji')));
      await tester.pump();
      expect(scale(tester), 1);
      await finger.up();
      await tester.pumpAndSettle();
    }
  });
}
