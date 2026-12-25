import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';

/// Tabel dua puluh aksara dasar. Huruf yang diketuk tampil besar di atas bersama bunyinya.
class AksaraPage extends StatefulWidget {
  const AksaraPage({super.key});

  @override
  State<AksaraPage> createState() => _AksaraPageState();
}

class _AksaraPageState extends State<AksaraPage> {
  static const _columns = 5;
  static const _gap = 7.0;

  var _selected = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (glyph, sound) = aksaraNglegena[_selected];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(screenPadding),
          children: [
            const PageHeader(title: 'Aksara Jawa'),
            const SizedBox(height: 28),
            Text('HANACARAKA', style: text.labelSmall),
            Text('Dua puluh aksara dasar', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Urut dari ha sampai nga. Ketuk satu huruf untuk melihatnya lebih besar.',
              style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
            ),
            const SizedBox(height: 20),
            Semantics(
              liveRegion: true,
              label: 'Aksara $sound, huruf ke-${_selected + 1} dari ${aksaraNglegena.length}',
              excludeSemantics: true,
              child: AppCard(
                color: AppColors.pucat,
                child: Column(
                  children: [
                    Text(
                      glyph,
                      textScaler: TextScaler.noScaling, // sudah besar
                      style: text.headlineMedium!.copyWith(fontSize: 88, color: AppColors.zamrud),
                    ),
                    Text(sound, style: text.headlineMedium),
                    Text(
                      'Huruf ke-${_selected + 1} dari ${aksaraNglegena.length}',
                      style: text.bodyMedium!.copyWith(color: AppColors.redup),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (var row = 0; row < aksaraNglegena.length; row += _columns)
              Padding(
                padding: const EdgeInsets.only(bottom: _gap),
                child: Row(
                  spacing: _gap,
                  children: [
                    for (var i = row; i < row + _columns; i++)
                      Expanded(
                        child: _LetterTile(
                          letter: aksaraNglegena[i],
                          selected: i == _selected,
                          onTap: () => setState(() => _selected = i),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter, required this.selected, required this.onTap});

  final (String, String) letter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (glyph, sound) = letter;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Aksara $sound',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? AppColors.zamrud : AppColors.putih,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          side: BorderSide(color: selected ? AppColors.zamrud : AppColors.garis),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              children: [
                // Tingginya tetap supaya huruf lebar yang mengecil tidak membuat kotaknya timpang.
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(36),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      glyph,
                      style: text.headlineMedium!.copyWith(
                        color: selected ? AppColors.putih : AppColors.zamrud,
                      ),
                    ),
                  ),
                ),
                Text(
                  sound,
                  style: text.bodyMedium!.copyWith(color: selected ? AppColors.putih : null),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
