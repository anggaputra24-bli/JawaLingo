import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../auth/data/session.dart';
import '../../learn/presentation/learn_view.dart';
import 'badge_info.dart';

class BadgesPage extends ConsumerWidget {
  const BadgesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final name = ref.watch(sessionProvider).value?.displayName ?? '';
    return Scaffold(
      body: SafeArea(
        child: LearnDataView(
          builder: (data) {
            final earned = data.progress.badges;
            return ListView(
              padding: const EdgeInsets.all(screenPadding),
              children: [
                const PageHeader(title: 'Lencana'),
                const SizedBox(height: 28),
                SvgPicture.asset(
                  'assets/images/jati_berhasil.svg',
                  height: 205,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: 16),
                Text(
                  '${earned.length} dari ${badgeInfos.length} lencana',
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  switch (badgeInfos.length - earned.length) {
                    0 => 'Semua lencana sudah kamu dapat, $name!',
                    1 => 'Satu langkah lagi, $name!',
                    _ => 'Ayo kumpulkan semuanya, $name!',
                  },
                  textAlign: TextAlign.center,
                  style: text.bodyLarge!.copyWith(color: AppColors.redup),
                ),
                const SizedBox(height: 32),
                for (final info in badgeInfos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: _BadgeCard(
                      info: info,
                      earned: earned.contains(info.badge),
                      progress: info.progressOf?.call(data.progress),
                    ),
                  ),
                const SizedBox(height: 36),
                AppButton(label: 'Lanjut belajar', onPressed: () => context.go('/belajar')),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.info, required this.earned, required this.progress});

  final BadgeInfo info;
  final bool earned;
  final String? progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: AppCard(
        color: earned ? null : AppColors.pudar,
        child: Row(
          children: [
            Opacity(
              opacity: earned ? 1 : 0.5,
              child: SvgPicture.asset(
                'assets/images/${info.image}.svg',
                height: 56,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(info.name, style: text.titleMedium!.copyWith(fontSize: 17)),
                  const SizedBox(height: 4),
                  Text(
                    [info.requirement, if (!earned) progress ?? 'Belum didapat'].join('  ·  '),
                    style: text.bodyMedium!.copyWith(color: AppColors.redup),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
