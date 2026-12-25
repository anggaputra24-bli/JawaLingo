/// Satu percobaan lengkap yang siap dinilai.
class Attempt {
  const Attempt({
    required this.attemptId,
    required this.missionId,
    required this.version,
    required this.answers,
    required this.finishedAt,
  });

  Attempt.fromJson(Map<String, dynamic> json)
    : attemptId = json['attemptId'] as String,
      missionId = json['missionId'] as String,
      version = json['version'] as int,
      answers = Map<String, String>.from(json['answers'] as Map),
      finishedAt = DateTime.fromMillisecondsSinceEpoch(json['finishedAt'] as int);

  final String attemptId;
  final String missionId;

  /// Versi materi saat kuis dikerjakan.
  final int version;

  /// questionId ke optionId.
  final Map<String, String> answers;
  final DateTime finishedAt;

  /// Bentuk yang disimpan di antrean dan dikirim ke server.
  Map<String, dynamic> toJson() => {
    'attemptId': attemptId,
    'missionId': missionId,
    'version': version,
    'answers': answers,
    'finishedAt': finishedAt.millisecondsSinceEpoch,
  };
}

/// Percobaan yang sudah dinilai server.
typedef AttemptRecord = ({Attempt attempt, int score, int xpDelta});
