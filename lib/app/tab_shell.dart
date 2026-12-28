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

/// Navigasi bawah berbentuk kapsul: tab aktif melebar menampilkan namanya, tab lain hanya ikon.
/// Penandanya bisa digeser; [onSelected] baru dipanggil saat jari dilepas.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onSelected});

  static const pillKey = Key('penanda tab');
  static Key tabKey(String label) => ValueKey('tab $label');

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

const _barHeight = 64.0;
const _pillHeight = 44.0;
const _inset = 6.0; // jarak isi dari ujung kapsul
const _iconSize = 24.0;
const _labelGap = 6.0;
const _pillPadding = 10.0;
const _minTabWidth = 48.0;

class _AppBottomNavState extends State<AppBottomNav> with SingleTickerProviderStateMixin {
  /// Letak penanda dalam satuan tab: 0 di Beranda, 4 di Profil.
  late final _marker = AnimationController.unbounded(
    vsync: this,
    value: widget.currentIndex.toDouble(),
  );
  late double _from = _marker.value;
  late int _to = widget.currentIndex;

  /// Lebar tiap tab saat aktif, dan titik tengahnya. Diisi saat tata letak dihitung.
  List<double> _openWidths = const [];
  List<double> _openCenters = const [];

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

  /// Nilai di antara dua tab yang sedang dilewati penanda.
  double _between(List<double> values) {
    final low = _marker.value.floor();
    final t = _marker.value - low;
    return t == 0 ? values[low] : values[low] * (1 - t) + values[low + 1] * t;
  }

  /// Kebalikan [_between]: letak penanda jika titik tengahnya berada di [x].
  double _markerAt(double x) {
    final next = _openCenters.indexWhere((center) => center > x);
    if (next == 0) return 0;
    if (next == -1) return appTabs.length - 1;
    final start = _openCenters[next - 1];
    return next - 1 + (x - start) / (_openCenters[next] - start);
  }

  void _dragStart(DragStartDetails details) {
    _marker.stop();
    final distance = _between(_openCenters) - details.localPosition.dx;
    _grab = distance.abs() <= _between(_openWidths) / 2 ? distance : 0;
  }

  void _dragUpdate(DragUpdateDetails details) =>
      _marker.value = _markerAt(details.localPosition.dx + _grab);

  void _dragEnd(DragEndDetails details) {
    final index = _marker.value.round();
    _slideTo(index);
    if (index != widget.currentIndex) widget.onSelected(index);
  }

  /// Lekukan di tepi bawah: muncul lalu hilang selama penanda menuju tab [_to].
  double get _bump => _marker.isAnimating && _from != _to
      ? sin(pi * ((_marker.value - _from) / (_to - _from)).clamp(0, 1))
      : 0;

  void _measure(double width, TextStyle style, TextScaler scaler) {
    final space = width - 2 * _inset;
    _openWidths = [
      for (final tab in appTabs)
        min(
          _labelWidth(tab.label, style, scaler) + _iconSize + _labelGap + 2 * _pillPadding,
          space - _minTabWidth * (appTabs.length - 1),
        ),
    ];
    _openCenters = [
      for (final (i, open) in _openWidths.indexed)
        _inset + i * (space - open) / (appTabs.length - 1) + open / 2,
    ];
  }

  double _labelWidth(String label, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  /// 1 jika penanda tepat di tab [index], 0 jika sudah sejauh satu tab.
  double _open(int index) => max(0, 1 - (_marker.value - index).abs());

  Widget _tab(int index, double width) {
    final tab = appTabs[index];
    return Semantics(
      container: true,
      button: true,
      selected: index == widget.currentIndex,
      label:
          '${tab.label}\n${MaterialLocalizations.of(context).tabLabel(tabIndex: index + 1, tabCount: appTabs.length)}',
      child: Tooltip(
        key: AppBottomNav.tabKey(tab.label),
        message: tab.label,
        excludeFromSemantics: true,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => widget.onSelected(index),
          child: SizedBox(width: width, height: _barHeight, child: _content(index, null, null)),
        ),
      ),
    );
  }

