import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/done_badge.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/press_effect.dart';
import '../../learn/domain/question.dart';

/// Tiga pilihan jawaban. Jika [checked], kunci dan pilihan pengguna ditandai.
class QuestionOptions extends StatelessWidget {
  const QuestionOptions({
    super.key,
    required this.question,
    required this.selected,
    required this.checked,
    this.onSelected,
  });

  final Question question;
  final String? selected;
  final bool checked;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final option in question.options)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _reactIfAnswered(
            option,
            _OptionTile(
              option: option,
              selected: option.optionId == selected,
              checked: checked,
              correct: option.optionId == question.correctId,
              onTap: checked || onSelected == null ? null : () => onSelected!(option.optionId),
            ),
          ),
        ),
    ],
  );

  /// Pilihan pengguna bereaksi saat diperiksa. Di tinjauan ([onSelected] kosong) semuanya diam.
  Widget _reactIfAnswered(QuestionOption option, Widget tile) =>
      !checked || onSelected == null || option.optionId != selected
      ? tile
      : MoveOnce(selected == question.correctId ? Motion.pop : Motion.shake, child: tile);
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.selected,
    required this.checked,
    required this.correct,
    required this.onTap,
  });

  final QuestionOption option;
  final bool selected;
  final bool checked;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final wrong = checked && selected && !correct;
    final highlighted = checked ? correct : selected;
    final color = wrong
        ? AppColors.salah
        : highlighted
        ? AppColors.zamrud
        : AppColors.tinta;
    final status = !checked
        ? ''
        : correct
        ? ', jawaban benar'
        : wrong
        ? ', pilihanmu, belum tepat'
        : '';

    return Semantics(
      button: true,
      enabled: onTap != null,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '${option.optionId}, ${aksaraLabel(option.text) ?? option.text}$status',
      onTap: onTap,
      excludeSemantics: true,
      child: PressEffect(
        enabled: onTap != null,
        child: Material(
          color: wrong
              ? AppColors.koral
              : highlighted
              ? AppColors.pucat
              : AppColors.putih,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: wrong || highlighted ? color : AppColors.garis),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 17, 15, 17),
              child: Row(
                children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 43, minHeight: 43),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: highlighted ? AppColors.zamrud : AppColors.pudar,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    // Tanpa ini Container meregang selebar baris.
                    width: MediaQuery.textScalerOf(context).scale(43),
                    child: Text(
                      option.optionId,
                      style: text.bodyLarge!.copyWith(
                        color: highlighted ? AppColors.putih : AppColors.redup,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option.text,
                      style: hasAksara(option.text)
                          ? text.headlineMedium!.copyWith(color: color)
                          : text.bodyLarge!.copyWith(color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (checked && correct) const DoneBadge(size: 24),
                  if (wrong) const AppIcon('x', color: AppColors.salah),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pembahasan setelah jawaban diperiksa.
class AnswerFeedback extends StatelessWidget {
  const AnswerFeedback({super.key, required this.question, required this.answer});

  final Question question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final correct = answer == question.correctId;
    final key = question.options.firstWhere((o) => o.optionId == question.correctId);
    final explanation = question.explanationFor(answer);
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              correct ? 'Jawabanmu tepat!' : 'Belum tepat. Jawabannya ${question.correctId}.',
              textAlign: TextAlign.center,
              style: text.titleLarge!.copyWith(color: correct ? null : AppColors.salah),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.pucat,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('JAWABAN TEPAT', style: text.labelSmall)),
                    const DoneBadge(size: 24),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${key.optionId}  ${key.text}',
                  style: text.titleMedium!.copyWith(fontSize: 18, color: AppColors.zamrud),
                  semanticsLabel: '${key.optionId}, ${aksaraLabel(key.text) ?? key.text}',
                ),
                if (explanation != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    explanation,
                    style: text.bodyMedium!.copyWith(fontSize: 15),
                    semanticsLabel: aksaraLabel(explanation),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
