import 'package:material_ui/material_ui.dart';

import 'press_effect.dart';

/// Kartu putih bergaris. Bisa diketuk jika [onTap] diisi.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.borderColor, this.onTap});

  final Widget child;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PressEffect(
    enabled: onTap != null,
    child: Card(
      color: color,
      // Kartu berwarna di desain tidak bergaris.
      shape: borderColor == null && color == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor!),
            ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}
