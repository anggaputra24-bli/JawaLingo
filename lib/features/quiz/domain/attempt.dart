/// Satu percobaan lengkap yang siap dinilai.
class Attempt {
  const Attempt({
    required this.attemptId,
    required this.missionId,
    required this.version,
    required this.answers,
    required this.finishedAt,
  });

  final String attemptId;
  final String missionId;

  /// Versi materi saat kuis dikerjakan.
  final int version;

  /// questionId ke optionId.
  final Map<String, String> answers;
  final DateTime finishedAt;
}
