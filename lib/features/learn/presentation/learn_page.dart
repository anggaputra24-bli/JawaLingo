import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/aksara_title.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/done_badge.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/press_effect.dart';
import '../../quiz/domain/progress.dart';
import '../domain/mission.dart';
import 'learn_view.dart';

const _missionIcons = ['sun', 'dict', 'chat', 'user', 'chat', 'chat', 'edit', 'temple'];

// Misi tambahan semuanya tentang aksara, sama seperti Misi 07.
String _missionIcon(int order) => _missionIcons.elementAtOrNull(order - 1) ?? 'edit';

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
            const SizedBox(height: 14),
            AksaraTitle('Sinau basa', style: text.headlineMedium!),
            const SizedBox(height: 8),
            Text(
              'Belajar selangkah demi selangkah.',
              style: text.bodyMedium!.copyWith(color: AppColors.redup),
            ),
            const SizedBox(height: 18),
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
                  ExcludeSemantics(child: LinearProgressIndicator(value: passed / missions.length)),
                ],
              ),
            ),
            for (final mission in missions)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _MissionCard(
                  mission: mission,
                  status: progress.statusOf(mission, missions),
                  bestScore: progress.bestScores[mission.missionId],
                  firstTime: progress.bestScores.isEmpty,
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.mission,
    required this.status,
    required this.bestScore,
    required this.firstTime,
  });

  final Mission mission;
  final MissionStatus status;
  final int? bestScore;

  /// Akun ini belum pernah menyelesaikan kuis.
  final bool firstTime;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final open = status == MissionStatus.available || status == MissionStatus.needsPractice;
    final previous = (mission.order - 1).toString().padLeft(2, '0');
    final (label, trailing) = switch (status) {
      MissionStatus.locked => (
        'Terkunci · Luluskan Misi $previous dulu',
        const AppIcon('lock', color: AppColors.redup, size: 20),
      ),
      MissionStatus.available => (
        'Tersedia · ${firstTime ? 'Mulai' : 'Lanjutkan'} latihan',
        const AppIcon('next', size: 20),
      ),
      MissionStatus.needsPractice => (
        'Perlu latihan · $bestScore/$questionsPerMission',
        const AppIcon('next', size: 20),
      ),
      MissionStatus.passed => ('Lulus · $bestScore/$questionsPerMission', const DoneBadge()),
    };

    return PressEffect(
      enabled: true,
      child: Material(
        color: open ? AppColors.mentega : AppColors.putih,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: open ? BorderSide.none : const BorderSide(color: AppColors.garis),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/materi/${mission.missionId}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 8, 16, 8),
            child: Row(
              children: [
                IconTile(
                  size: 42,
                  color: switch (status) {
                    MissionStatus.passed => AppColors.pucat,
                    MissionStatus.locked => AppColors.pudar,
                    _ => AppColors.krem,
                  },
                  child: AppIcon(_missionIcon(mission.order), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(missionNumber(mission), style: text.titleMedium),
                          const SizedBox(width: 10),
                          Expanded(child: Text(mission.title, style: text.titleMedium)),
                        ],
                      ),
                      Text(
                        label,
                        style: text.bodySmall!.copyWith(fontSize: 12.5, letterSpacing: 0),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
