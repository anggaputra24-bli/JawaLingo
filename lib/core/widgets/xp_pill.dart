import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

class XpPill extends StatelessWidget {
  const XpPill(this.xp, {super.key});

  final int xp;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: AppColors.pucat, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/images/xp.svg', width: 20, excludeFromSemantics: true),
        const SizedBox(width: 6),
        Text(
          '$xp XP',
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: AppColors.zamrud, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
