// Menulis docs/KONTEN_DRAFT.md dari isi assets/content.
// Jalankan dari folder proyek: dart run tool/content_report.dart
import 'dart:convert';
import 'dart:io';

import 'package:jawalingo/core/content/content.dart';
import 'package:jawalingo/core/content/content_validator.dart';
import 'package:jawalingo/core/content/review_status.dart';

const _figma = 'https://www.figma.com/design/6jmddbgDDPwVn0qreGLPBn?node-id=';

Future<void> main() async {
  final content = await Content.load((path) => File(path).readAsString());
  final (:errors, :gaps) = validateContent(content);
  if (errors.isNotEmpty) {
    stderr.writeln('Konten tidak sah:\n${errors.join('\n')}');
    exitCode = 1;
    return;
  }

  final draft = jsonDecode(
    await File('docs/jawalingo_content_draft.json').readAsString(),
  ) as Map<String, dynamic>;
  final nodes = {
    for (final item in draft['incomplete'] as List)
      item['field'] as String: item['figmaNode'] as String,
  };
  String link(String field) {
    final figmaField = field
        .replaceFirst(RegExp(r'^(M\d\d)\.body$'), '${field.split('.').first}.intro')
        .replaceFirst(RegExp(r'\.explanations\.\w$'), '.explanation');
    final node = nodes[figmaField];
    return node == null ? '-' : '[$node]($_figma${node.replaceFirst(':', '-')})';
  }

  final truncated = gaps.where((g) => g.problem == 'terpotong').toList();
  final others = gaps.where((g) => g.problem != 'terpotong').toList();
  final drafts = <String, Iterable<ReviewStatus>>{
    'Misi': content.missions.map((m) => m.reviewStatus),
    'Soal': content.questions.map((q) => q.reviewStatus),
    'Kata kamus': content.dictionary.map((w) => w.reviewStatus),
    'Artikel': content.articles.map((a) => a.reviewStatus),
  };

  final report = StringBuffer('''
# Konten berstatus draft

Dibuat otomatis oleh `dart run tool/content_report.dart`. Jangan diedit langsung; perbaiki berkas di
`assets/content/`, lalu jalankan lagi perintahnya.

| Jenis | Draft | Total |
|---|---|---|
''');
  drafts.forEach((name, statuses) {
    final count = statuses.where((s) => s == ReviewStatus.draft).length;
    report.writeln('| $name | $count | ${statuses.length} |');
  });
  report.write('''

## Teks terpotong (${truncated.length})

Buka tautan Figma, salin teks lengkapnya, lalu ganti teks bertanda `$truncatedMarker`.

| Bagian | Node Figma |
|---|---|
''');
  for (final g in truncated) {
    report.writeln('| ${g.field} | ${link(g.field)} |');
  }
  report.write('''

## Perlu ditulis penyusun atau penelaah (${others.length})

| Bagian | Masalah |
|---|---|
''');
  for (final g in others) {
    report.writeln('| ${g.field} | ${g.problem} |');
  }
  report.write('''

## Tulisan aksara untuk ditinjau

Ditulis dari ejaan Latin menurut aturan baku dan belum diperiksa penutur. Perhatikan terutama bunyi e
(pepet atau taling). Perbaiki di `assets/content/dictionary.json`.

| Kata | Latin | Aksara |
|---|---|---|
''');
  for (final w in content.dictionary.where((w) => w.reviewStatus != ReviewStatus.approved)) {
    w.forms.forEach(
      (form, latin) => report.writeln('| ${w.wordId} | $latin | ${w.aksara[form]} |'),
    );
  }
  await File('docs/KONTEN_DRAFT.md').writeAsString(report.toString());
  stdout.writeln('Sah. ${truncated.length} terpotong, ${others.length} belum lengkap.');
}
