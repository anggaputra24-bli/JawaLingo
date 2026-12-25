import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content.dart';
import '../../auth/data/session.dart';
import '../../quiz/data/progress_repository.dart';
import '../../quiz/domain/progress.dart';

final contentProvider = FutureProvider<Content>(
  (ref) => Content.load(rootBundle.loadString),
  retry: (_, _) => null,
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => MemoryProgressRepository(),
);

final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((session) => session.value?.userId)),
);

/// Progres akun yang sedang masuk.
final progressProvider = StreamProvider<Progress>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return userId == null
      ? Stream.value(const Progress())
      : ref.watch(progressRepositoryProvider).watchProgress(userId);
}, retry: (_, _) => null);

typedef LearnData = ({Content content, Progress progress});

/// Materi dan progres sekaligus, untuk layar yang membutuhkan keduanya.
final learnDataProvider = Provider<AsyncValue<LearnData>>((ref) {
  final content = ref.watch(contentProvider);
  final progress = ref.watch(progressProvider);
  for (final AsyncValue<Object> value in [content, progress]) {
    if (value.hasError && !value.isLoading) {
      return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
    }
  }
  if (!content.hasValue || !progress.hasValue) return const AsyncLoading();
  return AsyncData((content: content.requireValue, progress: progress.requireValue));
});
