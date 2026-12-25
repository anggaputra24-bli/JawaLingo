import 'package:material_ui/material_ui.dart';

/// Kartu putih bergaris. Bisa diketuk jika [onTap] diisi.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.onTap});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}
