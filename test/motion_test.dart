import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/app/theme.dart';
import 'package:jawalingo/core/content/review_status.dart';
import 'package:jawalingo/core/widgets/motion.dart';
import 'package:jawalingo/features/learn/domain/question.dart';
import 'package:jawalingo/features/quiz/presentation/question_view.dart';
import 'package:material_ui/material_ui.dart';

const _question = Question(
  questionId: 'uji',
  missionId: 'uji',
  instruction: 'Pilih',
  prompt: 'Uji',
  options: [
    QuestionOption(optionId: 'A', text: 'betul'),
    QuestionOption(optionId: 'B', text: 'keliru'),
    QuestionOption(optionId: 'C', text: 'lain'),
  ],
  correctId: 'A',
  explanations: {},
  reviewStatus: ReviewStatus.draft,
);

void main() {
  Future<void> show(WidgetTester tester, Widget child, {bool reduceMotion = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
            child: page!,
          ),
          home: Scaffold(body: Center(child: child)),
        ),
      );

  Widget options(String selected, {required bool checked, bool review = false}) => QuestionOptions(
    question: _question,
    selected: selected,
    checked: checked,
    onSelected: review ? null : (_) {},
  );

  /// Letak [text] sesaat setelah jawaban diperiksa dan setelah gerakannya selesai.
  Future<(Rect, Rect)> checkAnswer(
    WidgetTester tester,
    String selected,
    String text, {
    bool reduceMotion = false,
  }) async {
    await show(tester, options(selected, checked: false), reduceMotion: reduceMotion);
    await show(tester, options(selected, checked: true), reduceMotion: reduceMotion);
    await tester.pump(const Duration(milliseconds: 100));
    final moving = tester.getRect(find.text(text));
    await tester.pumpAndSettle();
    return (moving, tester.getRect(find.text(text)));
  }

  testWidgets('jawaban salah bergoyang lalu kembali ke tempatnya', (tester) async {
    final (moving, still) = await checkAnswer(tester, 'B', 'keliru');
    expect(moving.left, isNot(closeTo(still.left, 0.5)));
    expect(moving.width, closeTo(still.width, 0.01));
  });

  testWidgets('jawaban benar membesar sebentar', (tester) async {
    final (moving, still) = await checkAnswer(tester, 'A', 'betul');
    expect(moving.width, greaterThan(still.width));
  });

  testWidgets('pilihan lain tidak bergerak', (tester) async {
    final (moving, still) = await checkAnswer(tester, 'B', 'betul');
    expect(moving, still);
  });

  testWidgets('tidak ada gerakan jika animasi HP dimatikan', (tester) async {
    final (moving, still) = await checkAnswer(tester, 'B', 'keliru', reduceMotion: true);
    expect(moving, still);
  });

  testWidgets('tinjauan jawaban tidak bergerak', (tester) async {
    await show(tester, options('B', checked: true, review: true));
    await tester.pump(const Duration(milliseconds: 100));
    final early = tester.getRect(find.text('keliru'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('keliru')), early);
  });

  testWidgets('XP dihitung naik, tetapi pembaca layar langsung mendapat angka akhirnya', (
    tester,
  ) async {
    await show(tester, const CountUp(30));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+30'), findsNothing);
    expect(find.bySemanticsLabel('+30'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('+30'), findsOneWidget);
  });

  testWidgets('bilah mengisi dari nol, lalu dari nilai sebelumnya', (tester) async {
    double value() =>
        tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;
    await show(tester, const ProgressBar(0.5));
    expect(value(), 0);
    await tester.pumpAndSettle();
    expect(value(), 0.5);
    await show(tester, const ProgressBar(1));
    await tester.pump(const Duration(milliseconds: 50));
    expect(value(), inExclusiveRange(0.5, 1));
    await tester.pumpAndSettle();
    expect(value(), 1);
  });
}
