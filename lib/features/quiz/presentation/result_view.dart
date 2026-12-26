import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/page_header.dart';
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
        : 'Perlu $passingScore jawaban benar untuk lulus.';

    // Bukan ListView: bagian yang keluar layar akan dibuat ulang dan animasinya terulang.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('HASIL MISI ${missionNumber(mission)}', style: text.labelSmall)),
              PlainCloseButton(tooltip: 'Tutup', onPressed: () => context.go('/belajar')),
            ],
          ),
          Center(
            child: SizedBox(
              width: 250,
              height: 250,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    width: 226,
                    height: 226,
                    decoration: BoxDecoration(
                      color: passed ? AppColors.pucat : AppColors.krem,
                      shape: BoxShape.circle,
                    ),
                  ),
                  MoveOnce(
                    Motion.jumpIn,
                    child: SvgPicture.asset(
                      'assets/images/jati_${passed ? 'berhasil' : 'berpikir'}.svg',
                      height: 250,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            passed ? 'Apik tenan!' : 'Ayo coba lagi!',
            textAlign: TextAlign.center,
            style: text.headlineMedium!.copyWith(fontSize: 29),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text.bodyLarge!.copyWith(color: AppColors.redup),
          ),
          const SizedBox(height: 32),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Stat(value: Text('$score'), label: 'Jawaban benar'),
                const SizedBox(width: 12),
                _Stat(
                  value: CountUp(xpDelta),
                  label: 'XP baru',
                  color: AppColors.krem,
                  valueColor: AppColors.soga,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '$questionsPerMission soal  ·  Nilai terbaik $best/$questionsPerMission',
            textAlign: TextAlign.center,
            style: text.bodyMedium!.copyWith(color: AppColors.redup),
          ),
          const SizedBox(height: 32),
          if (passed) ...[
            AppButton(
              label: next == null ? 'Kembali ke beranda' : 'Lanjut ke misi ${missionNumber(next)}',
              onPressed: () => next == null ? context.go('/beranda') : openMission(context, next),
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Ulangi latihan', secondary: true, onPressed: onRestart),
          ] else ...[
            AppButton(label: 'Ulangi kuis', onPressed: onRestart),
            const SizedBox(height: 16),
            AppButton(
              label: 'Pelajari lagi',
              secondary: true,
              onPressed: () => openMission(context, mission),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(onPressed: () => _review(context), child: const Text('Tinjau jawaban')),
        ],
      ),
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
  const _Stat({
    required this.value,
    required this.label,
    this.color = AppColors.pucat,
    this.valueColor = AppColors.zamrud,
  });

  final Widget value;
  final String label;
  final Color color;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              DefaultTextStyle(
                style: text.headlineMedium!.copyWith(fontSize: 31, color: valueColor),
                child: value,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: text.bodyMedium!.copyWith(
                  color: AppColors.redup,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
