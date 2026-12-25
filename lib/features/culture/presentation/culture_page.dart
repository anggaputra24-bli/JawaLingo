import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/aksara_title.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/art_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/link_card.dart';
import '../../learn/presentation/learn_view.dart';
import '../../quiz/domain/progress.dart';
import 'article_art.dart';

/// Misi yang menguji isi ketiga bacaan.
const cultureMissionId = 'M08';

class CulturePage extends StatelessWidget {
  const CulturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: LearnDataView(
        builder: (data) {
          final missions = data.content.missions;
          final mission = missions.firstWhere((m) => m.missionId == cultureMissionId);
          final locked = data.progress.statusOf(mission, missions) == MissionStatus.locked;
          final previous = (mission.order - 1).toString().padLeft(2, '0');
          return ListView(
            padding: const EdgeInsets.all(screenPadding),
            children: [
              const SizedBox(height: 14),
              AksaraTitle('Jelajah budaya', style: text.headlineMedium!),
              const SizedBox(height: 8),
              Text(
                'Kenali tiga tradisi lewat cerita singkat.',
                style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
              ),
              const SizedBox(height: 24),
              for (final article in data.content.articles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ArtCard(
                    label: article.category,
                    title: article.name,
                    image: articleArt(article.articleId).image,
                    color: articleArt(article.articleId).color,
                    action: 'Baca cerita',
                    onTap: () => context.push('/bacaan/${article.articleId}'),
                  ),
                ),
              const SizedBox(height: 6),
              for (final (glyph, label, path) in [
                (aksaraNglegena.first.$1, 'Kenali 20 aksara Jawa', '/aksara'),
                (angkaJawa.first.$1, 'Kenali angka Jawa', '/angka'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: LinkCard(
                    icon: Text(
                      glyph,
                      textScaler: TextScaler.noScaling,
                      semanticsLabel: '',
                      style: text.titleLarge!.copyWith(color: AppColors.zamrud),
                    ),
                    iconColor: AppColors.pucat,
                    label: label,
                    onTap: () => context.push(path),
                  ),
                ),
              AppCard(
                // Jika terkunci, halaman misinya menjelaskan prasyarat.
                onTap: () => context.push('/materi/$cultureMissionId'),
                child: Row(
                  children: [
                    const IconTile(color: AppColors.krem, child: AppIcon('temple')),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Misi ${missionNumber(mission)} · ${mission.title}',
                            style: text.titleMedium,
                          ),
                          Text(
                            locked
                                ? 'Terkunci · Luluskan Misi $previous dulu'
                                : 'Uji pengetahuanmu',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppIcon(locked ? 'lock' : 'next', size: 20),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
