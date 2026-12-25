import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../learn/data/learn_data.dart';
import '../../learn/domain/mission.dart';
import '../../learn/domain/question.dart';
import '../../learn/presentation/learn_view.dart';
import '../domain/attempt.dart';
import '../domain/progress.dart';
import 'pending_card.dart';
import 'review_page.dart';

/// Hasil satu percobaan, lulus maupun belum.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.mission,
    required this.missions,
    required this.questions,
    required this.attempt,
    required this.result,
    required this.onRestart,
  });

  final Mission mission;
  final List<Mission> missions;
  final List<Question> questions;
  final Attempt attempt;
  final AttemptResult result;
  final VoidCallback onRestart;

  Future<void> _review(BuildContext context) async {
    final restart = await openReview(context, mission, questions, attempt);
    if (restart == true) onRestart();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (:progress, :score, :xpDelta) = result;
    final passed = score >= passingScore;
    final best = progress.bestScores[mission.missionId]!;
    final next = missions.where((m) => m.order == mission.order + 1).firstOrNull;

    final message = passed
        ? 'Kamu lulus misi ${mission.title}.'
        : best >= passingScore
        ? 'Nilai terbaikmu tetap $best/$questionsPerMission dan misi ini tetap lulus.'
        : 'Kamu butuh minimal $passingScore jawaban benar untuk lulus. Pelajari lagi contohnya, '
              'lalu ulangi kuisnya.';
    final review = AppButton(
      label: 'Tinjau jawaban',
      secondary: true,
      onPressed: () => _review(context),
    );

    return ListView(
      padding: const EdgeInsets.all(screenPadding),
      children: [
        Row(
          children: [
            Expanded(child: Text('HASIL MISI ${missionNumber(mission)}', style: text.labelSmall)),
            IconButton(
              tooltip: 'Tutup',
              onPressed: () => context.go('/belajar'),
              icon: const AppIcon('x'),
            ),
          ],
        ),
        SvgPicture.asset(
          'assets/images/jati_${passed ? 'berhasil' : 'berpikir'}.svg',
          height: 190,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 12),
        Text(
          passed ? 'Apik tenan!' : 'Coba lagi, yuk!',
          textAlign: TextAlign.center,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          message,
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: AppColors.redup),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(value: '$score/$questionsPerMission', label: 'Benar'),
              _Stat(value: '+$xpDelta', label: 'XP baru'),
              _Stat(value: '$best/$questionsPerMission', label: 'Terbaik'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          color: AppColors.pucat,
          child: Row(
            children: [
              SvgPicture.asset('assets/images/streak.svg', width: 28, excludeFromSemantics: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Target harian tercapai', style: text.titleMedium),
                    Text(
                      '${progress.streakAt(attempt.finishedAt)} hari belajar beruntun',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (passed) ...[
          AppButton(
            label: next == null
                ? 'Kembali ke daftar misi'
                : 'Lanjut ke Misi ${missionNumber(next)}',
            onPressed: () => next == null ? context.go('/belajar') : openMission(context, next),
          ),
          const SizedBox(height: 12),
          review,
          TextButton(onPressed: onRestart, child: const Text('Ulangi kuis')),
        ] else ...[
          AppButton(label: 'Pelajari lagi', onPressed: () => openMission(context, mission)),
          const SizedBox(height: 12),
          AppButton(label: 'Ulangi kuis', secondary: true, onPressed: onRestart),
          const SizedBox(height: 12),
          review,
        ],
      ],
    );
  }
}

Future<bool?> openReview(
  BuildContext context,
  Mission mission,
  List<Question> questions,
  Attempt attempt, {
  bool canRestart = true,
}) => Navigator.push<bool>(
  context,
  MaterialPageRoute(
    builder: (_) => ReviewPage(
      mission: mission,
      questions: questions,
      answers: attempt.answers,
      canRestart: canRestart,
    ),
  ),
);

/// Hasil yang sudah aman di perangkat tetapi belum dikonfirmasi server.
class PendingResultView extends StatelessWidget {
  const PendingResultView({
    super.key,
    required this.mission,
    required this.questions,
    required this.attempt,
    required this.data,
  });

  final Mission mission;
  final List<Question> questions;
  final Attempt attempt;
  final LearnData data;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(screenPadding),
      children: [
        Text('HASIL MISI ${missionNumber(mission)}', style: text.labelSmall),
        const SizedBox(height: 12),
        SvgPicture.asset('assets/images/jati_membaca.svg', height: 170, excludeFromSemantics: true),
        const SizedBox(height: 12),
        Text('Kuismu selesai!', textAlign: TextAlign.center, style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'XP, target harian, dan misi berikutnya diperbarui setelah hasil terkirim.',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: AppColors.redup),
        ),
        const SizedBox(height: 20),
        PendingCard(data: data),
        AppButton(label: 'Kembali ke daftar misi', onPressed: () => context.go('/belajar')),
        const SizedBox(height: 12),
        AppButton(
          label: 'Tinjau jawaban',
          secondary: true,
          onPressed: () => openReview(context, mission, questions, attempt, canRestart: false),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppColors.zamrud),
          ),
          Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}
