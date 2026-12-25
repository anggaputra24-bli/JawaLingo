import '../../features/quiz/domain/progress.dart';
import '../aksara.dart';
import 'content.dart';
import 'review_status.dart';

/// Penanda teks yang terpotong saat disalin dari Figma.
const truncatedMarker = '[LENGKAPI]';

/// [errors] merusak aplikasi dan harus selalu kosong. [gaps] adalah isi yang belum lengkap; hanya
/// boleh ada selama materinya berstatus draft.
typedef ContentReport = ({List<String> errors, List<ContentGap> gaps});
typedef ContentGap = ({String field, String problem});

ContentReport validateContent(Content content) {
  final errors = <String>[];
  final gaps = <ContentGap>[];

  void check(bool ok, String message) {
    if (!ok) errors.add(message);
  }

  void checkUnique(String kind, Iterable<String> ids) {
    final seen = <String>{};
    for (final id in ids) {
      check(seen.add(id), '$kind $id ganda');
    }
  }

  void gap(ReviewStatus status, String field, String problem) {
    if (status == ReviewStatus.approved) {
      errors.add('$field: $problem, padahal sudah approved');
    } else {
      gaps.add((field: field, problem: problem));
    }
  }

  void text(ReviewStatus status, String field, String? value, {int? minWords, int? maxWords}) {
    if (value == null || value.trim().isEmpty) return gap(status, field, 'belum ada');
    if (value.contains(truncatedMarker)) return gap(status, field, 'terpotong');
    if (minWords == null || maxWords == null) return;
    final words = value.trim().split(RegExp(r'\s+')).length;
    if (words < minWords || words > maxWords) {
      gap(status, field, '$words kata, seharusnya $minWords-$maxWords');
    }
  }

  checkUnique('Misi', content.missions.map((m) => m.missionId));
  checkUnique('Soal', content.questions.map((q) => q.questionId));
  checkUnique('Kata', content.dictionary.map((w) => w.wordId));
  checkUnique('Artikel', content.articles.map((a) => a.articleId));
  final orders = content.missions.map((m) => m.order).toList()..sort();
  check(
    orders.indexed.every((entry) => entry.$2 == entry.$1 + 1),
    'Nomor misi harus berurutan mulai dari 1',
  );

  final missionIds = {for (final m in content.missions) m.missionId};
  for (final m in content.missions) {
    final id = m.missionId;
    final count = content.questions.where((q) => q.missionId == id).length;
    check(count == questionsPerMission, '$id punya $count soal, seharusnya $questionsPerMission');
    check(m.examples.length >= 2, '$id butuh minimal 2 contoh');
    text(m.reviewStatus, '$id.title', m.title);
    text(m.reviewStatus, '$id.objective', m.objective);
    text(m.reviewStatus, '$id.body', m.body, minWords: 60, maxWords: 120);
    for (final (i, example) in m.examples.indexed) {
      text(m.reviewStatus, '$id.examples[$i].jawa', example.jawa);
      text(m.reviewStatus, '$id.examples[$i].arti', example.arti);
    }
  }

  for (final q in content.questions) {
    final id = q.questionId;
    final optionIds = {for (final o in q.options) o.optionId};
    check(missionIds.contains(q.missionId), '$id menunjuk misi ${q.missionId} yang tidak ada');
    check(q.options.length == 3, '$id harus punya 3 opsi');
    check(optionIds.length == q.options.length, '$id punya ID opsi ganda');
    check(
      {for (final o in q.options) o.text.trim().toLowerCase()}.length == q.options.length,
      '$id punya teks opsi yang sama',
    );
    check(optionIds.contains(q.correctId), '$id: kunci ${q.correctId} tidak ada di opsi');
    check(optionIds.containsAll(q.explanations.keys), '$id punya alasan untuk opsi yang tidak ada');
    text(q.reviewStatus, '$id.prompt', q.prompt);
    for (final o in q.options) {
      text(q.reviewStatus, '$id.options.${o.optionId}', o.text);
      text(q.reviewStatus, '$id.explanations.${o.optionId}', q.explanations[o.optionId]);
    }
  }

  for (final w in content.dictionary) {
    final id = w.wordId;
    check(['umum', 'budaya'].contains(w.category), '$id: kategori ${w.category} tidak dikenal');
    text(w.reviewStatus, '$id.artiIndonesia', w.artiIndonesia);
    if (w.category == 'budaya') {
      text(w.reviewStatus, '$id.istilahJawa', w.istilahJawa);
    } else {
      text(w.reviewStatus, '$id.ngoko', w.ngoko);
      text(w.reviewStatus, '$id.krama', w.krama);
    }
    check(w.forms.keys.toSet().containsAll(w.aksara.keys), '$id: aksara tanpa bentuk Latinnya');
    for (final form in w.forms.keys) {
      final aksara = w.aksara[form];
      text(w.reviewStatus, '$id.aksara.$form', aksara);
      check(aksara == null || isAksara(aksara), '$id.aksara.$form memuat huruf bukan aksara Jawa');
    }
    text(w.reviewStatus, '$id.usage', w.usage);
    text(w.reviewStatus, '$id.example.jawa', w.example.jawa);
    text(w.reviewStatus, '$id.example.arti', w.example.arti);
    text(w.reviewStatus, '$id.source', w.source);
  }

  final wordIds = {for (final w in content.dictionary) w.wordId};
  for (final a in content.articles) {
    final id = a.articleId;
    check(a.wordIds.toSet().length >= 2, '$id butuh minimal 2 istilah terkait');
    for (final wordId in a.wordIds) {
      check(wordIds.contains(wordId), '$id menunjuk kata $wordId yang tidak ada');
    }
    text(a.reviewStatus, '$id.title', a.title);
    text(a.reviewStatus, '$id.body', a.body, minWords: 100, maxWords: 150);
    text(a.reviewStatus, '$id.source', a.source);
  }

  return (errors: errors, gaps: gaps);
}
