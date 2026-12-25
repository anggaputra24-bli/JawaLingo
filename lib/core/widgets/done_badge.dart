import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_icon.dart';

/// Centang putih dalam lingkaran hijau.
class DoneBadge extends StatelessWidget {
  const DoneBadge({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.15),
    decoration: const BoxDecoration(color: AppColors.daun, shape: BoxShape.circle),
    child: AppIcon('tick', color: AppColors.putih, size: size * 0.7),
  );
}
