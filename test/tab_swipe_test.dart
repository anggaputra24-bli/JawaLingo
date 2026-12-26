import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/learn/data/learn_data.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_progress_repository.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              profile: const Profile(userId: 'a', displayName: 'Raka', onboardingDone: true),
            ),
          ),
          progressRepositoryProvider.overrideWithValue(FakeProgressRepository()),
          contentProvider.overrideWith((ref) => testContent),
        ],
        child: const JawalingoApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
  int selected(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
  String path(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(NavigationBar))).state.uri.path;

  /// Titik tengah penanda hijau yang benar-benar digambar.
  double pill(WidgetTester tester) {
    late double x;
    expect(
      find.byKey(AppBottomNav.pillKey),
      paints..something((method, arguments) {
        if (method != #drawRRect) return false;
        x = (arguments.first as RRect).center.dx;
        return true;
      }),
    );
    return x;
  }

  testWidgets('menggeser halaman membuka tab sebelahnya dan penandanya ikut jari', (tester) async {
    await open(tester);
    final home = pill(tester);
    expect(home, closeTo(tester.getCenter(tab('Beranda')).dx, 1));

    final finger = await tester.startGesture(const Offset(350, 400));
    await finger.moveBy(const Offset(-30, 0));
    await finger.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(pill(tester), inExclusiveRange(home + 10, tester.getCenter(tab('Belajar')).dx));
    expect(find.text('Sinau basa'), findsOneWidget, reason: 'tab baru tidak boleh kosong');
    expect(path(tester), '/beranda', reason: 'belum dilepas');

    await finger.moveBy(const Offset(-120, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(path(tester), '/belajar');
    expect(selected(tester), 1);
    expect(pill(tester), closeTo(tester.getCenter(tab('Belajar')).dx, 1));
  });

  testWidgets('penanda bisa digeser di navbar melewati beberapa tab', (tester) async {
    await open(tester);
    await tester.timedDragFrom(
      tester.getCenter(tab('Beranda')),
      tester.getCenter(tab('Budaya')) - tester.getCenter(tab('Beranda')),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(path(tester), '/budaya');
    expect(find.text('Jelajah budaya'), findsOneWidget);
  });

  testWidgets('mengetuk tab jauh meluncur, dan isi tab sebelumnya bertahan', (tester) async {
    await open(tester);
    await tester.tap(tab('Kamus'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'griya');
    await tester.pumpAndSettle();
    await tester.tap(tab('Beranda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      pill(tester),
      inExclusiveRange(tester.getCenter(tab('Beranda')).dx, tester.getCenter(tab('Kamus')).dx),
    );
    await tester.pumpAndSettle();
    expect(path(tester), '/beranda');
    await tester.tap(tab('Kamus'));
    await tester.pumpAndSettle();
    expect(find.text('griya'), findsWidgets);
  });

  testWidgets('tautan ke tab lain ikut memindahkan halaman dan penanda', (tester) async {
    await open(tester);
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/profil');
    await tester.pumpAndSettle();
    expect(find.text('Profilku'), findsOneWidget);
    expect(selected(tester), 4);
  });

  testWidgets('langsung berpindah jika animasi HP dimatikan', (tester) async {
    await open(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pump();
    await tester.tap(tab('Profil'));
    await tester.pump();
    expect(pill(tester), closeTo(tester.getCenter(tab('Profil')).dx, 1));
    await tester.pumpAndSettle();
    expect(path(tester), '/profil');
  });
}
