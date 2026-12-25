import '../../../core/content/review_status.dart';

class QuestionOption {
  const QuestionOption({required this.optionId, required this.text});

  QuestionOption.fromJson(Map<String, dynamic> json)
    : optionId = json['optionId'] as String,
      text = json['text'] as String;

  final String optionId;
  final String text;
}

class Question {
  const Question({
    required this.questionId,
    required this.missionId,
    required this.instruction,
    required this.prompt,
    required this.options,
    required this.correctId,
    required this.explanations,
    required this.reviewStatus,
  });

  Question.fromJson(Map<String, dynamic> json)
    : questionId = json['questionId'] as String,
      missionId = json['missionId'] as String,
      instruction = json['instruction'] as String,
      prompt = json['prompt'] as String,
      options = [
        for (final o in json['options'] as List) QuestionOption.fromJson(o as Map<String, dynamic>),
      ],
      correctId = json['correctId'] as String,
      explanations = Map<String, String>.from(json['explanations'] as Map),
      reviewStatus = ReviewStatus.values.byName(json['reviewStatus'] as String);

  final String questionId;
  final String missionId;
  final String instruction;
  final String prompt;
  final List<QuestionOption> options;
  final String correctId;

  /// Alasan per optionId. Pada draf, alasan untuk opsi salah bisa belum ada.
  final Map<String, String> explanations;
  final ReviewStatus reviewStatus;

  /// Alasan untuk pilihan pengguna; jika belum ditulis, alasan untuk jawaban yang benar.
  String? explanationFor(String optionId) => explanations[optionId] ?? explanations[correctId];
}
