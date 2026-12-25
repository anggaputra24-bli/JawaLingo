import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';

/// Tombol kembali dengan judul di tengah.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: 'Kembali',
        onPressed: () => Navigator.maybePop(context),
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
