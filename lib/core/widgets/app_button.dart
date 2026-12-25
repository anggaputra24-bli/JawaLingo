import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_icon.dart';

/// Tombol lebar penuh. `onPressed: null` membuatnya nonaktif.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground = !enabled
        ? AppColors.abu
        : secondary
        ? AppColors.zamrud
        : AppColors.putih;
    final radius = BorderRadius.circular(cornerRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (enabled && !secondary) const BoxShadow(color: AppColors.hutan, offset: Offset(0, 3)),
        ],
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          backgroundColor: secondary ? AppColors.pucat : AppColors.zamrud,
          disabledBackgroundColor: AppColors.latar,
          foregroundColor: foreground,
          disabledForegroundColor: foreground,
          textStyle: Theme.of(context).textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, textAlign: TextAlign.center)),
            if (icon != null) ...[
              const SizedBox(width: 8),
              AppIcon(icon!, color: foreground, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
