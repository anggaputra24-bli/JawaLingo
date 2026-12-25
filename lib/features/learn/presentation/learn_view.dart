import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/jati_bubble.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/page_header.dart';
import '../../quiz/domain/progress.dart';
import '../data/learn_data.dart';
import '../domain/mission.dart';

String missionNumber(Mission mission) => mission.order.toString().padLeft(2, '0');

/// Membuka materi dengan daftar misi di bawahnya, sehingga tombol kembali selalu ke daftar.
void openMission(BuildContext context, Mission mission) {
  context.go('/belajar');
  context.push('/materi/${mission.missionId}');
}

/// Kondisi memuat dan gagal untuk layar yang memakai [learnDataProvider].
class LearnDataView extends ConsumerWidget {
  const LearnDataView({super.key, required this.builder});

  final Widget Function(LearnData data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(learnDataProvider)) {
    AsyncData(:final value) => builder(value),
    AsyncError() => LoadError(
      message: 'Materi belum bisa dimuat.',
      onRetry: () => ref
        ..invalidate(contentProvider)
        ..invalidate(progressProvider),
    ),
    _ => const Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat materi')),
  };
}

/// Menampilkan [builder] hanya jika misinya terbuka; jika terkunci, menjelaskan prasyaratnya.
class MissionGate extends StatelessWidget {
  const MissionGate({super.key, required this.missionId, required this.builder});

  final String missionId;
  final Widget Function(Mission mission, LearnData data) builder;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LearnDataView(
        builder: (data) {
          final missions = data.content.missions;
          final mission = missions.where((m) => m.missionId == missionId).firstOrNull;
          if (mission == null) {
            return LoadError(
              message: 'Misi ini tidak ditemukan.',
              onRetry: () => context.go('/belajar'),
            );
          }
          if (data.progress.statusOf(mission, missions) == MissionStatus.locked) {
            // Prasyarat terdekat yang bisa dikerjakan sekarang, bukan sekadar misi sebelumnya.
            return _LockedMission(mission: mission, next: data.progress.recommend(missions)!);
          }
          return builder(mission, data);
        },
      ),
    ),
  );
}

class _LockedMission extends StatelessWidget {
  const _LockedMission({required this.mission, required this.next});

  final Mission mission;
  final Mission next;

  @override
  Widget build(BuildContext context) {
    final previous = (mission.order - 1).toString().padLeft(2, '0');
    return ListView(
      padding: const EdgeInsets.all(screenPadding),
      children: [
        PageHeader(title: 'Misi ${missionNumber(mission)}'),
        const SizedBox(height: 24),
        Text(mission.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 24),
        JatiBubble(
          'Misi ini masih terkunci. Luluskan Misi $previous dulu dengan minimal 2 jawaban benar.',
          pose: 'berpikir',
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Buka Misi ${missionNumber(next)}',
          icon: 'arrow',
          onPressed: () => openMission(context, next),
        ),
      ],
    );
  }
}
