import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_button.dart';
import '../core/widgets/app_icon.dart';
import '../features/debug/component_gallery_page.dart';
import 'theme.dart';

const _tabs = [
  (path: '/beranda', label: 'Beranda', icon: 'home'),
  (path: '/belajar', label: 'Belajar', icon: 'book'),
  (path: '/kamus', label: 'Kamus', icon: 'dict'),
  (path: '/budaya', label: 'Budaya', icon: 'temple'),
  (path: '/profil', label: 'Profil', icon: 'user'),
];

GoRouter createRouter() => GoRouter(
  initialLocation: _tabs.first.path,
  routes: [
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
            routes: [GoRoute(path: tab.path, builder: (_, _) => _TabPlaceholder(tab.label))],
          ),
      ],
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

/// Isi sementara; diganti halaman asli di Fase 3-6.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => SafeArea(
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
      ],
    ),
  );
}
