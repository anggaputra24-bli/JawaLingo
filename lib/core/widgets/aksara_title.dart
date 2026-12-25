import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../aksara.dart';

/// Judul Latin dengan tulisan aksaranya di atas, jika ada di [judulAksara].
class AksaraTitle extends StatelessWidget {
  const AksaraTitle(this.title, {super.key, required this.style, this.centered = false});

  final String title;
  final TextStyle style;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? TextAlign.center : TextAlign.start;
    final latin = Text(title, textAlign: align, style: style);
    final aksara = judulAksara[title];
    if (aksara == null) return latin;
    return Column(
      crossAxisAlignment: centered ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: [
        // Pembaca layar cukup membaca judul Latinnya.
        ExcludeSemantics(
          child: Text(
            aksara,
            textAlign: align,
            // Pasangan dan sandhangan butuh ruang di atas dan bawah baris.
            style: style.copyWith(color: AppColors.zamrud, height: 1.9),
          ),
        ),
        latin,
      ],
    );
  }
}
