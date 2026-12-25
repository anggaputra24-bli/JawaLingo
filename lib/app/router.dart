import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_button.dart';
import '../core/widgets/app_icon.dart';
import '../features/auth/data/session.dart';
import '../features/auth/domain/profile.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/auth/presentation/sign_up_page.dart';
import '../features/auth/presentation/welcome_page.dart';
import '../features/debug/component_gallery_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/home/presentation/target_page.dart';
import '../features/learn/presentation/learn_page.dart';
import '../features/learn/presentation/mission_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/quiz/presentation/quiz_page.dart';
import 'theme.dart';

const _tabs = [
  (path: '/beranda', label: 'Beranda', icon: 'home'),
  (path: '/belajar', label: 'Belajar', icon: 'book'),
  (path: '/kamus', label: 'Kamus', icon: 'dict'),
  (path: '/budaya', label: 'Budaya', icon: 'temple'),
  (path: '/profil', label: 'Profil', icon: 'user'),
];

const _signedOutPaths = {'/pembuka', '/masuk', '/daftar', '/lupa-sandi'};

/// Halaman pengganti sesuai status akun, atau null jika [path] boleh dibuka.
String? redirectFor(AsyncValue<Profile?> session, String path) {
  String? unless(bool allowed, String target) => allowed ? null : target;

  // Belum tahu statusnya, atau profil gagal dimuat: tunggu di layar pembuka.
  if (!session.hasValue || session.hasError) return unless(path == '/pembuka', '/pembuka');
  final profile = session.value;
  if (profile == null) return unless(_signedOutPaths.contains(path), '/pembuka');
  if (!profile.onboardingDone) return unless(path == '/kenalan', '/kenalan');
  return unless(!_signedOutPaths.contains(path) && path != '/kenalan', _tabs.first.path);
}

final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanged = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => sessionChanged.value++);
  final router = _createRouter(ref, sessionChanged);
  ref.onDispose(() {
    router.dispose();
    sessionChanged.dispose();
  });
  return router;
});

GoRouter _createRouter(Ref ref, Listenable sessionChanged) => GoRouter(
  initialLocation: '/pembuka',
  refreshListenable: sessionChanged,
  redirect: (_, state) => redirectFor(ref.read(sessionProvider), state.uri.path),
  routes: [
    GoRoute(path: '/pembuka', builder: (_, _) => const WelcomePage()),
    GoRoute(path: '/masuk', builder: (_, _) => const SignInPage()),
    GoRoute(path: '/daftar', builder: (_, _) => const SignUpPage()),
    GoRoute(path: '/lupa-sandi', builder: (_, _) => const ForgotPasswordPage()),
    GoRoute(path: '/kenalan', builder: (_, _) => const OnboardingPage()),
    // Tiap tab punya tumpukan halaman sendiri, jadi posisinya bertahan saat berpindah tab.
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: AppBottomNav(
          currentIndex: shell.currentIndex,
          onSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
      branches: [
        for (final tab in _tabs)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: tab.path,
                builder: (_, _) => switch (tab.path) {
                  '/beranda' => const HomePage(),
                  '/belajar' => const LearnPage(),
                  _ => _TabPlaceholder(tab.label),
                },
              ),
            ],
          ),
      ],
    ),
    // Di luar tab, jadi navigasi bawah tersembunyi selama belajar dan kuis.
    GoRoute(path: '/target', builder: (_, _) => const TargetPage()),
    GoRoute(
      path: '/materi/:id',
      builder: (_, state) => MissionPage(missionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/kuis/:id',
      builder: (_, state) => QuizPage(missionId: state.pathParameters['id']!),
    ),
    if (!kReleaseMode) GoRoute(path: '/galeri', builder: (_, _) => const ComponentGalleryPage()),
  ],
);

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onSelected});

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.garis)),
    ),
    child: NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onSelected,
      destinations: [
        for (final tab in _tabs)
          NavigationDestination(
            icon: AppIcon(tab.icon, color: AppColors.redup),
            selectedIcon: AppIcon(tab.icon),
            label: tab.label,
          ),
      ],
    ),
  );
}

/// Isi sementara; diganti halaman asli di Fase 6.
class _TabPlaceholder extends ConsumerWidget {
  const _TabPlaceholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(screenPadding),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Halaman ini dikerjakan di fase berikutnya.'),
        if (!kReleaseMode) ...[
          const SizedBox(height: 24),
          AppButton(
            label: 'Galeri komponen',
            secondary: true,
            onPressed: () => context.push('/galeri'),
          ),
        ],
        if (title == 'Profil') ...[
          const SizedBox(height: 12),
          AppButton(
            label: 'Keluar',
            secondary: true,
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ],
    ),
  );
}
