import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_icon.dart';
import 'press_effect.dart';

/// Kartu berwarna dengan gambar di kanan.
class ArtCard extends StatelessWidget {
  const ArtCard({
    super.key,
    required this.label,
    required this.title,
    required this.image,
    required this.color,
    this.subtitle,
    this.action,
    this.onTap,
  });

  final String label;
  final String title;
  final String? subtitle;

  /// Nama berkas `assets/images/<image>.svg`.
  final String image;
  final Color color;

  /// Teks ajakan di bawah judul.
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Teks besar butuh seluruh lebar kartu, jadi gambarnya mengalah.
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;
    return PressEffect(
      enabled: onTap != null,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 140),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 20, 4, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: text.labelSmall),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          style: text.headlineMedium!.copyWith(fontSize: action == null ? 20 : 22),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 6),
                          Text(subtitle!, style: text.bodyMedium!.copyWith(color: AppColors.redup)),
                        ],
                        if (action != null) ...[
                          const SizedBox(height: 20),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  action!,
                                  style: text.bodyLarge!.copyWith(
                                    color: AppColors.zamrud,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const AppIcon('arrow'),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!largeText)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SvgPicture.asset(
                      'assets/images/$image.svg',
                      width: action == null ? 122 : 146,
                      height: action == null ? 122 : 146,
                      excludeFromSemantics: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
