import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/content/content.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/jati_bubble.dart';
import '../../learn/data/learn_data.dart';
import '../../learn/domain/mission.dart';
import '../../learn/presentation/learn_view.dart';
import '../domain/attempt.dart';
import '../domain/progress.dart';
import '../domain/quiz_session.dart';
import 'question_view.dart';
import 'result_view.dart';

class QuizPage extends StatelessWidget {
  const QuizPage({super.key, required this.missionId});

  final String missionId;

  @override
  Widget build(BuildContext context) => MissionGate(
    missionId: missionId,
    builder: (mission, data) => _Quiz(mission: mission, content: data.content),
  );
}

class _Quiz extends ConsumerStatefulWidget {
  const _Quiz({required this.mission, required this.content});

  final Mission mission;
  final Content content;

  @override
  ConsumerState<_Quiz> createState() => _QuizState();
}

class _QuizState extends ConsumerState<_Quiz> {
  late QuizSession _session = _newSession();
  Attempt? _attempt;
  AttemptResult? _result;
  var _showResult = false;
  final _feedbackKey = GlobalKey();

  QuizSession _newSession() => QuizSession(
    mission: widget.mission,
    questions: widget.content.questionsOf(widget.mission.missionId),
  );

  void _restart() => setState(() {
    _session = _newSession();
    _attempt = null;
    _result = null;
    _showResult = false;
  });

  void _check() {
    setState(_session.check);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final feedback = _feedbackKey.currentContext;
      if (feedback != null) {
        Scrollable.ensureVisible(
          feedback,
          alignment: 1,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
    if (_session.isComplete && _attempt == null) _submit();
  }

  Future<void> _submit() async {
    final attempt = _attempt = _session.toAttempt(DateTime.now());
    final result = await ref
        .read(progressRepositoryProvider)
        .submitAttempt(ref.read(currentUserIdProvider)!, attempt, _session.questions);
    if (mounted) setState(() => _result = result);
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari kuis?'),
        content: const Text('Jawaban di kuis ini tidak disimpan. XP-mu tidak berubah.'),
        actions: [
          AppButton(label: 'Tetap belajar', onPressed: () => Navigator.pop(context, false)),
          const SizedBox(height: 12),
          AppButton(
            label: 'Keluar dari kuis',
            secondary: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Setelah lengkap, percobaan sudah tercatat sehingga tidak ada yang hilang.
    canPop: _session.isComplete,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _confirmExit();
    },
    child: switch (_result) {
      final result? when _showResult => ResultView(
        mission: widget.mission,
        missions: widget.content.missions,
        questions: _session.questions,
        attempt: _attempt!,
        result: result,
        onRestart: _restart,
      ),
      _ => _buildQuestion(context),
    },
  );

  Widget _buildQuestion(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final question = _session.current;
    final total = _session.questions.length;
    final position = _session.index + 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(screenPadding, 20, screenPadding, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Keluar dari kuis',
                onPressed: () => Navigator.maybePop(context),
                icon: const AppIcon('x'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ExcludeSemantics(child: LinearProgressIndicator(value: position / total)),
              ),
              const SizedBox(width: 12),
              Text(
                '$position/$total',
                style: text.titleMedium,
                semanticsLabel: 'Soal $position dari $total',
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(question.questionId), // soal baru mulai dari atas
            padding: const EdgeInsets.all(screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'MISI ${missionNumber(widget.mission)} / ${widget.mission.category}',
                  style: text.labelSmall,
                ),
                Text(question.instruction, style: text.titleLarge),
                const SizedBox(height: 16),
                JatiBubble(question.prompt, pose: 'berpikir'),
                const SizedBox(height: 20),
                QuestionOptions(
                  question: question,
                  selected: _session.selected,
                  checked: _session.checked,
                  onSelected: (id) => setState(() => _session.select(id)),
                ),
                if (_session.checked)
                  AnswerFeedback(
                    key: _feedbackKey,
                    question: question,
                    answer: _session.answers[question.questionId]!,
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(screenPadding, 8, screenPadding, 20),
          child: !_session.checked
              ? AppButton(
                  label: 'Periksa jawaban',
                  onPressed: _session.selected == null ? null : _check,
                )
              : _session.isComplete
              ? AppButton(
                  label: _result == null ? 'Menyimpan…' : 'Lihat hasil',
                  icon: _result == null ? null : 'arrow',
                  onPressed: _result == null ? null : () => setState(() => _showResult = true),
                )
              : AppButton(label: 'Lanjut', icon: 'arrow', onPressed: () => setState(_session.next)),
        ),
      ],
    );
  }
}
