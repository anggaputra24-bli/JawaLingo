import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/content/content.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/art_card.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/press_effect.dart';
import '../../learn/presentation/content_view.dart';
import '../domain/article.dart';
import 'article_art.dart';
import 'culture_page.dart';

/// Satu bacaan. Istilah terkait dibuka di atasnya, jadi posisi baca bertahan.
class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ContentView(
        builder: (content) {
          final article = content.articles.where((a) => a.articleId == articleId).firstOrNull;
          return article == null
              ? LoadError(
                  message: 'Bacaan ini tidak ditemukan.',
                  label: 'Lihat semua bacaan',
                  onRetry: () => context.go('/budaya'),
                )
              : _buildArticle(context, article, content);
        },
      ),
    ),
  );

  Widget _buildArticle(BuildContext context, Article article, Content content) {
    final text = Theme.of(context).textTheme;
    final art = articleArt(articleId);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(title: article.name),
                const SizedBox(height: 22),
                ArtCard(
                  label: article.category,
                  title: article.title,
                  image: art.image,
                  color: art.color,
                ),
                const SizedBox(height: 18),
                Text(article.body, style: text.bodyMedium),
                const SizedBox(height: 24),
                Text('Istilah terkait', style: text.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final word in content.dictionary)
                      if (article.wordIds.contains(word.wordId))
                        _Term(
                          label: word.artiIndonesia,
                          onTap: () => context.push('/kata/${word.wordId}?dari=bacaan'),
                        ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Sumber: ${article.source ?? 'belum dicantumkan'}',
                  style: text.bodyMedium!.copyWith(color: AppColors.redup),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(screenPadding, 8, screenPadding, 20),
          child: AppButton(
            label: 'Coba kuis budaya',
            onPressed: () => context.push('/materi/$cultureMissionId'),
          ),
        ),
      ],
    );
  }
}

class _Term extends StatelessWidget {
  const _Term({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressEffect(
    enabled: true,
    child: Material(
      color: AppColors.pucat,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: AppColors.zamrud, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 24),
              const AppIcon('next', size: 18),
            ],
          ),
        ),
      ),
    ),
  );
}
