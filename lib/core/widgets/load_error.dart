import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_button.dart';
import 'jati_bubble.dart';

/// Kondisi gagal memuat dengan tombol coba lagi.
class LoadError extends StatelessWidget {
  const LoadError({
    super.key,
    required this.message,
    required this.onRetry,
    this.label = 'Coba lagi',
  });

  final String message;
  final VoidCallback onRetry;
  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(screenPadding),
      child: Column(
        children: [
          JatiBubble(message, pose: 'berpikir'),
          const SizedBox(height: 20),
          AppButton(label: label, onPressed: onRetry),
        ],
      ),
    ),
  );
}
