import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/content/content.dart';
import '../../../core/widgets/aksara_title.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/art_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../learn/presentation/content_view.dart';
import '../domain/dictionary_entry.dart';
import '../domain/word_search.dart';

/// Kamus. Detail kata dibuka di atas halaman ini, jadi pencarian dan posisi gulirnya bertahan.
class DictionaryPage extends StatefulWidget {
  const DictionaryPage({super.key});

  @override
  State<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends State<DictionaryPage> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  var _filter = WordFilter.semua;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _show({WordFilter? filter, bool clear = false}) {
    setState(() {
      _filter = filter ?? _filter;
      if (clear) _query.clear();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => SafeArea(child: ContentView(builder: _buildList));

  Widget _buildList(Content content) {
    final text = Theme.of(context).textTheme;
    final searching = _query.text.trim().isNotEmpty;
    final words = searchWords(content.dictionary, _filter, _query.text);
    final featured = content.dictionary.first;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(screenPadding),
      children: [
        const SizedBox(height: 14),
        AksaraTitle('Bausastra', style: text.headlineMedium!),
        const SizedBox(height: 8),
        Text(
          'Kamus bahasa Indonesia dan Jawa',
          style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _query,
          focusNode: _focus,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          onChanged: (_) => _show(),
          style: text.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Cari kata, misalnya makan',
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 16, right: 12),
              child: AppIcon('search'),
            ),
            prefixIconConstraints: const BoxConstraints(),
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Kosongkan pencarian',
                    onPressed: () => _show(clear: true),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      side: BorderSide.none,
                    ),
                    icon: const AppIcon('x'),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          children: [
            for (final filter in WordFilter.values)
              ChoiceChip(
                label: Text(filter.label),
                labelPadding: const EdgeInsets.symmetric(horizontal: 9),
                selected: filter == _filter,
                onSelected: (_) => _show(filter: filter),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (!searching && _filter == WordFilter.semua) ...[
          ArtCard(
            label: 'KATA PILIHAN',
            title: featured.krama!,
            subtitle: '${featured.artiIndonesia} dalam krama',
            image: 'buku',
            color: AppColors.pucat,
            onTap: () => _open(featured),
          ),
          const SizedBox(height: 22),
        ],
        Semantics(
          liveRegion: searching,
          label: searching ? '${words.length} kata ditemukan' : null,
          child: Text(searching ? 'Hasil pencarian' : 'Daftar kata', style: text.titleLarge),
        ),
        const SizedBox(height: 12),
        if (words.isEmpty)
          ..._notFound(text)
        else
          for (final word in words)
            _WordRow(
              title: _filter.titleOf(word)!,
              subtitle: _filter.subtitleOf(word),
              aksara: _filter.aksaraOf(word),
              onTap: () => _open(word),
            ),
        if (searching && words.isNotEmpty) ...[
          const SizedBox(height: 28),
          TextButton(
            onPressed: () {
              _show(clear: true);
              _focus.requestFocus();
            },
            child: const Text('Coba pencarian lain'),
          ),
          const SizedBox(height: 28),
          AppButton(
            label: 'Lihat semua kata',
            secondary: true,
            onPressed: () => _show(filter: WordFilter.semua, clear: true),
          ),
        ],
      ],
    );
  }

  List<Widget> _notFound(TextTheme text) => [
    const SizedBox(height: 16),
    SvgPicture.asset('assets/images/jati_berpikir.svg', height: 160, excludeFromSemantics: true),
    const SizedBox(height: 16),
    Text('Kata belum tersedia', textAlign: TextAlign.center, style: text.titleLarge),
    const SizedBox(height: 10),
    Text(
      'Periksa ejaan atau coba kata lain.',
      textAlign: TextAlign.center,
      style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
    ),
    const SizedBox(height: 40),
    AppButton(label: 'Hapus pencarian', secondary: true, onPressed: () => _show(clear: true)),
  ];

  void _open(DictionaryEntry word) {
    _focus.unfocus();
    context.push('/kata/${word.wordId}');
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.title,
    required this.subtitle,
    required this.aksara,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String aksara;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.garis)),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: IconTile(
                size: 46,
                child: Text(
                  title.characters.first,
                  textScaler: TextScaler.noScaling,
                  style: text.bodyLarge!.copyWith(
                    color: AppColors.zamrud,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  Text(subtitle, style: text.bodyMedium!.copyWith(color: AppColors.redup)),
                  if (aksara.isNotEmpty)
                    // Pembaca layar sudah menyebut bentuk Latinnya.
                    ExcludeSemantics(
                      child: Text(
                        aksara,
                        // Pasangan dan sandhangan butuh ruang di atas dan bawah baris.
                        style: text.bodyLarge!.copyWith(color: AppColors.zamrud, height: 1.9),
                      ),
                    ),
                ],
              ),
            ),
            const AppIcon('next', size: 20),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
