import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/core/aksara.dart';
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

/// Membaca aksara Jawa menjadi Latin tanpa membedakan bunyi e.
String readAksara(String aksara) {
  const vowels = {'\u{A9B6}': 'i', '\u{A9B8}': 'u', '\u{A9BA}': 'e', '\u{A9BC}': 'e'};
  const endings = {'\u{A981}': 'ng', '\u{A982}': 'r', '\u{A983}': 'h'};
  final letters = {for (final (glyph, sound) in aksaraNglegena) glyph: sound};
  var latin = '';
  void changeVowel(String vowel) => latin = latin.substring(0, latin.length - 1) + vowel;
  for (final char in aksara.split('')) {
    if (letters[char] case final sound?) {
      // Ha juga menjadi tempat vokal di awal kata dan di antara dua vokal; h asli hanya di "dhahar".
      final silent = sound == 'ha' && !latin.endsWith('dha');
      latin += silent ? 'a' : sound;
    } else if (vowels[char] case final vowel?) {
      changeVowel(vowel);
    } else if (endings[char] case final ending?) {
      latin += ending;
    } else {
      switch (char) {
        case '\u{A9C0}': // pangkon
          changeVowel('');
        case '\u{A9B4}': // tarung: e menjadi o
          changeVowel('o');
        case '\u{A9B3}': // cecak telu: pa menjadi fa (aksara rekan)
          latin = '${latin.substring(0, latin.length - 2)}fa';
        case '\u{A9BF}': // cakra
          changeVowel('ra');
        case '\u{A989}': // pa cerek
          latin += 're';
        case '\u{A98A}': // nga lelet
          latin += 'le';
        default:
          fail('Aksara tidak dikenal: $char');
      }
    }
  }
  return latin.replaceAll('nyj', 'nj');
}

void main() {
  test('materi di aplikasi sah dan jumlahnya lengkap', () async {
    final content = await Content.load(rootBundle.loadString);
    expect(content.missions, hasLength(13));
    expect(content.questions, hasLength(39));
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

  test('kunci dan alasan soal aksara cocok dengan tabel aksara', () async {
    final sounds = {for (final (glyph, sound) in aksaraNglegena) glyph: sound};
    // "ꦧ ꦛ" dan "Ba dan Tha" sama-sama menjadi "ba tha".
    String read(String text) => text
        .split('')
        .map((char) => sounds[char] ?? char)
        .join()
        .replaceAll(' dan ', ' ')
        .toLowerCase();
    final asked = RegExp(
      r'^(?:Pilih aksara |Apa bunyi aksara |Pasangan mana yang dibaca )(.+)[.?]$',
    );
    final pair = RegExp(r'(\S+) (?:dibaca|ditulis) (\S+?)\.?(?= dan|$)');

    final content = await Content.load(rootBundle.loadString);
    final taught = <String>{};
    for (final mission in content.missions.where((m) => m.category == 'HANACARAKA')) {
      taught.addAll(mission.examples.expand((e) => read(e.jawa).split(' ')));
      for (final question in content.questionsOf(mission.missionId)) {
        final answer = read(asked.firstMatch(question.prompt)!.group(1)!);
        for (final option in question.options) {
          expect(
            read(option.text) == answer,
            option.optionId == question.correctId,
            reason: '${question.questionId} ${option.optionId}',
          );
        }
        for (final reason in question.explanations.values) {
          expect(pair.hasMatch(reason), isTrue, reason: reason);
          for (final match in pair.allMatches(reason)) {
            expect(read(match[1]!), read(match[2]!), reason: reason);
          }
        }
      }
    }
    expect(taught, sounds.values.toSet());
  });

  test('judul beraksara terbaca kembali sebagai judul Latinnya', () {
    for (final MapEntry(key: latin, value: aksara) in judulAksara.entries) {
      expect(aksara.split(' ').map(readAksara).join(' '), latin.toLowerCase());
    }
  });

  test('tulisan aksara kamus terbaca kembali sebagai kata Latinnya', () async {
    final content = await Content.load(rootBundle.loadString);
    expect(readAksara('ꦥꦤ꧀ꦝꦮ'), 'pandhawa'); // contoh dari Materi Aksara Jawa halaman 6
    for (final word in content.dictionary) {
      expect(word.aksara.keys, unorderedEquals(word.forms.keys), reason: word.wordId);
      word.forms.forEach((form, latin) {
        expect(readAksara(word.aksara[form]!), latin.toLowerCase(), reason: '${word.wordId} $form');
      });
    }
  });

  test('soal M05 punya alasan untuk setiap opsi', () async {
    final gaps = (await validateWith('missions', (_) {})).gaps;
    expect(gaps.where((g) => g.field.startsWith('M05-Q')), isEmpty);
  });

  final mistakes = <String, (String, void Function(List<dynamic>), String)>{
    'misi kekurangan soal': ('questions', (q) => q.removeLast(), 'M13 punya 2 soal'),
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
