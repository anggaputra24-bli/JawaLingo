import 'dart:math';

import '../../learn/domain/mission.dart';
import '../../learn/domain/question.dart';
import 'attempt.dart';

/// Kuis yang sedang dikerjakan: pilih, periksa, lanjut. Hanya ada di memori.
class QuizSession {
  QuizSession({required this.mission, required this.questions}) : attemptId = _newId();

  static String _newId() {
    final random = Random.secure();
    return [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')]
        .join();
  }

  final Mission mission;
  final List<Question> questions;
  final String attemptId;

  /// Jawaban yang sudah dikonfirmasi.
  final Map<String, String> answers = {};
  int index = 0;
  String? selected;

  Question get current => questions[index];
  bool get checked => answers.containsKey(current.questionId);
  bool get isComplete => answers.length == questions.length;

  void select(String optionId) {
    if (!checked) selected = optionId;
  }

  /// Mengunci pilihan. Tidak berpengaruh jika belum memilih atau sudah dikunci.
  void check() {
    final answer = selected;
    if (answer != null && !checked) answers[current.questionId] = answer;
  }

  void next() {
    if (!checked || index == questions.length - 1) return;
    index++;
    selected = null;
  }

  Attempt toAttempt(DateTime finishedAt) => Attempt(
    attemptId: attemptId,
    missionId: mission.missionId,
    version: mission.version,
    answers: Map.unmodifiable(answers),
    finishedAt: finishedAt,
  );
}
