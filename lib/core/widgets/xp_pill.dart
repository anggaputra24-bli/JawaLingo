import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

class XpPill extends StatelessWidget {
  const XpPill(this.xp, {super.key});

  final int xp;

  @override
  Widget build(BuildContext context) =>
      _Pill(image: 'xp', label: '$xp XP', color: AppColors.pucat, textColor: AppColors.zamrud);
}

class StreakPill extends StatelessWidget {
  const StreakPill(this.days, {super.key});

  final int days;

  @override
  Widget build(BuildContext context) => _Pill(
    image: 'streak',
    label: '$days',
    semanticsLabel: '$days hari belajar beruntun',
    color: AppColors.krem,
    textColor: AppColors.soga,
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.image,
    required this.label,
    required this.color,
    required this.textColor,
    this.semanticsLabel,
  });

  final String image;
  final String label;
  final Color color;
  final Color textColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/images/$image.svg', width: 20, excludeFromSemantics: true),
        const SizedBox(width: 6),
        Text(
          label,
          semanticsLabel: semanticsLabel,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: textColor, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// Bintang XP sebagai ikon.
class XpStar extends StatelessWidget {
  const XpStar({super.key});

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/images/xp.svg', width: 26, excludeFromSemantics: true);
}
