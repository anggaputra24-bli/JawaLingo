import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';

/// Tanda silang tanpa lingkaran untuk menutup kuis dan hasilnya.
class PlainCloseButton extends StatelessWidget {
  const PlainCloseButton({super.key, required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(backgroundColor: Colors.transparent, side: BorderSide.none),
    icon: const AppIcon('x'),
  );
}

/// Tombol kembali dengan judul di tengah.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.onBack});

  final String title;

  /// Bawaannya menutup halaman ini.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: 'Kembali',
        onPressed: onBack ?? () => Navigator.maybePop(context),
        icon: const AppIcon('back'),
      ),
      Expanded(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(width: 48), // menyeimbangkan tombol kembali
    ],
  );
}
