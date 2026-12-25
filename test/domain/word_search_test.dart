import 'package:flutter_test/flutter_test.dart';
import 'package:jawalingo/features/dictionary/domain/dictionary_entry.dart';
import 'package:jawalingo/features/dictionary/domain/word_search.dart';

import '../support/fake_progress_repository.dart';

DictionaryEntry word(String id, String arti, {String? ngoko, String? krama, String? honorific}) =>
    DictionaryEntry.fromJson({
      'wordId': id,
      'artiIndonesia': arti,
      'category': 'umum',
      'ngoko': ngoko,
      'krama': krama,
      'honorific': honorific,
      'example': {'jawa': '-', 'arti': '-'},
      'reviewStatus': 'draft',
    });

void main() {
  List<String> ids(List<DictionaryEntry> words) => [for (final w in words) w.wordId];

  test('urutan: sama persis, awalan, bagian kata, lalu alfabetis', () {
    final words = [
      word('bagian', 'Cepat', ngoko: 'Kebanter'),
      word('awalan-z', 'Zebra', ngoko: 'Banteng'),
      word('persis', 'Zaman', ngoko: 'Ban'),
      word('awalan-a', 'Air', ngoko: 'Banyu'),
      word('lain', 'Rumah', ngoko: 'Omah'),
    ];
    expect(ids(searchWords(words, WordFilter.semua, ' BAN ')), [
      'persis',
      'awalan-a',
      'awalan-z',
      'bagian',
    ]);
  });

  test('mencari di semua padanan 30 entri', () {
    for (final entry in testContent.dictionary) {
      final words = [
        entry.artiIndonesia,
        entry.ngoko,
        entry.krama,
        entry.istilahJawa,
        entry.honorific,
      ];
      for (final keyword in words.nonNulls) {
        final result = searchWords(testContent.dictionary, WordFilter.semua, ' $keyword ');
        expect(ids(result), contains(entry.wordId), reason: keyword);
      }
    }
    expect(ids(searchWords(testContent.dictionary, WordFilter.semua, ' NEDHA ')), ['K01']);
    expect(searchWords(testContent.dictionary, WordFilter.semua, 'xyzxyz'), isEmpty);
  });

  test('kata kunci kosong menampilkan semua; tiap penyaring urut menurut kata yang tampil', () {
    expect(searchWords(testContent.dictionary, WordFilter.semua, '  '), hasLength(30));
    expect(searchWords(testContent.dictionary, WordFilter.budaya, ''), hasLength(6));
    for (final filter in WordFilter.values) {
      final titles = [
        for (final entry in searchWords(testContent.dictionary, filter, ''))
          filter.titleOf(entry)!.toLowerCase(),
      ];
      expect(titles, [...titles]..sort(), reason: filter.label);
    }
  });
}
