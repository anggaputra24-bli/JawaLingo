import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../learn/domain/mission.dart';
import '../../learn/domain/question.dart';
import '../../learn/presentation/learn_view.dart';
import 'question_view.dart';

/// Tinjauan ketiga jawaban. Mengembalikan true jika pengguna memilih mengulang kuis.
class ReviewPage extends StatelessWidget {
  const ReviewPage({
    super.key,
    required this.mission,
    required this.questions,
    required this.answers,
    this.canRestart = true,
  });

  final Mission mission;
  final List<Question> questions;
  final Map<String, String> answers;

  /// False selama hasilnya belum terkirim, karena kuis baru belum boleh dimulai.
  final bool canRestart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(title: 'Tinjauan Misi ${missionNumber(mission)}'),
              for (final (i, question) in questions.indexed) ...[
                const SizedBox(height: 28),
                Text('SOAL ${i + 1}', style: text.labelSmall),
                Text(
                  question.prompt,
                  style: text.titleMedium,
                  semanticsLabel: aksaraLabel(question.prompt),
                ),
                const SizedBox(height: 12),
                QuestionOptions(
                  question: question,
                  selected: answers[question.questionId],
                  checked: true,
                ),
                AnswerFeedback(question: question, answer: answers[question.questionId]!),
              ],
              if (canRestart) ...[
                const SizedBox(height: 28),
                AppButton(label: 'Ulangi kuis', onPressed: () => Navigator.pop(context, true)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
