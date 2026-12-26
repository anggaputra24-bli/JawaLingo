import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Gambar SVG yang disimpan sebagai hasil jadi, bukan digambar ulang tiap frame. Di emulator, waktu
/// gambar saat menggeser tab turun dari 27 ke 14 ms.
class AppSvg extends StatelessWidget {
  const AppSvg(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.colorFilter,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ColorFilter? colorFilter;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    path,
    width: width,
    height: height,
    fit: fit,
    colorFilter: colorFilter,
    semanticsLabel: semanticsLabel,
    excludeFromSemantics: excludeFromSemantics,
    renderingStrategy: .raster,
  );
}
