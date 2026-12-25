import 'package:material_ui/material_ui.dart';

/// Kartu putih bergaris. Bisa diketuk jika [onTap] diisi.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.borderColor, this.onTap});

  final Widget child;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    shape: borderColor == null
        ? null
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: borderColor!),
          ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}
