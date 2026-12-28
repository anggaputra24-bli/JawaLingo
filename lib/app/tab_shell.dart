import 'dart:math';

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

/// Navigasi bawah dengan cekungan dan titik di atas tab aktif. Keduanya bisa digeser; [onSelected]
/// baru dipanggil saat jari dilepas.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onSelected});

  static const dotKey = Key('titik tab');
  static Key tabKey(String label) => ValueKey('tab $label');

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

const _barHeight = 74.0;
const _barRadius = 22.0; // juga jarak tab dari tepi, supaya cekungan tidak mengenai sudut
const _dotSize = 9.0;

class _AppBottomNavState extends State<AppBottomNav> with SingleTickerProviderStateMixin {
  /// Letak cekungan dalam satuan tab: 0 di Beranda, 4 di Profil.
  late final _marker = AnimationController.unbounded(
    vsync: this,
    value: widget.currentIndex.toDouble(),
  );
  late double _from = _marker.value;
  late int _to = widget.currentIndex;

  /// Jarak cekungan dari jari, supaya cekungan tidak melompat saat mulai dipegang.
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

  void _slideTo(int index) {
    if (_marker.isAnimating && index == _to) return;
    _from = _marker.value;
    _to = index;
    _marker.animateTo(
      index.toDouble(),
      duration: motionTime(context, 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _dragStart(double finger) {
    _marker.stop();
    final distance = _marker.value - finger;
    _grab = distance.abs() <= 0.5 ? distance : 0;
  }

  void _dragUpdate(double finger) =>
      _marker.value = (finger + _grab).clamp(0, appTabs.length - 1).toDouble();

  void _dragEnd(DragEndDetails details) {
    final index = _marker.value.round();
    _slideTo(index);
    if (index != widget.currentIndex) widget.onSelected(index);
  }

  /// Lompatan titik selama menuju tab [_to]: 0 di awal dan akhir, 1 di tengah jalan.
  double get _hop => _marker.isAnimating && _from != _to
      ? sin(pi * ((_marker.value - _from) / (_to - _from)).clamp(0, 1))
      : 0;

  Widget _tab(int index, TextStyle style, TextScaler scaler) {
    final tab = appTabs[index];
    final color = index == _marker.value.round() ? AppColors.zamrud : AppColors.redup;
    return Expanded(
      child: Semantics(
        container: true,
        button: true,
        selected: index == widget.currentIndex,
        label:
            '${tab.label}\n${MaterialLocalizations.of(context).tabLabel(tabIndex: index + 1, tabCount: appTabs.length)}',
        child: InkWell(
          key: AppBottomNav.tabKey(tab.label),
          borderRadius: BorderRadius.circular(_barRadius),
          onTap: () => widget.onSelected(index),
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(
              children: [
                AppIcon(tab.icon, color: color),
                ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tab.label,
                      style: style.copyWith(color: color),
                      textScaler: scaler,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(fontSize: 11, fontWeight: FontWeight.w700);
    // Batas pembesaran nama supaya kelimanya tetap berjarak di layar sempit.
    final screen = MediaQuery.sizeOf(context).width;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: screen < 360 ? 1.1 : 1.3);
    final margin = screen < 400 ? 8.0 : 16.0;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: EdgeInsets.fromLTRB(margin, 8, margin, 0),
        child: SizedBox(
          height: _barHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = (constraints.maxWidth - 2 * _barRadius) / appTabs.length;
              double fingerAt(Offset position) => (position.dx - _barRadius) / tabWidth - 0.5;
              return GestureDetector(
                excludeFromSemantics: true, // pembaca layar memakai tombol tabnya
                onHorizontalDragStart: (details) => _dragStart(fingerAt(details.localPosition)),
                onHorizontalDragUpdate: (details) => _dragUpdate(fingerAt(details.localPosition)),
                onHorizontalDragEnd: _dragEnd,
                child: AnimatedBuilder(
                  animation: _marker,
                  builder: (context, _) {
                    final x = _barRadius + (_marker.value + 0.5) * tabWidth;
                    return CustomPaint(
                      painter: _BarPainter(x),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Material(
                            type: MaterialType.transparency,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: _barRadius),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < appTabs.length; i++) _tab(i, style, scaler),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            key: AppBottomNav.dotKey,
                            left: x - _dotSize / 2,
                            top: -8 * _hop,
                            width: _dotSize,
                            height: _dotSize,
                            child: const DecoratedBox(
                              decoration: ShapeDecoration(
                                color: AppColors.zamrud,
                                shape: CircleBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Bidang putih bergaris dengan cekungan di tepi atas, berpusat di [notchX].
class _BarPainter extends CustomPainter {
  const _BarPainter(this.notchX);

  final double notchX;

  @override
  void paint(Canvas canvas, Size size) {
    const depth = 15.0;
    final notch = Path()
      ..moveTo(notchX - 27, -1)
      ..cubicTo(notchX - 13, -1, notchX - 13, depth, notchX, depth)
      ..cubicTo(notchX + 13, depth, notchX + 13, -1, notchX + 27, -1)
      ..close();
    final bar = Path.combine(
      PathOperation.difference,
      Path()
        ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(_barRadius))),
      notch,
    );
    canvas
      ..drawPath(bar, Paint()..color = AppColors.putih)
      ..drawPath(
        bar,
        Paint()
          ..color = AppColors.garis
          ..style = PaintingStyle.stroke,
      );
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) => oldDelegate.notchX != notchX;
}
