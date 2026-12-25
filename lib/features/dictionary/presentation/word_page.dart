import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/content/content.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/art_card.dart';
import '../../../core/widgets/jati_bubble.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/page_header.dart';
import '../../culture/presentation/article_art.dart';
import '../../learn/presentation/content_view.dart';
import '../domain/dictionary_entry.dart';

/// Detail satu kata, dibuka dari kamus atau dari istilah terkait di bacaan.
class WordPage extends StatelessWidget {
  const WordPage({super.key, required this.wordId, this.fromArticle = false});

  final String wordId;
  final bool fromArticle;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ContentView(
        builder: (content) {
          final word = content.dictionary.where((w) => w.wordId == wordId).firstOrNull;
          return word == null
              ? LoadError(
                  message: 'Kata ini tidak ditemukan.',
                  label: 'Kembali ke kamus',
                  onRetry: () => context.go('/kamus'),
                )
              : _buildWord(context, word, content);
        },
      ),
    ),
  );

  Widget _buildWord(BuildContext context, DictionaryEntry word, Content content) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium!.copyWith(color: AppColors.redup);
    final cultural = word.category == 'budaya';
    final article = content.articles.where((a) => a.wordIds.contains(wordId)).firstOrNull;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(screenPadding),
            children: [
              const PageHeader(title: 'Detail kata'),
              const SizedBox(height: 28),
              ArtCard(
                label: cultural ? 'ISTILAH BUDAYA' : 'BAHASA INDONESIA',
                title: word.artiIndonesia,
                image: cultural && article != null ? articleArt(article.articleId).image : 'buku',
                color: cultural ? AppColors.krem : AppColors.pucat,
              ),
              const SizedBox(height: 22),
              if (cultural)
                _Equivalent(label: 'Istilah Jawa', word: word.istilahJawa)
              else ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Equivalent(label: 'Ngoko', word: word.ngoko),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Equivalent(label: 'Krama', word: word.krama),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (word.honorific == null)
                  Text('Bentuk khusus untuk menghormati orang lain belum tercatat.', style: muted)
                else
                  _Equivalent(label: 'Untuk menghormati orang lain', word: word.honorific),
              ],
              const SizedBox(height: 32),
              Text('Contoh kalimat', style: text.titleLarge),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.daun, width: 4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(word.example.jawa, style: text.titleMedium!.copyWith(fontSize: 17)),
                    const SizedBox(height: 8),
                    Text(
                      word.example.arti,
                      style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
                    ),
                  ],
                ),
              ),
              if (word.usage != null) ...[
                const SizedBox(height: 32),
                JatiBubble(word.usage!, pose: 'membaca'),
              ],
              const SizedBox(height: 20),
              Text('Sumber: ${word.source ?? 'belum dicantumkan'}', style: muted),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(screenPadding, 8, screenPadding, 20),
          child: fromArticle
              ? AppButton(label: 'Kembali ke bacaan', onPressed: context.pop)
              : AppButton(label: 'Kembali ke kamus', onPressed: () => context.go('/kamus')),
        ),
      ],
    );
  }
}

class _Equivalent extends StatelessWidget {
  const _Equivalent({required this.label, required this.word});

  final String label;
  final String? word;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium!.copyWith(color: AppColors.redup);
    return MergeSemantics(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: muted),
            const SizedBox(height: 6),
            if (word == null)
              Text('Belum tersedia', style: muted)
            else
              Text(word!, style: text.titleLarge),
          ],
        ),
      ),
    );
  }
}
