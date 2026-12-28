import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_icon.dart';
import '../core/widgets/motion.dart';
import 'theme.dart';

const appTabs = [
  (path: '/beranda', label: 'Beranda', icon: 'home'),
  (path: '/belajar', label: 'Belajar', icon: 'book'),
  (path: '/kamus', label: 'Kamus', icon: 'dict'),
  (path: '/budaya', label: 'Budaya', icon: 'temple'),
  (path: '/profil', label: 'Profil', icon: 'user'),
];

/// Lima tab dengan navigasi bawah. Halaman berganti saat tab diketuk atau penandanya dilepas.
class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: AppBottomNav(
      currentIndex: shell.currentIndex,
      onSelected: (index) {
        FocusManager.instance.primaryFocus?.unfocus(); // papan ketik Kamus tidak ikut terbawa
        shell.goBranch(index, initialLocation: index == shell.currentIndex);
      },
    ),
  );
}

/// Navigasi bawah. Penandanya bisa digeser; [onSelected] baru dipanggil saat jari dilepas.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onSelected});

  static const pillKey = Key('penanda tab');

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav> with SingleTickerProviderStateMixin {
  final _bar = GlobalKey();
  final _icons = [for (final _ in appTabs) GlobalKey()];

  /// Letak penanda dalam satuan tab: 0 di Beranda, 4 di Profil.
  late final _marker = AnimationController.unbounded(
    vsync: this,
    value: widget.currentIndex.toDouble(),
  );

  /// Jarak penanda dari jari, supaya penanda tidak melompat saat mulai dipegang.
  double _grab = 0;

  @override
  void didUpdateWidget(AppBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) _slideTo(widget.currentIndex);
  }

  @override
  void dispose() {
    _marker.dispose();
    super.dispose();
  }

  void _slideTo(int index) => _marker.animateTo(
    index.toDouble(),
    duration: motionTime(context, 350),
    curve: Curves.easeOutCubic,
  );

  double _fingerAt(Offset position) => position.dx * appTabs.length / context.size!.width - 0.5;

  void _dragStart(DragStartDetails details) {
    final distance = _marker.value - _fingerAt(details.localPosition);
    _grab = distance.abs() <= 0.5 ? distance : 0;
  }

  void _dragUpdate(DragUpdateDetails details) => _marker.value =
      (_fingerAt(details.localPosition) + _grab).clamp(0, appTabs.length - 1).toDouble();

  void _dragEnd(DragEndDetails details) {
    final index = _marker.value.round();
    _slideTo(index);
    if (index != widget.currentIndex) widget.onSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final bar = CustomPaint(
      key: AppBottomNav.pillKey,
      painter: _PillPainter(bar: _bar, icons: _icons, position: _marker),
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
    return GestureDetector(
      excludeFromSemantics: true, // pembaca layar memakai tombol tabnya
      onHorizontalDragStart: _dragStart,
      onHorizontalDragUpdate: _dragUpdate,
      onHorizontalDragEnd: _dragEnd,
      child: bar,
    );
  }
}

class _PillPainter extends CustomPainter {
  _PillPainter({required this.bar, required this.icons, required this.position})
    : super(repaint: position);

  final GlobalKey bar;
  final List<GlobalKey> icons;
  final Animation<double> position;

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
    final page = position.value.clamp(0, icons.length - 1).toDouble();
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
  bool shouldRepaint(_PillPainter oldDelegate) => false;
}
