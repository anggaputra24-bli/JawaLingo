import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/core/content/content.dart';
import 'package:jawalingo/core/content/content_validator.dart';

/// Memuat materi asli, lalu mengubah satu berkas untuk meniru kesalahan penyusun.
Future<ContentReport> validateWith(String file, void Function(List<dynamic> items) edit) async {
  final content = await Content.load((path) async {
    final source = await rootBundle.loadString(path);
    if (!path.endsWith('$file.json')) return source;
    final items = jsonDecode(source) as List;
    edit(items);
    return jsonEncode(items);
  });
  return validateContent(content);
}

void main() {
  test('materi di aplikasi sah dan jumlahnya lengkap', () async {
    final content = await Content.load(rootBundle.loadString);
    expect(content.missions, hasLength(8));
    expect(content.questions, hasLength(24));
    expect(content.dictionary, hasLength(30));
    expect(content.articles, hasLength(3));
    expect(validateContent(content).errors, isEmpty);
  });

  test('pengantar yang terpotong hanya menampilkan kalimat utuhnya', () async {
    final content = await Content.load(rootBundle.loadString);
    expect(content.missions.first.shownBody, 'Sapalah orang sesuai waktu pertemuan.');
    for (final mission in content.missions.skip(1)) {
      expect(mission.shownBody, mission.body);
    }
  });

  test('soal M05 punya alasan untuk setiap opsi', () async {
    final gaps = (await validateWith('missions', (_) {})).gaps;
    expect(gaps.where((g) => g.field.startsWith('M05-Q')), isEmpty);
  });

  final mistakes = <String, (String, void Function(List<dynamic>), String)>{
    'misi kekurangan soal': ('questions', (q) => q.removeLast(), 'M08 punya 2 soal'),
    'ID soal ganda': ('questions', (q) => q[1]['questionId'] = 'M01-Q01', 'Soal M01-Q01 ganda'),
    'kunci tidak ada': ('questions', (q) => q[0]['correctId'] = 'D', 'kunci D'),
    'opsi kembar': (
      'questions',
      (q) => q[0]['options'][0]['text'] = q[0]['options'][1]['text'],
      'teks opsi yang sama',
    ),
    'opsi kurang': ('questions', (q) => (q[0]['options'] as List).removeAt(0), '3 opsi'),
    'nomor misi meloncat': ('missions', (m) => m[7]['order'] = 9, 'Nomor misi'),
    'istilah tidak ada': ('articles', (a) => a[0]['wordIds'][0] = 'K99', 'K99'),
    'istilah kurang': ('articles', (a) => a[0]['wordIds'] = ['K25'], 'minimal 2 istilah'),
    'approved tanpa sumber': (
      'dictionary',
      (w) => w[0]['reviewStatus'] = 'approved',
      'K01.source: belum ada, padahal sudah approved',
    ),
  };
  for (final MapEntry(key: name, value: (file, edit, message)) in mistakes.entries) {
    test('validator menolak: $name', () async {
      expect((await validateWith(file, edit)).errors, contains(contains(message)));
    });
  }

  test('status tinjauan wajib diisi', () {
    expect(
      validateWith('articles', (a) => (a[0] as Map).remove('reviewStatus')),
      throwsA(isA<TypeError>()),
    );
  });
}
