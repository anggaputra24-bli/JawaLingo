import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../auth/data/session.dart';
import '../../learn/data/learn_data.dart';
import '../../learn/presentation/learn_view.dart';
import '../data/attempt_queue.dart';
import '../domain/progress.dart';
import '../domain/progress_repository.dart';

/// Status hasil yang belum tercatat di server. Kosong jika tidak ada yang tertunda.
class PendingCard extends ConsumerWidget {
  const PendingCard({super.key, required this.data});

  final LearnData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(attemptQueueProvider).value;
    final attempt = queue?.pending;
    if (queue == null || attempt == null) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    final mission = data.content.missions
        .where((m) => m.missionId == attempt.missionId)
        .firstOrNull;
    final score = provisionalScore(data, attempt);

    Future<void> discard() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Buang hasil tertunda?'),
          content: const Text('Hasil ini tidak akan menambah XP. Progresmu yang lain tetap aman.'),
          actions: [
            AppButton(label: 'Simpan dulu', onPressed: () => Navigator.pop(context, false)),
            const SizedBox(height: 12),
            AppButton(
              label: 'Buang hasil',
              secondary: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await ref.read(attemptQueueProvider.notifier).discard();
      if (context.mounted && mission != null) openMission(context, mission);
    }

    final (message, label, action) = switch (queue.failure) {
      SubmitFailure.sessionExpired => (
        'Sesimu berakhir. Masuk lagi ke akun yang sama; hasil ini tetap tersimpan di HP.',
        'Masuk lagi',
        ref.read(authRepositoryProvider).signOut,
      ),
      SubmitFailure.outdated => (
        'Materi misi ini sudah diperbarui, jadi jawaban untuk versi lama tidak bisa dinilai. '
            'Perbarui aplikasi bila ada versi baru, lalu ulangi kuisnya.',
        'Buang dan ulangi kuis',
        discard,
      ),
      SubmitFailure.rejected => (
        'Server menolak hasil ini. Buang hasilnya, lalu ulangi kuisnya.',
        'Buang dan ulangi kuis',
        discard,
      ),
      SubmitFailure.network => (
        'Hasil aman di HP, tetapi belum terkirim. Periksa koneksi internetmu.',
        'Coba lagi',
        ref.read(attemptQueueProvider.notifier).send,
      ),
      null => (
        'Hasil aman di HP dan sedang dikirim.',
        'Coba lagi',
        ref.read(attemptQueueProvider.notifier).send,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        color: AppColors.krem,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const AppIcon('clock', color: AppColors.soga),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Menunggu sinkronisasi', style: text.titleMedium)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (mission != null)
                    Text(
                      'Misi ${missionNumber(mission)}'
                      '${score == null ? '' : ' · skor sementara $score/$questionsPerMission'}',
                      style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w700),
                    ),
                  Text(message, style: text.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: queue.sending ? 'Mengirim…' : label,
              secondary: true,
              onPressed: queue.sending ? null : action,
            ),
          ],
        ),
      ),
    );
  }
}
