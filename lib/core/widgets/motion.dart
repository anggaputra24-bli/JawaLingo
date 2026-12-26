import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Lama gerakan, atau nol jika pengguna mematikan animasi di HP.
Duration motionTime(BuildContext context, int milliseconds) =>
    Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : milliseconds);

enum Motion {
  /// Meluncur naik sambil muncul.
  slideIn(250),

  /// Membesar sebentar.
  pop(300),

  /// Bergoyang ke kiri dan kanan.
  shake(350),

  /// Melompat masuk.
  jumpIn(400),

  /// Berayun pelan seperti menyapa.
  sway(400);

  const Motion(this.milliseconds);

  final int milliseconds;
}

/// Menggerakkan [child] sekali saat pertama tampil, lalu diam.
class MoveOnce extends StatelessWidget {
  const MoveOnce(this.motion, {super.key, required this.child});

  final Motion motion;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: motionTime(context, motion.milliseconds),
    child: child,
    // t berjalan dari 0 ke 1. Pada 1, semua gerakan kembali ke posisi asli.
    builder: (_, t, child) => switch (motion) {
      Motion.slideIn => Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      Motion.pop => Transform.scale(scale: 1 + 0.05 * sin(pi * t), child: child),
      Motion.shake => Transform.translate(
        offset: Offset(8 * (1 - t) * sin(6 * pi * t), 0),
        child: child,
      ),
      Motion.jumpIn => Transform.scale(
        scale: 0.7 + 0.3 * Curves.easeOutBack.transform(t),
        alignment: Alignment.bottomCenter,
        child: child,
      ),
      Motion.sway => Transform.rotate(
        angle: 0.06 * (1 - t) * sin(4 * pi * t),
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    },
  );
}

/// Tambahan XP yang dihitung naik dari nol.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key});

  final int value;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: IntTween(begin: 0, end: value),
    duration: motionTime(context, 800),
    builder: (_, shown, _) => Text('+$shown', semanticsLabel: '+$value'),
  );
}

/// Bilah kemajuan yang mengisi perlahan setiap nilainya berubah.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key});

  final double value;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 0.0, end: value),
    duration: motionTime(context, 400),
    curve: Curves.easeOut,
    builder: (_, shown, _) => LinearProgressIndicator(value: shown),
  );
}
