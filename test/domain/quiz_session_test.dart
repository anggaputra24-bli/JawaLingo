import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/core/aksara.dart';
import 'package:jawalingo/features/quiz/domain/quiz_session.dart';

import 'progress_test.dart';

void main() {
  QuizSession start() => QuizSession(mission: missions[0], questions: questionsOf('M01'));

  test('uji U05: pilihan bisa diganti sebelum diperiksa, lalu terkunci', () {
    final quiz = start()..check();
    expect(quiz.checked, isFalse, reason: 'belum ada pilihan');

    quiz
      ..select('C')
      ..select('A')
      ..check()
      ..check()
      ..select('B');
    expect(quiz.selected, 'A');
    expect(quiz.answers, {'M01-Q01': 'A'});
  });

  test('soal berikutnya hanya setelah diperiksa, dan percobaan lengkap setelah tiga jawaban', () {
    final quiz = start()
      ..select('A')
      ..next();
    expect(quiz.index, 0);
    for (final answer in ['A', 'B', 'A']) {
      expect(quiz.isComplete, isFalse);
      quiz
        ..select(answer)
        ..check()
        ..next();
    }
    expect(quiz.index, 2);
    expect(quiz.isComplete, isTrue);
    final attempt = quiz.toAttempt(senin);
    expect(attempt.answers, {'M01-Q01': 'A', 'M01-Q02': 'B', 'M01-Q03': 'A'});
    expect(attempt.finishedAt, senin);
  });

  test('tiap kuis punya ID percobaan sendiri', () {
    expect({for (var i = 0; i < 100; i++) start().attemptId}, hasLength(100));
  });

  test('label aksara berbeda untuk tiap huruf dan tidak menyebut bunyinya', () {
    final labels = {for (final (glyph, _) in aksaraNglegena) aksaraLabel(glyph)!};
    expect(labels, hasLength(aksaraNglegena.length));
    for (final label in labels) {
      expect(hasAksara(label), isFalse);
      expect(
        RegExp(
          '\\b(${aksaraNglegena.map((a) => a.$2).join('|')})\\b',
          caseSensitive: false,
        ).hasMatch(label),
        isFalse,
      );
    }
    expect(aksaraLabel('Ayo mangan.'), isNull);
  });
}
