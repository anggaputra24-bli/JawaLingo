import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jawalingo/app/app.dart';
import 'package:jawalingo/app/tab_shell.dart';
import 'package:jawalingo/app/theme.dart';
import 'package:jawalingo/core/widgets/app_icon.dart';
import 'package:jawalingo/features/auth/data/session.dart';
import 'package:jawalingo/features/auth/domain/profile.dart';
import 'package:jawalingo/features/home/presentation/home_page.dart';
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

  Finder tab(String label) => find.byKey(AppBottomNav.tabKey(label));
  int selected(WidgetTester tester) =>
      tester.widget<AppBottomNav>(find.byType(AppBottomNav)).currentIndex;
  String path(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(AppBottomNav))).state.uri.path;

  /// Titik tengah penanda hijau yang benar-benar digambar.
  double pill(WidgetTester tester) => tester.getCenter(find.byKey(AppBottomNav.dotKey)).dx;

  testWidgets('menggeser tengah layar tidak memindahkan tab', (tester) async {
    await open(tester);
    final home = pill(tester);
    await tester.dragFrom(const Offset(350, 400), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(path(tester), '/beranda');
    expect(pill(tester), home);
  });

  testWidgets('halaman diam selama penanda digeser, lalu terbuka saat dilepas', (tester) async {
    await open(tester);
    final step = tester.getCenter(tab('Belajar')).dx - tester.getCenter(tab('Beranda')).dx;
    final page = tester.getTopLeft(find.byType(HomePage));
    final finger = await tester.startGesture(tester.getCenter(tab('Beranda')));
    await finger.moveBy(const Offset(20, 0)); // sampai dikenali sebagai geseran
    for (var i = 0; i < 6; i++) {
      await finger.moveBy(Offset(step / 2, 0));
      await tester.pump();
    }
    expect(pill(tester), greaterThan(tester.getCenter(tab('Kamus')).dx));
    expect(tester.getTopLeft(find.byType(HomePage)), page);
    expect(path(tester), '/beranda', reason: 'belum dilepas');
    expect(selected(tester), 0);

    await finger.up();
    await tester.pumpAndSettle();
    expect(path(tester), '/budaya');
    expect(find.text('Jelajah budaya'), findsOneWidget);
    expect(pill(tester), closeTo(tester.getCenter(tab('Budaya')).dx, 1));
  });

  testWidgets('penanda kembali jika dilepas di tab semula', (tester) async {
    await open(tester);
    final home = pill(tester);
    final finger = await tester.startGesture(tester.getCenter(tab('Beranda')));
    await finger.moveBy(const Offset(25, 0));
    await finger.moveBy(const Offset(5, 0));
    await tester.pump();
    expect(pill(tester), greaterThan(home));
    await finger.up();
    await tester.pumpAndSettle();
    expect(path(tester), '/beranda');
    expect(pill(tester), closeTo(home, 1));
  });

  testWidgets('geseran yang mulai dari tab lain membuka tab tempat jari dilepas', (tester) async {
    await open(tester);
    await tester.timedDragFrom(
      tester.getCenter(tab('Kamus')),
      tester.getCenter(tab('Profil')) - tester.getCenter(tab('Kamus')),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();
    expect(path(tester), '/profil');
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
    GoRouter.of(tester.element(find.byType(AppBottomNav))).go('/profil');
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

  testWidgets('semua ikon dan nama tampil, dan hanya tab aktif yang berwarna utama', (
    tester,
  ) async {
    await open(tester);
    for (final active in appTabs) {
      await tester.tap(tab(active.label));
      await tester.pumpAndSettle();
      expect(pill(tester), closeTo(tester.getCenter(tab(active.label)).dx, 1));
      for (final t in appTabs) {
        Finder inTab(Finder matching) => find.descendant(of: tab(t.label), matching: matching);
        final icon = tester.widget<AppIcon>(inTab(find.byType(AppIcon)));
        final color = t == active ? AppColors.zamrud : AppColors.redup;
        expect(icon.name, t.icon);
        expect(icon.color, color);
        expect(tester.widget<Text>(inTab(find.text(t.label))).style!.color, color);
      }
    }
  });

  testWidgets('tiap tab minimal 48 dp dan bernama untuk pembaca layar di 320 dp', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    for (final active in appTabs) {
      await tester.tap(tab(active.label));
      await tester.pumpAndSettle();
      for (final t in appTabs) {
        expect(tester.getSize(tab(t.label)).width, greaterThanOrEqualTo(48));
        expect(find.bySemanticsLabel(RegExp('^${t.label}\n')), findsOneWidget);
      }
    }
    semantics.dispose();
  });
}