  /// Ikon tab, ditambah namanya jika [style] diisi. Letak ikonnya sama di kedua bentuk.
  Widget _content(int index, TextStyle? style, TextScaler? scaler) {
    // Nama tab yang hanya dilewati tidak ditampilkan.
    final passing = _marker.isAnimating && index != _to && index != _from.round();
    final shown = passing ? 0.0 : max(0.0, 2 * _open(index) - 1);
    final labelWidth = _openWidths[index] - _iconSize - 2 * _pillPadding;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppIcon(
          appTabs[index].icon,
          size: _iconSize,
          color: style == null ? AppColors.zamrud : AppColors.putih,
        ),
        if (style == null)
          SizedBox(width: labelWidth * shown)
        else if (shown > 0)
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: shown,
              child: Container(
                width: labelWidth,
                padding: const EdgeInsets.only(left: _labelGap),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(appTabs[index].label, style: style, textScaler: scaler, maxLines: 1),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: AppColors.putih, fontWeight: FontWeight.w700);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final margin = MediaQuery.sizeOf(context).width < 360 ? 8.0 : 16.0;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: EdgeInsets.fromLTRB(margin, 6, margin, 0),
        child: SizedBox(
          height: _barHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              _measure(width, style, scaler);
              return GestureDetector(
                excludeFromSemantics: true, // pembaca layar memakai tombol tabnya
                onHorizontalDragStart: _dragStart,
                onHorizontalDragUpdate: _dragUpdate,
                onHorizontalDragEnd: _dragEnd,
                child: AnimatedBuilder(
                  animation: _marker,
                  builder: (context, _) {
                    final pill = _between(_openWidths);
                    final left = _between(_openCenters) - pill / 2;
                    const top = (_barHeight - _pillHeight) / 2;
                    final closed = (width - 2 * _inset - pill) / (appTabs.length - 1);
                    final widths = [
                      for (final (i, open) in _openWidths.indexed)
                        closed + _open(i) * (open - closed),
                    ];
                    return CustomPaint(
                      painter: _BarPainter(
                        bumpX: widths.take(_to).fold(_inset, (x, w) => x + w) + widths[_to] / 2,
                        bump: _bump,
                      ),
                      child: Stack(
                        children: [
                          Material(
                            type: MaterialType.transparency,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: _inset),
                              child: Row(
                                children: [for (final (i, w) in widths.indexed) _tab(i, w)],
                              ),
                            ),
                          ),
                          // Isi putihnya terpotong bentuk kapsul, jadi warnanya berganti tepat di
                          // tepi penanda.
                          Positioned(
                            key: AppBottomNav.pillKey,
                            left: left,
                            top: top,
                            width: pill,
                            height: _pillHeight,
                            child: IgnorePointer(
                              child: ExcludeSemantics(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(_pillHeight / 2),
                                  child: ColoredBox(
                                    color: AppColors.zamrud,
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          left: _inset - left,
                                          top: -top,
                                          width: width - 2 * _inset,
                                          height: _barHeight,
                                          child: Row(
                                            children: [
                                              for (final (i, w) in widths.indexed)
                                                SizedBox(
                                                  width: w,
                                                  child: _content(i, style, scaler),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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

/// Kapsul putih bergaris dengan lekukan di tepi bawah. [bump] 0 rata, 1 paling tinggi.
class _BarPainter extends CustomPainter {
  const _BarPainter({required this.bumpX, required this.bump});

  final double bumpX;
  final double bump;

  @override
  void paint(Canvas canvas, Size size) {
    var bar = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)));
    if (bump > 0) {
      final bottom = size.height + 1;
      final top = bottom - 10 * bump;
      final notch = Path()
        ..moveTo(bumpX - 15, bottom)
        ..cubicTo(bumpX - 7, bottom, bumpX - 6, top, bumpX, top)
        ..cubicTo(bumpX + 6, top, bumpX + 7, bottom, bumpX + 15, bottom)
        ..close();
      bar = Path.combine(PathOperation.difference, bar, notch);
    }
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
  bool shouldRepaint(_BarPainter oldDelegate) =>
      oldDelegate.bumpX != bumpX || oldDelegate.bump != bump;
}
