import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/theme.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:jawalingo/features/debug/component_gallery_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_progress_repository.dart';

Future<void> pumpGallery(WidgetTester tester, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 3200);
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const ComponentGalleryPage()));
  await tester.pumpAndSettle();
}

/// Piksel satu huruf dalam fon aksara.
Future<Uint8List> renderGlyph(String glyph) async {
  final painter = TextPainter(
    text: TextSpan(
      text: glyph,
      style: const TextStyle(fontFamily: AppFonts.javanese, fontSize: 40, color: Colors.black),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Offset.zero);
  final image = await recorder.endRecording().toImage(100, 100);
  return (await image.toByteData())!.buffer.asUint8List();
}

void main() {
  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('galeri rapi di lebar $width dp dengan teks 150%', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpGallery(tester, width);

      // Tata letak yang meluap dilaporkan Flutter sebagai exception.
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('pembaca layar menyebut nama kolom input', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGallery(tester, 360);
    final node = tester.getSemantics(find.byType(TextField).first);
    expect(node, isSemantics(isTextField: true));
    expect(node.label, contains('Email'));
    semantics.dispose();
  });

  testWidgets('lima aksara tidak tampil sebagai kotak', (tester) async {
    await tester.runAsync(() async {
      // Huruf tanpa bentuk selalu digambar sebagai kotak yang sama.
      final rendered = [await renderGlyph('\u{10FFFF}')];
      for (final (glyph, _) in aksaraDasar) {
        final pixels = await renderGlyph(glyph);
        expect(pixels.any((byte) => byte != 0), isTrue, reason: '$glyph kosong');
        expect(rendered.any((other) => listEquals(other, pixels)), isFalse, reason: glyph);
        rendered.add(pixels);
      }
    });
  });

  testWidgets('kelima tab bisa dibuka', (tester) async {
    final repository = FakeAuthRepository(
      profile: const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true),
    );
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
    await tester.pumpAndSettle();
    // Beranda dan Belajar sudah punya halaman asli; tab lain masih halaman sementara berjudul nama tab.
    await tester.tap(find.text('Belajar').last);
    await tester.pumpAndSettle();
    expect(find.text('Sinau basa'), findsOneWidget);
    await tester.tap(find.text('Beranda').last);
    await tester.pumpAndSettle();
    expect(find.text('Halo, Raka!'), findsOneWidget);
    for (final label in ['Kamus', 'Budaya', 'Profil']) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(find.text(label), findsNWidgets(2), reason: 'judul halaman dan label tab');
    }
  });
}
