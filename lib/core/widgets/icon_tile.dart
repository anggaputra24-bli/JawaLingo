import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Kotak membulat berisi ikon atau gambar kecil.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.child, this.size = 45, this.color = AppColors.pucat});

  final Widget child;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
    child: child,
  );
}
