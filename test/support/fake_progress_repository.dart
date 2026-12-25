import 'dart:async';

import 'package:jawalingo/core/content/content.dart';
import 'package:jawalingo/features/quiz/domain/attempt.dart';
import 'package:jawalingo/features/quiz/domain/progress.dart';
import 'package:jawalingo/features/quiz/domain/progress_repository.dart';

/// Materi asli; dimuat sekali di flutter_test_config.dart karena asset bundle tidak selesai dimuat di
/// dalam testWidgets.
late final Content testContent;

enum Fault { requestLost, responseLost }

/// Server di memori. Mencatat tiap attemptId sekali, seperti submitAttempt.
class FakeProgressRepository implements ProgressRepository {
  /// Gangguan untuk kiriman berikutnya, dipakai berurutan.
  final faults = <Fault>[];

  /// Jika diisi, semua permintaan gagal dengan alasan ini.
  SubmitFailure? failure;

  /// Jika diisi, kiriman menggantung sampai completer ini selesai.
  Completer<void>? hold;
  int requests = 0;
  final attempts = <String, Map<String, AttemptResult>>{};
  final _records = <String, List<AttemptRecord>>{};
  final _progress = <String, Progress>{};
  final _changes = StreamController<String>.broadcast();

  Progress progressOf(String userId) => _progress[userId] ?? const Progress();

  @override
  Stream<Progress> watchProgress(String userId) async* {
    yield progressOf(userId);
    yield* _changes.stream.where((id) => id == userId).map(progressOf);
  }

  @override
  Stream<List<AttemptRecord>> watchAttempts(String userId) async* {
    yield _records[userId] ?? const [];
    yield* _changes.stream.where((id) => id == userId).map((_) => _records[userId]!);
  }

  @override
  Future<void> checkConnection(String userId) async {
    if (failure case final failure?) throw failure;
  }

  @override
  Future<AttemptResult> submitAttempt(String userId, Attempt attempt) async {
    requests++;
    await hold?.future;
    if (failure case final failure?) throw failure;
    final fault = faults.isEmpty ? null : faults.removeAt(0);
    if (fault == Fault.requestLost) throw SubmitFailure.network;

    final result = (attempts[userId] ??= {}).putIfAbsent(attempt.attemptId, () {
      final result = progressOf(userId).applyAttempt(
        missionId: attempt.missionId,
        questions: testContent.questionsOf(attempt.missionId),
        answers: attempt.answers,
        finishedAt: attempt.finishedAt,
      );
      _progress[userId] = result.progress;
      _records[userId] = [
        (attempt: attempt, score: result.score, xpDelta: result.xpDelta),
        ...?_records[userId],
      ];
      return result;
    });
    if (fault == Fault.responseLost) throw SubmitFailure.network;
    _changes.add(userId);
    return result;
  }
}
