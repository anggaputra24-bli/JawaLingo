import 'dart:async';

import '../../learn/domain/question.dart';
import '../domain/attempt.dart';
import '../domain/progress.dart';

abstract interface class ProgressRepository {
  Stream<Progress> watchProgress(String userId);

  Future<AttemptResult> submitAttempt(String userId, Attempt attempt, List<Question> questions);
}

// shortcut: progres hanya di memori dan hilang saat aplikasi ditutup, ganti dengan server di Fase 5.
class MemoryProgressRepository implements ProgressRepository {
  final _progress = <String, Progress>{};
  final _changes = StreamController<String>.broadcast();

  @override
  Stream<Progress> watchProgress(String userId) async* {
    yield _progress[userId] ?? const Progress();
    yield* _changes.stream.where((id) => id == userId).map((_) => _progress[userId]!);
  }

  @override
  Future<AttemptResult> submitAttempt(
    String userId,
    Attempt attempt,
    List<Question> questions,
  ) async {
    final result = (_progress[userId] ?? const Progress()).applyAttempt(
      missionId: attempt.missionId,
      questions: questions,
      answers: attempt.answers,
      finishedAt: attempt.finishedAt,
    );
    _progress[userId] = result.progress;
    _changes.add(userId);
    return result;
  }
}
