import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/press_effect.dart';

/// Dua puluh aksara dasar.
class AksaraPage extends StatelessWidget {
  const AksaraPage({super.key});

  @override
  Widget build(BuildContext context) => const _GlyphTablePage(
    title: 'Aksara Jawa',
    eyebrow: 'HANACARAKA',
    heading: 'Dua puluh aksara dasar',
    intro: 'Urut dari ha sampai nga. Ketuk satu huruf untuk melihatnya lebih besar.',
    glyphs: aksaraNglegena,
    noun: 'Aksara',
    positionNoun: 'Huruf',
  );
}

/// Sepuluh angka Jawa dan cara menulisnya di dalam kalimat.
class AngkaPage extends StatelessWidget {
  const AngkaPage({super.key});

  // Contoh dari "Materi Aksara Jawa" bagian D.
  static const _examples = [('Pandhawa 5', 5), ('Wali 9', 9), ('Umuré 28 tahun', 28)];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _GlyphTablePage(
      title: 'Angka Jawa',
      eyebrow: 'ANGKA',
      heading: 'Angka 0 sampai 9',
      intro: 'Ketuk satu angka untuk melihatnya lebih besar.',
      glyphs: angkaJawa,
      noun: 'Angka',
      longTails: true,
      footer: [
        const SizedBox(height: 20),
        Text('Di dalam kalimat', style: text.titleLarge),
        const SizedBox(height: 8),
        Text(
          'Angka Jawa diapit tanda pada pangkat (꧇). Beberapa angka mirip huruf, '
          'misalnya 1 (꧑) dan ga (ꦒ).',
          semanticsLabel: 'Angka Jawa diapit tanda pada pangkat. Beberapa angka mirip huruf, misalnya 1 dan ga.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: 16),
        for (final (sentence, number) in _examples)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tulisAngkaJawa(number),
                    semanticsLabel: '$number dalam angka Jawa',
                    style: text.headlineMedium!.copyWith(
                      color: AppColors.zamrud,
                      height: _tailHeight,
                    ),
                  ),
                  Text(sentence, style: text.titleMedium),
                ],
              ),
            ),
          ),
        Text(
          'Sumber: Materi Aksara Jawa, Setya Amrih Prasaja, S.S.',
          style: text.bodyMedium!.copyWith(color: AppColors.redup),
        ),
      ],
    );
  }
}

/// Tinggi baris supaya ekor angka 2, 3, dan 5 tidak menimpa teks di bawahnya.
const _tailHeight = 1.9;

/// Tabel aksara lima kolom. Yang diketuk tampil besar di atas bersama bacaannya.
class _GlyphTablePage extends StatefulWidget {
  const _GlyphTablePage({
    required this.title,
    required this.eyebrow,
    required this.heading,
    required this.intro,
    required this.glyphs,
    required this.noun,
    this.positionNoun,
    this.longTails = false,
    this.footer = const [],
  });

  final String title;
  final String eyebrow;
  final String heading;
  final String intro;
  final List<(String, String)> glyphs;
  final String noun;

  /// Kosong jika urutannya tidak perlu disebut.
  final String? positionNoun;
  final bool longTails;
  final List<Widget> footer;

  @override
  State<_GlyphTablePage> createState() => _GlyphTablePageState();
}

class _GlyphTablePageState extends State<_GlyphTablePage> {
  static const _columns = 5;
  static const _gap = 7.0;

  var _selected = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final glyphs = widget.glyphs;
    final (glyph, sound) = glyphs[_selected];
    final position = widget.positionNoun == null
        ? null
        : '${widget.positionNoun} ke-${_selected + 1} dari ${glyphs.length}';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(screenPadding),
          children: [
            PageHeader(title: widget.title),
            const SizedBox(height: 28),
            Text(widget.eyebrow, style: text.labelSmall),
            Text(widget.heading, style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              widget.intro,
              style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
            ),
            const SizedBox(height: 20),
            Semantics(
              liveRegion: true,
              label: ['${widget.noun} $sound', ?position].join(', '),
              excludeSemantics: true,
              child: AppCard(
                color: AppColors.pucat,
                child: Column(
                  children: [
                    Text(
                      glyph,
                      textScaler: TextScaler.noScaling, // sudah besar
                      style: text.headlineMedium!.copyWith(
                        fontSize: 88,
                        color: AppColors.zamrud,
                        height: widget.longTails ? _tailHeight : null,
                      ),
                    ),
                    Text(sound, style: text.headlineMedium),
                    if (position != null)
                      Text(position, style: text.bodyMedium!.copyWith(color: AppColors.redup)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (var row = 0; row < glyphs.length; row += _columns)
              Padding(
                padding: const EdgeInsets.only(bottom: _gap),
                child: Row(
                  spacing: _gap,
                  children: [
                    for (var i = row; i < row + _columns; i++)
                      Expanded(
                        child: _LetterTile(
                          letter: glyphs[i],
                          noun: widget.noun,
                          longTails: widget.longTails,
                          selected: i == _selected,
                          onTap: () => setState(() => _selected = i),
                        ),
                      ),
                  ],
                ),
              ),
            ...widget.footer,
          ],
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.letter,
    required this.noun,
    required this.longTails,
    required this.selected,
    required this.onTap,
  });

  final (String, String) letter;
  final String noun;
  final bool longTails;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (glyph, sound) = letter;
    return Semantics(
      button: true,
      selected: selected,
      label: '$noun $sound',
      excludeSemantics: true,
      onTap: onTap,
      child: PressEffect(
        enabled: true,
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
                    height: MediaQuery.textScalerOf(context).scale(longTails ? 56 : 36),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        glyph,
                        style: text.headlineMedium!.copyWith(
                          color: selected ? AppColors.putih : AppColors.zamrud,
                          height: longTails ? _tailHeight : null,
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
      ),
    );
  }
}
