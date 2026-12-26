import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/press_effect.dart';
import '../../../core/widgets/xp_pill.dart';
import '../../auth/data/session.dart';
import '../../learn/domain/mission.dart';
import '../../learn/presentation/learn_view.dart';
import '../../quiz/domain/progress.dart';
import '../../quiz/presentation/pending_card.dart';
import 'week_row.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final name = ref.watch(sessionProvider).value?.displayName ?? '';
    final now = ref.watch(nowProvider);
    return SafeArea(
      child: LearnDataView(
        builder: (data) {
          final progress = data.progress;
          return ListView(
            padding: const EdgeInsets.all(screenPadding),
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  SvgPicture.asset(
                    'assets/images/logo_utama.svg',
                    height: 32,
                    semanticsLabel: 'Jawalingo',
                  ),
                  Wrap(
                    spacing: 8,
                    children: [StreakPill(progress.streakAt(now)), XpPill(progress.xp)],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Halo, $name!', style: text.headlineMedium),
              Text(
                'Ayo, sinau basa Jawa bareng Jati.',
                style: text.bodyMedium!.copyWith(color: AppColors.redup),
              ),
              const SizedBox(height: 20),
              PendingCard(data: data),
              _Recommendation(
                mission: progress.recommend(data.content.missions),
                total: data.content.missions.length,
                progress: progress,
              ),
              const SizedBox(height: 16),
              AppCard(
                onTap: () => context.push('/target'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      children: [
                        Text('Target harian', style: text.titleMedium),
                        Text(
                          '${progress.reachedTargetAt(now) ? 1 : 0}/1 kuis',
                          style: text.bodyMedium!.copyWith(
                            color: AppColors.zamrud,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    WeekRow(progress: progress, now: now),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Pilihan Untukmu', style: text.titleLarge),
                  TextButton(
                    onPressed: () => context.go('/belajar'),
                    child: const Text('Semua misi'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Pick(
                        label: 'KATA PILIHAN',
                        title: data.content.dictionary.first.krama!,
                        image: 'buku',
                        color: AppColors.pucat,
                        onTap: () => context.push('/kata/${data.content.dictionary.first.wordId}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Pick(
                        label: 'CERITA BUDAYA',
                        title: data.content.articles.first.name,
                        image: 'batik',
                        color: AppColors.krem,
                        labelColor: AppColors.soga,
                        onTap: () =>
                            context.push('/bacaan/${data.content.articles.first.articleId}'),
                      ),
                    ),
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

/// Misi yang disarankan, atau ajakan memilih latihan jika semua nilai sempurna.
class _Recommendation extends StatelessWidget {
  const _Recommendation({required this.mission, required this.total, required this.progress});

  final Mission? mission;
  final int total;
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mission = this.mission;
    // Teks besar butuh seluruh lebar kartu, jadi gambar Jati mengalah.
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/images/lanskap.svg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          if (!largeText)
            Positioned(
              right: 4,
              bottom: -2,
              child: SvgPicture.asset(
                'assets/images/jati_kedip.svg',
                height: 186,
                excludeFromSemantics: true,
              ),
            ),
          FractionallySizedBox(
            widthFactor: largeText ? 1 : 0.62,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 209),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.krem,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        child: Text(
                          mission == null
                              ? 'SEMUA MISI'
                              : 'MISI ${missionNumber(mission)} / ${total.toString().padLeft(2, '0')}',
                          style: text.labelSmall!.copyWith(color: AppColors.soga),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(mission?.title ?? 'Nilaimu sempurna!', style: text.titleLarge),
                    const SizedBox(height: 16),
                    PressEffect(
                      enabled: true,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(155, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(cornerRadius),
                          ),
                          textStyle: text.bodyMedium!.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Text(
                          mission == null
                              ? 'Pilih latihan'
                              : progress.isPassed(mission.missionId)
                              ? 'Latihan lagi'
                              : progress.bestScores.isEmpty
                              ? 'Mulai belajar'
                              : 'Lanjut belajar',
                        ),
                        onPressed: () => mission == null
                            ? context.go('/belajar')
                            : openMission(context, mission),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.title,
    required this.image,
    required this.color,
    this.labelColor = AppColors.zamrud,
    required this.onTap,
  });

  final String label;
  final String title;
  final String image;
  final Color color;
  final Color labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PressEffect(
      enabled: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 13, 6, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.labelSmall!.copyWith(color: labelColor)),
                const SizedBox(height: 4),
                Text(title, style: text.titleMedium),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppIcon('arrow'),
                    // Bagian bawah gambar terpotong tepi kartu seperti di desain.
                    ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: 0.94,
                        child: SvgPicture.asset(
                          'assets/images/$image.svg',
                          height: 74,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
