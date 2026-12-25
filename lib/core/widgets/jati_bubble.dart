import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../aksara.dart';

/// Jati dengan balon ucapan. Tinggi balon mengikuti isi, jadi teks tidak terpotong.
class JatiBubble extends StatelessWidget {
  const JatiBubble(this.text, {super.key, this.pose = 'sapa'});

  final String text;

  /// Nama berkas `assets/images/jati_<pose>.svg`.
  final String pose;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      SvgPicture.asset(
        'assets/images/jati_$pose.svg',
        width: 88,
        height: 88,
        excludeFromSemantics: true,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.krem,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
          ),
          child: Text(
            text,
            // Aksara perlu lebih besar supaya bentuknya terbaca.
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(fontWeight: FontWeight.w600, fontSize: hasAksara(text) ? 20 : null),
            semanticsLabel: aksaraLabel(text),
          ),
        ),
      ),
    ],
  );
}
