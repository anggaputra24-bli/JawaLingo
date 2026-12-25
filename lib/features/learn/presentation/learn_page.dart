import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/xp_pill.dart';
import '../../quiz/domain/progress.dart';
import '../domain/mission.dart';
import 'learn_view.dart';

const _missionIcons = ['sun', 'dict', 'chat', 'user', 'chat', 'chat', 'edit', 'temple'];

/// Katalog misi.
class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LearnDataView(
      builder: (data) {
        final text = Theme.of(context).textTheme;
        final (:content, :progress) = data;
        final missions = [...content.missions]..sort((a, b) => a.order.compareTo(b.order));
        final passed = missions.where((m) => progress.isPassed(m.missionId)).length;
        return ListView(
          padding: const EdgeInsets.all(screenPadding),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text('Sinau basa', style: text.headlineMedium),
                XpPill(progress.xp),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Belajar selangkah demi selangkah.',
              style: text.bodyMedium!.copyWith(color: AppColors.redup),
            ),
            const SizedBox(height: 20),
            AppCard(
              color: AppColors.pucat,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text('Perjalananmu', style: text.titleMedium),
                      Text(
                        '$passed/${missions.length} misi lulus',
                        style: text.bodyMedium!.copyWith(
                          color: AppColors.zamrud,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: passed / missions.length,
                      backgroundColor: AppColors.putih,
                    ),
                  ),
                ],
              ),
            ),
            for (final mission in missions)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _MissionCard(
                  mission: mission,
                  status: progress.statusOf(mission, missions),
                  bestScore: progress.bestScores[mission.missionId],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission, required this.status, required this.bestScore});

  final Mission mission;
  final MissionStatus status;
  final int? bestScore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (label, icon) = switch (status) {
      MissionStatus.locked => ('TERKUNCI', 'lock'),
      MissionStatus.available => ('TERSEDIA', 'next'),
      MissionStatus.needsPractice => ('PERLU LATIHAN', 'redo'),
      MissionStatus.passed => ('LULUS', 'tick'),
    };
    final locked = status == MissionStatus.locked;
    final open = status == MissionStatus.available || status == MissionStatus.needsPractice;
    final accent = locked ? AppColors.redup : AppColors.zamrud;

    return AppCard(
      color: locked
          ? AppColors.pudar
          : open
          ? AppColors.pucat
          : null,
      borderColor: open ? AppColors.zamrud : null,
      onTap: () => context.push('/materi/${mission.missionId}'),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: locked
                  ? AppColors.latar
                  : open
                  ? AppColors.zamrud
                  : AppColors.pucat,
              borderRadius: BorderRadius.circular(cornerRadius),
            ),
            child: AppIcon(
              _missionIcons[mission.order - 1],
              color: open ? AppColors.putih : accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MISI ${missionNumber(mission)} / $label',
                  style: text.labelSmall!.copyWith(color: accent),
                ),
                Text(
                  mission.title,
                  style: text.titleMedium!.copyWith(color: locked ? AppColors.redup : null),
                ),
                if (locked)
                  Text(
                    'Luluskan Misi ${(mission.order - 1).toString().padLeft(2, '0')} dulu',
                    style: text.bodySmall,
                  ),
                if (bestScore != null)
                  Text('Nilai terbaik $bestScore/$questionsPerMission', style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppIcon(icon, color: accent),
        ],
      ),
    );
  }
}
