import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_icon.dart';
import '../features/auth/data/session.dart';
import '../features/auth/domain/profile.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/auth/presentation/sign_up_page.dart';
import '../features/auth/presentation/welcome_page.dart';
import '../features/culture/presentation/aksara_page.dart';
import '../features/culture/presentation/article_page.dart';
import '../features/culture/presentation/culture_page.dart';
import '../features/debug/component_gallery_page.dart';
import '../features/dictionary/presentation/dictionary_page.dart';
import '../features/dictionary/presentation/word_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/home/presentation/target_page.dart';
import '../features/learn/presentation/learn_page.dart';
import '../features/learn/presentation/mission_page.dart';
import '../features/onboarding/presentation/guide_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/profile/presentation/badges_page.dart';
import '../features/profile/presentation/delete_account_page.dart';
import '../features/profile/presentation/history_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/profile/presentation/settings_page.dart';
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

  if (path == '/panduan') return null;

  // Belum tahu statusnya, atau profil gagal dimuat: tunggu di layar pembuka.
  if (!session.hasValue || session.hasError) return unless(path == '/pembuka', '/pembuka');
  final profile = session.value;
  if (profile == null) {
    // Setelah akun terhapus, pengguna kembali ke halaman masuk.
    return unless(_signedOutPaths.contains(path), path == '/hapus-akun' ? '/masuk' : '/pembuka');
  }
  // Penghapusan yang terhenti harus diselesaikan dulu.
  if (profile.deleting) return unless(path == '/hapus-akun', '/hapus-akun');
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
                  '/kamus' => const DictionaryPage(),
                  '/budaya' => const CulturePage(),
                  _ => const ProfilePage(),
                },
              ),
            ],
          ),
      ],
    ),
    // Di luar tab, jadi navigasi bawah tersembunyi selama belajar dan kuis.
    GoRoute(path: '/panduan', builder: (_, _) => const GuidePage()),
    GoRoute(path: '/target', builder: (_, _) => const TargetPage()),
    GoRoute(
      path: '/materi/:id',
      builder: (_, state) => MissionPage(missionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/kuis/:id',
      builder: (_, state) => QuizPage(missionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/kata/:id',
      builder: (_, state) => WordPage(
        wordId: state.pathParameters['id']!,
        fromArticle: state.uri.queryParameters['dari'] == 'bacaan',
      ),
    ),
    GoRoute(
      path: '/bacaan/:id',
      builder: (_, state) => ArticlePage(articleId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/aksara', builder: (_, _) => const AksaraPage()),
    GoRoute(path: '/angka', builder: (_, _) => const AngkaPage()),
    GoRoute(path: '/lencana', builder: (_, _) => const BadgesPage()),
    GoRoute(path: '/riwayat', builder: (_, _) => const HistoryPage()),
    GoRoute(path: '/pengaturan', builder: (_, _) => const SettingsPage()),
    GoRoute(path: '/hapus-akun', builder: (_, _) => const DeleteAccountPage()),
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
            icon: AppIcon(tab.icon),
            selectedIcon: AppIcon(tab.icon),
            label: tab.label,
          ),
      ],
    ),
  );
}
