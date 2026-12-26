import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'press_effect.dart';

/// Tombol lebar penuh. `onPressed: null` membuatnya nonaktif.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) => PressEffect(
    enabled: onPressed != null,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(55),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        backgroundColor: secondary ? AppColors.pucat : AppColors.zamrud,
        foregroundColor: secondary ? AppColors.zamrud : AppColors.putih,
        disabledBackgroundColor: AppColors.latar,
        disabledForegroundColor: AppColors.abu,
        textStyle: Theme.of(context).textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerRadius)),
      ),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
