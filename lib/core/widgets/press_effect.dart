import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Mengecilkan [child] sedikit selama ditekan. Ketukannya tetap ditangani [child].
class PressEffect extends StatefulWidget {
  const PressEffect({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<PressEffect> createState() => _PressEffectState();
}

class _PressEffectState extends State<PressEffect> {
  /// Titik sentuh awal, atau null jika tidak ditekan.
  Offset? _start;

  void _release() {
    if (_start != null) setState(() => _start = null);
  }

  @override
  Widget build(BuildContext context) {
    final shrink = widget.enabled && _start != null && !MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (event) => setState(() => _start = event.position),
      onPointerMove: (event) {
        // Jari yang bergeser sejauh ini sedang menggulir, bukan mengetuk.
        if (_start case final start? when (event.position - start).distance > kTouchSlop) {
          _release();
        }
      },
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedScale(
        scale: shrink ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
