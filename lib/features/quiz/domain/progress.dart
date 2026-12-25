import 'dart:math';

import '../../../core/wib_date.dart';
import '../../learn/domain/mission.dart';
import '../../learn/domain/question.dart';

const questionsPerMission = 3;
const passingScore = 2;
const xpPerQuestion = 10;
const xpPerLevel = 50;

enum MissionStatus { locked, available, needsPractice, passed }

enum LearningBadge { langkahPertama, rajinSinau, penjelajahJawa }

typedef AttemptResult = ({Progress progress, int score, int xpDelta});

/// Progres belajar satu akun. Hanya fakta yang disimpan; XP, level, streak, dan lencana selalu
/// dihitung dari fakta itu sehingga tidak mungkin saling bertentangan.
class Progress {
  const Progress({
    this.correctQuestionIds = const {},
    this.bestScores = const {},
    this.studyDates = const {},
  });

  /// Soal yang pernah dijawab benar dalam percobaan lengkap.
  final Set<String> correctQuestionIds;

  /// Nilai terbaik per missionId. Misi yang belum dicoba tidak ada di sini.
  final Map<String, int> bestScores;

  /// Tanggal belajar dalam WIB, hasil [wibDate].
  final Set<DateTime> studyDates;

  // R03: 10 XP per soal unik.
  int get xp => correctQuestionIds.length * xpPerQuestion;

  // R04
  int get level => 1 + xp ~/ xpPerLevel;

  // R01: nilai terbaik tidak pernah turun, jadi kelulusan permanen.
  bool isPassed(String missionId) => (bestScores[missionId] ?? 0) >= passingScore;

  int get passedCount => bestScores.keys.where(isPassed).length;

  // R02
  MissionStatus statusOf(Mission mission, List<Mission> missions) {
    if (isPassed(mission.missionId)) return MissionStatus.passed;
    if (bestScores.containsKey(mission.missionId)) return MissionStatus.needsPractice;
    final unlocked =
        mission.order == 1 ||
        missions.any((m) => m.order == mission.order - 1 && isPassed(m.missionId));
    return unlocked ? MissionStatus.available : MissionStatus.locked;
  }

  // R05
  bool reachedTargetAt(DateTime now) => studyDates.contains(wibDate(now));

  // R06: rentetan boleh berakhir hari ini atau kemarin.
  int streakAt(DateTime now) {
    const oneDay = Duration(days: 1);
    var day = wibDate(now);
    if (!studyDates.contains(day)) day = day.subtract(oneDay);
    var streak = 0;
    while (studyDates.contains(day)) {
      streak++;
      day = day.subtract(oneDay);
    }
    return streak;
  }

  // R07: syaratnya tidak pernah berkurang, jadi lencana tidak bisa hilang.
  Set<LearningBadge> get badges {
    return {
      if (passedCount >= 1) LearningBadge.langkahPertama,
      if (xp >= 30) LearningBadge.rajinSinau,
      if (passedCount >= 8) LearningBadge.penjelajahJawa,
    };
  }

  /// Misi yang disarankan Beranda, atau `null` jika semua nilai sempurna.
  Mission? recommend(List<Mission> missions) {
    final ordered = [...missions]..sort((a, b) => a.order.compareTo(b.order));
    // Misi pertama yang belum lulus pasti terbuka, karena semua misi sebelumnya sudah lulus.
    for (final mission in ordered) {
      if (!isPassed(mission.missionId)) return mission;
    }
    for (var score = passingScore; score < questionsPerMission; score++) {
      for (final mission in ordered) {
        if (bestScores[mission.missionId] == score) return mission;
      }
    }
    return null;
  }

  /// Mencatat satu percobaan lengkap. [answers] memetakan questionId ke optionId.
  ///
  /// Melempar [ArgumentError] jika jawaban tidak lengkap atau bukan milik misi ini.
  AttemptResult applyAttempt({
    required String missionId,
    required List<Question> questions,
    required Map<String, String> answers,
    required DateTime finishedAt,
  }) {
    if (questions.length != questionsPerMission || answers.length != questionsPerMission) {
      throw ArgumentError('Percobaan harus berisi $questionsPerMission jawaban.');
    }
    final correct = <String>{};
    for (final question in questions) {
      final answer = answers[question.questionId];
      if (question.missionId != missionId || !question.options.any((o) => o.optionId == answer)) {
        throw ArgumentError('Jawaban ${question.questionId} tidak sah.');
      }
      if (answer == question.correctId) correct.add(question.questionId);
    }

    final next = Progress(
      correctQuestionIds: {...correctQuestionIds, ...correct},
      bestScores: {...bestScores, missionId: max(bestScores[missionId] ?? 0, correct.length)},
      studyDates: {...studyDates, wibDate(finishedAt)},
    );
    return (progress: next, score: correct.length, xpDelta: next.xp - xp);
  }
}
