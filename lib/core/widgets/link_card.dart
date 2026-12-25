import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_card.dart';
import 'app_icon.dart';
import 'icon_tile.dart';

/// Baris menu dengan ikon dan panah.
class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = AppColors.pudar,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        IconTile(color: iconColor, child: icon),
        const SizedBox(width: 13),
        Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
        const AppIcon('next', size: 20),
      ],
    ),
  );
}
