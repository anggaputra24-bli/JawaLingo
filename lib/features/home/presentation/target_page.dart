import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/wib_date.dart';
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
            final monday = wibDate(now).subtract(Duration(days: wibDate(now).weekday - 1));
            final daysThisWeek = data.progress.studyDates
                .where((day) => !day.isBefore(monday) && !day.isAfter(wibDate(now)))
                .length;
            return ListView(
              padding: const EdgeInsets.all(screenPadding),
              children: [
                const PageHeader(title: 'Target harian'),
                const SizedBox(height: 48),
                SvgPicture.asset(
                  'assets/images/streak.svg',
                  height: 108,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: 24),
                Text(
                  '$streak hari beruntun',
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  reached
                      ? 'Target hari ini tercapai. Sampai ketemu besok!'
                      : streak == 0
                      ? 'Satu kuis hari ini untuk memulai rentetan belajarmu.'
                      : 'Satu kuis lagi hari ini untuk melanjutkan rentetan belajarmu.',
                  textAlign: TextAlign.center,
                  style: text.bodyLarge!.copyWith(color: AppColors.redup, height: 1.4),
                ),
                const SizedBox(height: 40),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Text('Minggu ini', style: text.titleMedium),
                          Text(
                            '$daysThisWeek dari 7 hari',
                            style: text.bodyMedium!.copyWith(
                              color: AppColors.zamrud,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      WeekRow(progress: data.progress, now: now),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const JatiBubble(
                  'Mengulang misi juga dihitung. Targetmu tercapai setelah menyelesaikan satu kuis.',
                  pose: 'kedip',
                ),
                const SizedBox(height: 48),
                AppButton(
                  label: mission == null
                      ? 'Pilih latihan'
                      : '${data.progress.bestScores.isEmpty ? 'Mulai' : 'Lanjutkan'} misi '
                            '${missionNumber(mission)}',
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
