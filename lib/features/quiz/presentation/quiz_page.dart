import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/jati_bubble.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/page_header.dart';
import '../../auth/data/session.dart';
import '../../learn/data/learn_data.dart';
import '../../learn/domain/mission.dart';
import '../../learn/presentation/learn_view.dart';
import '../data/attempt_queue.dart';
import '../domain/attempt.dart';
import '../domain/progress.dart';
import '../domain/progress_repository.dart';
import '../domain/quiz_session.dart';
import 'pending_card.dart';
import 'question_view.dart';
import 'result_view.dart';

class QuizPage extends StatelessWidget {
  const QuizPage({super.key, required this.missionId});

  final String missionId;

  @override
  Widget build(BuildContext context) => MissionGate(
    missionId: missionId,
    builder: (mission, data) => _Quiz(mission: mission, data: data),
  );
}

class _Quiz extends ConsumerStatefulWidget {
  const _Quiz({required this.mission, required this.data});

  final Mission mission;
  final LearnData data;

  @override
  ConsumerState<_Quiz> createState() => _QuizState();
}

class _QuizState extends ConsumerState<_Quiz> {
  late QuizSession _session = _newSession();
  late Future<void> _ready = _prepare();
  Attempt? _attempt;

  /// Percobaan sudah aman di perangkat.
  var _saved = false;
  var _saveFailed = false;
  var _showResult = false;
  final _feedbackKey = GlobalKey();

  QuizSession _newSession() => QuizSession(
    mission: widget.mission,
    questions: widget.data.content.questionsOf(widget.mission.missionId),
  );

  /// Kuis baru butuh koneksi dan antrean yang kosong. Setelah dimulai, kuis bisa dituntaskan offline.
  Future<void> _prepare() async {
    final queue = await ref.read(attemptQueueProvider.future);
    if (queue.pending != null) return;
    await ref.read(progressRepositoryProvider).checkConnection(ref.read(currentUserIdProvider)!);
  }

  void _restart() => setState(() {
    _session = _newSession();
    _ready = _prepare();
    _attempt = null;
    _saved = false;
    _saveFailed = false;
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
    if (_session.isComplete && _attempt == null) _save();
  }

  Future<void> _save() async {
    final attempt = _attempt ??= _session.toAttempt(ref.read(clockProvider)());
    setState(() => _saveFailed = false);
    final saved = await ref.read(attemptQueueProvider.notifier).add(attempt);
    if (mounted) {
      setState(() {
        _saved = saved;
        _saveFailed = !saved;
      });
    }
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
  Widget build(BuildContext context) => FutureBuilder(
    future: _ready,
    builder: (context, snapshot) => snapshot.connectionState != ConnectionState.done
        ? const Center(child: CircularProgressIndicator(semanticsLabel: 'Menyiapkan kuis'))
        : _attempt == null && ref.watch(attemptQueueProvider).value?.pending != null
        ? _buildBlocked(PendingCard(data: widget.data))
        : snapshot.hasError
        ? _buildBlocked(_startError(snapshot.error!))
        : _buildQuiz(context),
  );

  Widget _startError(Object error) => error == SubmitFailure.sessionExpired
      ? LoadError(
          message: 'Sesimu berakhir. Masuk lagi untuk memulai kuis.',
          label: 'Masuk lagi',
          onRetry: ref.read(authRepositoryProvider).signOut,
        )
      : LoadError(
          message: 'Kuis baru butuh koneksi internet. Materinya tetap bisa kamu baca.',
          onRetry: _restart,
        );

  Widget _buildBlocked(Widget child) => Padding(
    padding: const EdgeInsets.all(screenPadding),
    child: Column(
      children: [
        PageHeader(title: 'Kuis Misi ${missionNumber(widget.mission)}'),
        Expanded(
          child: Center(child: SingleChildScrollView(child: child)),
        ),
      ],
    ),
  );

  Widget _buildQuiz(BuildContext context) => PopScope(
    // Setelah tersimpan di perangkat, tidak ada yang hilang jika layar ditutup.
    canPop: _saved,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _confirmExit();
    },
    child: !_showResult
        ? _buildQuestion(context)
        : switch (_result) {
            final result? => ResultView(
              mission: widget.mission,
              missions: widget.data.content.missions,
              questions: _session.questions,
              attempt: _attempt!,
              result: result,
              onRestart: _restart,
            ),
            null => PendingResultView(
              mission: widget.mission,
              questions: _session.questions,
              attempt: _attempt!,
              data: widget.data,
            ),
          },
  );

  /// Hasil dari server untuk percobaan ini, atau null selama belum dikonfirmasi.
  AttemptResult? get _result {
    final confirmed = ref.watch(attemptQueueProvider).value?.confirmed;
    return confirmed?.attemptId == _attempt?.attemptId ? confirmed?.result : null;
  }

  /// Kiriman pertama sudah dijawab server atau gagal, jadi hasilnya bisa ditampilkan.
  bool get _settled =>
      _saved && (_result != null || !ref.watch(attemptQueueProvider).requireValue.sending);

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
                if (_saveFailed)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        'Hasil belum tersimpan di HP. Jangan tutup layar ini, lalu coba simpan lagi.',
                        style: text.bodyMedium!.copyWith(color: AppColors.salah),
                      ),
                    ),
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
              ? _saveFailed
                    ? AppButton(label: 'Coba simpan lagi', onPressed: _save)
                    : AppButton(
                        label: _settled ? 'Lihat hasil' : 'Menyimpan…',
                        icon: _settled ? 'arrow' : null,
                        onPressed: _settled ? () => setState(() => _showResult = true) : null,
                      )
              : AppButton(label: 'Lanjut', icon: 'arrow', onPressed: () => setState(_session.next)),
        ),
      ],
    );
  }
}
