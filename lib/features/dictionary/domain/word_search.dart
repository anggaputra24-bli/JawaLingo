import 'dictionary_entry.dart';

/// Penyaring daftar kata. Tiap pilihan menentukan kata mana yang tampil dan judul barisnya.
enum WordFilter {
  semua('Semua'),
  ngoko('Ngoko'),
  krama('Krama'),
  budaya('Budaya');

  const WordFilter(this.label);

  final String label;

  /// Kata yang menjadi judul baris, atau null jika entri ini tidak masuk penyaring.
  String? titleOf(DictionaryEntry entry) => switch (this) {
    semua => entry.artiIndonesia,
    ngoko => entry.ngoko,
    krama => entry.krama,
    budaya => entry.category == 'budaya' ? entry.artiIndonesia : null,
  };

  String subtitleOf(DictionaryEntry entry) => switch (this) {
    ngoko || krama => entry.artiIndonesia,
    _ when entry.category == 'budaya' => '${entry.istilahJawa ?? 'Istilah'}  ·  Budaya',
    _ => [entry.ngoko, entry.krama].nonNulls.join('  ·  '),
  };

  /// Tulisan aksara dari bentuk Jawa yang tampil di baris ini.
  String aksaraOf(DictionaryEntry entry) => [
    if (this != krama) entry.aksara['ngoko'],
    if (this != ngoko) entry.aksara['krama'],
    entry.aksara['istilahJawa'],
  ].nonNulls.join('  ·  ');
}

/// Mencari di semua padanan tanpa membedakan kapital dan spasi tepi. Urutannya: sama persis,
/// awalan, bagian kata; yang setara diurutkan alfabetis. Kata kunci kosong menampilkan semuanya.
List<DictionaryEntry> searchWords(List<DictionaryEntry> entries, WordFilter filter, String query) {
  final keyword = query.trim().toLowerCase();

  int? rankOf(DictionaryEntry entry) {
    final words = [
      entry.artiIndonesia,
      entry.ngoko,
      entry.krama,
      entry.istilahJawa,
      entry.honorific,
    ].nonNulls.map((word) => word.toLowerCase());
    if (words.contains(keyword)) return 0;
    if (words.any((word) => word.startsWith(keyword))) return 1;
    if (words.any((word) => word.contains(keyword))) return 2;
    return null;
  }

  final matches = [
    for (final entry in entries)
      if ((filter.titleOf(entry), rankOf(entry)) case (final title?, final rank?))
        (entry: entry, title: title.toLowerCase(), rank: keyword.isEmpty ? 0 : rank),
  ];
  matches.sort((a, b) => a.rank != b.rank ? a.rank - b.rank : a.title.compareTo(b.title));
  return [for (final match in matches) match.entry];
}
