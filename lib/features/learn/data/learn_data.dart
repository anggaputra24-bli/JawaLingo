import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content.dart';
import '../../auth/data/session.dart';
import '../../quiz/data/progress_repository.dart';
import '../../quiz/domain/attempt.dart';
import '../../quiz/domain/progress.dart';
import '../../quiz/domain/progress_repository.dart';

final contentProvider = FutureProvider<Content>(
  (ref) => Content.load(rootBundle.loadString),
  retry: (_, _) => null,
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => FirebaseProgressRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
    FirebaseFunctions.instanceFor(region: functionsRegion),
  ),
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

final attemptsProvider = StreamProvider.autoDispose<List<AttemptRecord>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return userId == null
      ? Stream.value(const [])
      : ref.watch(progressRepositoryProvider).watchAttempts(userId);
}, retry: (_, _) => null);

typedef LearnData = ({Content content, Progress progress});

/// Materi dan progres sekaligus, untuk layar yang membutuhkan keduanya.
final learnDataProvider = Provider<AsyncValue<LearnData>>((ref) {
  final content = ref.watch(contentProvider);
  final progress = ref.watch(progressProvider);
  for (final AsyncValue<Object> value in [content, progress]) {
    // Data yang sudah ada tetap dipakai meski langganannya putus, supaya kuis tidak tertutup.
    if (value.hasError && !value.hasValue && !value.isLoading) {
      return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
    }
  }
  if (!content.hasValue || !progress.hasValue) return const AsyncLoading();
  return AsyncData((content: content.requireValue, progress: progress.requireValue));
});

/// Skor untuk ditampilkan sebelum server menilai; null jika materinya sudah berganti versi.
int? provisionalScore(LearnData data, Attempt attempt) {
  final sameVersion = data.content.missions.any(
    (m) => m.missionId == attempt.missionId && m.version == attempt.version,
  );
  if (!sameVersion) return null;
  return data.progress
      .applyAttempt(
        missionId: attempt.missionId,
        questions: data.content.questionsOf(attempt.missionId),
        answers: attempt.answers,
        finishedAt: attempt.finishedAt,
      )
      .score;
}
