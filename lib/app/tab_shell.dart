import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_icon.dart';
import 'theme.dart';

const appTabs = [
  (path: '/beranda', label: 'Beranda', icon: 'home'),
  (path: '/belajar', label: 'Belajar', icon: 'book'),
  (path: '/kamus', label: 'Kamus', icon: 'dict'),
  (path: '/budaya', label: 'Budaya', icon: 'temple'),
  (path: '/profil', label: 'Profil', icon: 'user'),
];

/// Lima tab yang bisa digeser. Letak halaman menjadi satu-satunya acuan untuk penanda di navbar,
/// jadi keduanya selalu bergerak bersama.
class TabShell extends StatefulWidget {
  const TabShell({super.key, required this.shell, required this.children});

  final StatefulNavigationShell shell;
  final List<Widget> children;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  /// Tab yang sudah diketahui router.
  late int _committed = widget.shell.currentIndex;

  /// Tab yang paling banyak terlihat saat ini.
  late int _visible = _committed;
  late final _pages = PageController(initialPage: _committed);

  @override
  void didUpdateWidget(TabShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Router berpindah sendiri, misalnya lewat tautan ke tab lain.
    if (widget.shell.currentIndex != _committed) {
      _committed = widget.shell.currentIndex;
      _slideTo(_committed);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _slideTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _select(int index) => index == _committed && index == _visible
      ? widget.shell.goBranch(index, initialLocation: true)
      : _slideTo(index);

  /// Router baru diberi tahu setelah halaman diam, supaya geserannya tidak tersendat.
  bool _onScrollEnd(ScrollEndNotification notification) {
    if (notification.depth != 0) return false;
    final page = _pages.page!;
    final index = page.round();
    if (index != _committed && (page - index).abs() < 0.01) {
      _committed = index;
      FocusManager.instance.primaryFocus?.unfocus(); // papan ketik Kamus tidak ikut terbawa
      widget.shell.goBranch(index);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: PageView(
        controller: _pages,
        onPageChanged: (index) => setState(() => _visible = index),
        children: widget.children,
      ),
    ),
    bottomNavigationBar: AppBottomNav(currentIndex: _visible, onSelected: _select, pages: _pages),
  );
}

/// Navigasi bawah. Jika [pages] diisi, penandanya mengikuti halaman dan bisa digeser.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onSelected, this.pages});

  static const pillKey = Key('penanda tab');

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final PageController? pages;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav> {
  final _bar = GlobalKey();
  final _icons = [for (final _ in appTabs) GlobalKey()];
  Drag? _drag;

  double get _position {
    final pages = widget.pages;
    return pages != null && pages.hasClients && pages.position.hasContentDimensions
        ? pages.page!
        : widget.currentIndex.toDouble();
  }

  /// Satu lebar tab di navbar sama dengan satu lebar halaman, dengan arah berlawanan.
  double _toPageDistance(double distance) =>
      -distance * widget.pages!.position.viewportDimension / (context.size!.width / appTabs.length);

  void _dragUpdate(DragUpdateDetails details) {
    final distance = _toPageDistance(details.primaryDelta!);
    _drag?.update(
      DragUpdateDetails(
        sourceTimeStamp: details.sourceTimeStamp,
        globalPosition: details.globalPosition,
        delta: Offset(distance, 0),
        primaryDelta: distance,
      ),
    );
  }

  void _dragEnd(DragEndDetails details) {
    final speed = _toPageDistance(details.primaryVelocity!);
    _drag?.end(
      DragEndDetails(
        velocity: Velocity(pixelsPerSecond: Offset(speed, 0)),
        primaryVelocity: speed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bar = CustomPaint(
      key: AppBottomNav.pillKey,
      painter: _PillPainter(
        bar: _bar,
        icons: _icons,
        position: () => _position,
        index: widget.currentIndex,
        repaint: widget.pages,
      ),
      child: NavigationBar(
        key: _bar,
        // Latar dan penandanya digambar _PillPainter supaya bisa meluncur antartab.
        backgroundColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        selectedIndex: widget.currentIndex,
        onDestinationSelected: widget.onSelected,
        destinations: [
          for (final (i, tab) in appTabs.indexed)
            NavigationDestination(
              icon: KeyedSubtree(key: _icons[i], child: AppIcon(tab.icon)),
              label: tab.label,
            ),
        ],
      ),
    );
    if (widget.pages == null) return bar;
    return GestureDetector(
      excludeFromSemantics: true, // pembaca layar memakai tombol tabnya
      onHorizontalDragStart: (details) =>
          _drag = widget.pages!.position.drag(details, () => _drag = null),
      onHorizontalDragUpdate: _dragUpdate,
      onHorizontalDragEnd: _dragEnd,
      onHorizontalDragCancel: () => _drag?.cancel(),
      child: bar,
    );
  }
}

class _PillPainter extends CustomPainter {
  _PillPainter({
    required this.bar,
    required this.icons,
    required this.position,
    required this.index,
    super.repaint,
  });

  final GlobalKey bar;
  final List<GlobalKey> icons;
  final ValueGetter<double> position;
  final int index;

  /// Letak ikon dibaca dari tata letak sebenarnya, jadi tetap pas saat teks diperbesar.
  Offset _iconCenter(int i) {
    final icon = icons[i].currentContext!.findRenderObject()! as RenderBox;
    return icon.localToGlobal(
      icon.size.center(Offset.zero),
      ancestor: bar.currentContext!.findRenderObject(),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final page = position().clamp(0, icons.length - 1).toDouble();
    final center = Offset.lerp(
      _iconCenter(page.floor()),
      _iconCenter(page.ceil()),
      page - page.floor(),
    )!;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = AppColors.putih)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: 64, height: 32),
          const Radius.circular(16),
        ),
        Paint()..color = AppColors.pucat,
      )
      ..drawRect(Offset.zero & Size(size.width, 1), Paint()..color = AppColors.garis);
  }

  @override
  bool shouldRepaint(_PillPainter oldDelegate) => oldDelegate.index != index;
}
