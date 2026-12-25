import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/xp_pill.dart';
import '../../auth/data/session.dart';
import '../../learn/presentation/learn_view.dart';
import '../../quiz/domain/progress.dart';
import 'badge_info.dart';

const _links = [
  ('clock', 'Riwayat belajar', '/riwayat'),
  ('book', 'Panduan belajar', '/panduan'),
  ('user', 'Pengaturan akun', '/pengaturan'),
];

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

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
              Row(
                children: [
                  Expanded(child: Text('Profilku', style: text.headlineMedium)),
                  IconButton(
                    tooltip: 'Ubah nama',
                    onPressed: () => context.push('/pengaturan'),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      side: BorderSide.none,
                    ),
                    icon: const AppIcon('edit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.mentega,
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset('assets/images/simbol.svg', excludeFromSemantics: true),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: text.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Level ${progress.level}  ·  ${progress.xp} XP',
                          style: text.bodyMedium!.copyWith(
                            color: AppColors.redup,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Kemajuan menuju level berikutnya.
                        ExcludeSemantics(
                          child: LinearProgressIndicator(
                            value: progress.xp % xpPerLevel / xpPerLevel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Stat(
                      icon: SvgPicture.asset(
                        'assets/images/streak.svg',
                        width: 26,
                        excludeFromSemantics: true,
                      ),
                      value: '${progress.streakAt(now)} hari',
                      label: 'Belajar beruntun',
                      color: AppColors.krem,
                    ),
                    const SizedBox(width: 12),
                    _Stat(
                      icon: const XpStar(),
                      value: '${progress.passedCount}/${data.content.missions.length} misi',
                      label: 'Berhasil lulus',
                      color: AppColors.pucat,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Lencana', style: text.titleLarge),
                  TextButton(
                    onPressed: () => context.push('/lencana'),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              AppCard(
                onTap: () => context.push('/lencana'),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final info in badgeInfos)
                      Expanded(
                        child: _Badge(info: info, earned: progress.badges.contains(info.badge)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              for (final (icon, label, path) in _links)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: LinkCard(
                    icon: AppIcon(icon),
                    label: label,
                    onTap: () => context.push(path),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Baris menu dengan ikon dan panah.
class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = AppColors.pudar,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        IconTile(color: iconColor, child: icon),
        const SizedBox(width: 13),
        Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
        const AppIcon('next', size: 20),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label, required this.color});

  final Widget icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 18),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  icon,
                  const SizedBox(width: 8),
                  Expanded(child: Text(value, style: text.titleMedium!.copyWith(fontSize: 17))),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                label,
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

class _Badge extends StatelessWidget {
  const _Badge({required this.info, required this.earned});

  final BadgeInfo info;
  final bool earned;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${info.name}, ${earned ? 'sudah didapat' : 'belum didapat'}',
    excludeSemantics: true,
    child: Column(
      children: [
        Opacity(
          opacity: earned ? 1 : 0.35,
          child: SvgPicture.asset('assets/images/${info.image}.svg', height: 60),
        ),
        const SizedBox(height: 10),
        Text(
          info.name.replaceFirst(' ', '\n'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall!
              .copyWith(color: AppColors.tinta, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
