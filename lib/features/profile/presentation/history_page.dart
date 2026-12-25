import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/wib_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/done_badge.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/page_header.dart';
import '../../learn/data/learn_data.dart';
import '../../learn/presentation/learn_view.dart';
import '../../quiz/domain/attempt.dart';
import '../../quiz/domain/progress.dart';
import '../../quiz/presentation/result_view.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: LearnDataView(
        builder: (data) => switch (ref.watch(attemptsProvider)) {
          AsyncValue(:final value?) => _History(
            data: data,
            attempts: value,
            now: ref.watch(nowProvider),
          ),
          AsyncError() => LoadError(
            message: 'Riwayat belum bisa dimuat. Periksa koneksi internetmu.',
            onRetry: () => ref.invalidate(attemptsProvider),
          ),
          _ => const Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat riwayat')),
        },
      ),
    ),
  );
}

class _History extends StatelessWidget {
  const _History({required this.data, required this.attempts, required this.now});

  final LearnData data;
  final List<AttemptRecord> attempts;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = data.progress;
    final today = wibDate(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    bool isThisWeek(AttemptRecord record) => !wibDate(record.attempt.finishedAt).isBefore(monday);

    return ListView(
      padding: const EdgeInsets.all(screenPadding),
      children: [
        const PageHeader(title: 'Riwayat belajar'),
        const SizedBox(height: 28),
        AppCard(
          color: AppColors.pucat,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/images/streak.svg',
                  height: 64,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${progress.streakAt(now)} hari beruntun', style: text.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        '${progress.correctQuestionIds.length} soal benar  ·  ${progress.xp} XP',
                        style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        if (attempts.isEmpty) ...[
          Text('Belum ada riwayat', style: text.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Selesaikan satu kuis, lalu hasilnya muncul di sini.',
            style: text.bodyLarge!.copyWith(fontSize: 15, color: AppColors.redup),
          ),
        ],
        for (final (title, records) in [
          ('Minggu ini', attempts.where(isThisWeek).toList()),
          ('Sebelumnya', attempts.where((r) => !isThisWeek(r)).toList()),
        ])
          if (records.isNotEmpty) ...[
            Text(title, style: text.titleLarge),
            const SizedBox(height: 16),
            for (final record in records)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AttemptCard(data: data, record: record),
              ),
            const SizedBox(height: 16),
          ],
        const SizedBox(height: 24),
        AppButton(label: 'Pilih misi berikutnya', onPressed: () => context.go('/belajar')),
      ],
    );
  }
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard({required this.data, required this.record});

  final LearnData data;
  final AttemptRecord record;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final attempt = record.attempt;
    final mission = data.content.missions
        .where((m) => m.missionId == attempt.missionId)
        .firstOrNull;
    // Soal versi lama sudah tidak ada di aplikasi, jadi jawabannya tidak bisa ditinjau.
    final reviewable = mission?.version == attempt.version;
    final passed = record.score >= passingScore;
    return AppCard(
      onTap: reviewable
          ? () => openReview(
              context,
              mission!,
              data.content.questionsOf(attempt.missionId),
              attempt,
              canRestart: false,
            )
          : null,
      child: Row(
        children: [
          IconTile(
            color: passed ? AppColors.pucat : AppColors.krem,
            child: passed ? const DoneBadge(size: 21) : const AppIcon('redo', size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mission?.title ?? 'Misi lama', style: text.titleMedium),
                Text(
                  [
                    if (mission != null) 'Misi ${missionNumber(mission)}',
                    '${record.score}/$questionsPerMission benar',
                    '+${record.xpDelta} XP',
                  ].join('  ·  '),
                  style: text.bodySmall,
                ),
                Text(
                  !reviewable
                      ? 'Materinya sudah diperbarui'
                      : passed
                      ? 'Lulus'
                      : 'Belum lulus',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          if (reviewable) const AppIcon('next', size: 20),
        ],
      ),
    );
  }
}
