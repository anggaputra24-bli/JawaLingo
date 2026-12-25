import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/xp_pill.dart';
import '../../auth/data/session.dart';

/// Panduan belajar; bisa dibuka sebelum maupun sesudah masuk.
class GuidePage extends ConsumerWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final signedIn = ref.watch(sessionProvider).value != null;
    // Sebelum masuk, daftar misi belum bisa dibuka.
    void openMissions() => context.go(signedIn ? '/belajar' : '/masuk');

    final steps = [
      (
        const AppIcon('book'),
        'Pelajari contohnya',
        'Pilih misi dan baca contoh pemakaian.',
        openMissions,
      ),
      (const AppIcon('target'), 'Coba kuis', 'Pilih jawaban dan baca pembahasannya.', openMissions),
      (const XpStar(), 'Kumpulkan XP', 'Satu soal baru yang benar bernilai 10 XP.', openMissions),
      (
        SvgPicture.asset('assets/images/streak.svg', width: 26, excludeFromSemantics: true),
        'Belajar setiap hari',
        'Selesaikan satu kuis setiap hari.',
        signedIn ? () => context.push('/target') : openMissions,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(screenPadding),
          children: [
            const PageHeader(title: 'Panduan belajar'),
            const SizedBox(height: 28),
            SvgPicture.asset(
              'assets/images/jati_membaca.svg',
              height: 180,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 20),
            Text('Cara belajar', textAlign: TextAlign.center, style: text.headlineMedium),
            const SizedBox(height: 28),
            for (final (icon, title, description, onTap) in steps)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: onTap,
                  child: Row(
                    children: [
                      IconTile(child: icon),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: text.titleMedium),
                            Text(description, style: text.bodySmall),
                          ],
                        ),
                      ),
                      const AppIcon('next', size: 20),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            AppButton(label: 'Pilih misi', onPressed: openMissions),
          ],
        ),
      ),
    );
  }
}
