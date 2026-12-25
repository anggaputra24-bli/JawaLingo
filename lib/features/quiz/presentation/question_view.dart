import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/aksara.dart';
import '../../../core/widgets/app_icon.dart';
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
          padding: const EdgeInsets.only(bottom: 12),
          child: _OptionTile(
            option: option,
            selected: option.optionId == selected,
            checked: checked,
            correct: option.optionId == question.correctId,
            onTap: checked || onSelected == null ? null : () => onSelected!(option.optionId),
          ),
        ),
    ],
  );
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
      child: Material(
        color: wrong
            ? AppColors.koral
            : highlighted
            ? AppColors.pucat
            : AppColors.putih,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          side: BorderSide(color: wrong || highlighted ? color : AppColors.garis),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: highlighted ? AppColors.zamrud : AppColors.pudar,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // Tanpa ini Container meregang selebar baris.
                  width: MediaQuery.textScalerOf(context).scale(32),
                  child: Text(
                    option.optionId,
                    style: text.bodyMedium!.copyWith(
                      color: highlighted ? AppColors.putih : AppColors.redup,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option.text,
                    style: hasAksara(option.text)
                        ? text.headlineMedium!.copyWith(color: color)
                        : text.bodyMedium!.copyWith(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
                if (checked && correct) const AppIcon('tick'),
                if (wrong) const AppIcon('x', color: AppColors.salah),
              ],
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
    final color = correct ? AppColors.hutan : AppColors.salah;
    final explanation = question.explanationFor(answer);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: correct ? AppColors.pucat : AppColors.koral,
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              correct
                  ? 'Bener! Jawabanmu tepat.'
                  : 'Belum tepat. Jawabannya ${question.correctId}.',
              style: text.titleMedium!.copyWith(color: color),
            ),
            if (explanation != null) ...[
              const SizedBox(height: 4),
              Text(
                explanation,
                style: text.bodyMedium!.copyWith(color: color),
                semanticsLabel: aksaraLabel(explanation),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
