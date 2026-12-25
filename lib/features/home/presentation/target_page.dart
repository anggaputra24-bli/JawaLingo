import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/jati_bubble.dart';
import '../../../core/widgets/page_header.dart';
import '../../learn/presentation/learn_view.dart';
import 'week_row.dart';

/// Target harian dan hari belajar beruntun.
class TargetPage extends ConsumerWidget {
  const TargetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final now = ref.watch(nowProvider);
    return Scaffold(
      body: SafeArea(
        child: LearnDataView(
          builder: (data) {
            final reached = data.progress.reachedTargetAt(now);
            final streak = data.progress.streakAt(now);
            final mission = data.progress.recommend(data.content.missions);
            return ListView(
              padding: const EdgeInsets.all(screenPadding),
              children: [
                const PageHeader(title: 'Target harian'),
                const SizedBox(height: 20),
                JatiBubble(
                  reached
                      ? 'Target hari ini tercapai. Sampai ketemu besok!'
                      : 'Selesaikan satu kuis hari ini, yuk!',
                  pose: reached ? 'berhasil' : 'sapa',
                ),
                const SizedBox(height: 20),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Hari ini ${reached ? 1 : 0}/1 kuis', style: text.titleMedium),
                      const SizedBox(height: 12),
                      ExcludeSemantics(child: LinearProgressIndicator(value: reached ? 1 : 0)),
                      const SizedBox(height: 16),
                      WeekRow(progress: data.progress, now: now),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  color: AppColors.krem,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$streak hari belajar beruntun', style: text.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Satu kuis lengkap sudah cukup, berapa pun nilainya, termasuk mengulang. '
                        'Beberapa kuis pada hari yang sama dihitung satu hari. Hari berganti pukul '
                        '00.00 WIB.',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: mission == null ? 'Pilih latihan' : 'Buka Misi ${missionNumber(mission)}',
                  icon: 'arrow',
                  onPressed: () =>
                      mission == null ? context.go('/belajar') : openMission(context, mission),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
