import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/jati_bubble.dart';
import '../../../core/widgets/page_header.dart';
import '../../quiz/data/attempt_queue.dart';
import '../../quiz/domain/progress.dart';
import '../../quiz/presentation/pending_card.dart';
import '../domain/mission.dart';
import 'learn_view.dart';

/// Materi satu misi: tujuan, pengantar, contoh, lalu tombol kuis.
class MissionPage extends ConsumerWidget {
  const MissionPage({super.key, required this.missionId});

  final String missionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MissionGate(
    missionId: missionId,
    builder: (mission, data) {
      final text = Theme.of(context).textTheme;
      // Satu hasil tertunda per akun: kuis baru menunggu yang lama tercatat.
      final hasPending = ref.watch(attemptQueueProvider).value?.pending != null;
      return Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(screenPadding),
              children: [
                PageHeader(
                  title:
                      'Misi ${missionNumber(mission)} dari '
                      '${data.content.missions.length.toString().padLeft(2, '0')}',
                ),
                const SizedBox(height: 28),
                PendingCard(data: data),
                Text(mission.category, style: text.labelSmall),
                Text(mission.title, style: text.headlineMedium),
                const SizedBox(height: 8),
                const Wrap(
                  spacing: 48,
                  runSpacing: 4,
                  children: [
                    _Fact(icon: 'clock', label: '3–5 menit'),
                    _Fact(icon: 'target', label: '$questionsPerMission soal'),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Tujuan: ${mission.objective}', style: text.bodyMedium),
                const SizedBox(height: 16),
                JatiBubble(mission.shownBody, pose: 'membaca'),
                const SizedBox(height: 24),
                Text('Contoh penggunaan', style: text.titleLarge),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final example in mission.examples) _ExampleItem(example)],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Jawab minimal $passingScore soal dengan benar untuk lulus.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(screenPadding, 8, screenPadding, 20),
            child: AppButton(
              label: 'Mulai kuis',
              onPressed: hasPending ? null : () => context.push('/kuis/${mission.missionId}'),
            ),
          ),
        ],
      );
    },
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(icon, size: 18),
      const SizedBox(width: 6),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ],
  );
}

class _ExampleItem extends StatelessWidget {
  const _ExampleItem(this.example);

  final Example example;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.daun, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            example.jawa,
            style: (hasAksara(example.jawa) ? text.headlineMedium! : text.titleMedium!).copyWith(
              color: AppColors.zamrud,
            ),
            semanticsLabel: aksaraLabel(example.jawa),
          ),
          Text(example.arti, style: text.bodySmall),
        ],
      ),
    );
  }
}
