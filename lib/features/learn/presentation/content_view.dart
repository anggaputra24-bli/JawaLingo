import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/content.dart';
import '../../../core/widgets/load_error.dart';
import '../data/learn_data.dart';

/// Kondisi memuat dan gagal untuk layar yang hanya butuh materi lokal, sehingga kamus dan bacaan
/// tetap terbuka walau progres belum bisa dimuat.
class ContentView extends ConsumerWidget {
  const ContentView({super.key, required this.builder});

  final Widget Function(Content content) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(contentProvider)) {
    AsyncData(:final value) => builder(value),
    AsyncError() => LoadError(
      message: 'Materi belum bisa dimuat.',
      onRetry: () => ref.invalidate(contentProvider),
    ),
    _ => const Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat materi')),
  };
}
