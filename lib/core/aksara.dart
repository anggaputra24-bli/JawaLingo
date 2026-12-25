/// Dua puluh aksara dasar (nglegena) menurut urutan hanacaraka, lima per baris. Kodenya mengikuti nama
/// huruf di blok Javanese pada standar Unicode, misalnya U+A99D "JAVANESE LETTER DDA" untuk dha.
const aksaraNglegena = [
  ('ꦲ', 'ha'), ('ꦤ', 'na'), ('ꦕ', 'ca'), ('ꦫ', 'ra'), ('ꦏ', 'ka'), //
  ('ꦢ', 'da'), ('ꦠ', 'ta'), ('ꦱ', 'sa'), ('ꦮ', 'wa'), ('ꦭ', 'la'), //
  ('ꦥ', 'pa'), ('ꦝ', 'dha'), ('ꦗ', 'ja'), ('ꦪ', 'ya'), ('ꦚ', 'nya'), //
  ('ꦩ', 'ma'), ('ꦒ', 'ga'), ('ꦧ', 'ba'), ('ꦛ', 'tha'), ('ꦔ', 'nga'), //
];

// Ciri visual lima aksara dasar untuk pembaca layar, tanpa menyebut bunyinya supaya kunci soal
// tidak bocor. Status: draft, perlu ditinjau penelaah bahasa.
const _shapes = {
  'ꦲ': 'lengkung di kiri, lekuk terbuka di tengah bawah, dan dua lengkung rapat di kanan',
  'ꦤ': 'lengkung di kiri, simpul kecil di tengah bawah, dan satu lengkung di kanan',
  'ꦕ': 'lengkung lebar di kiri dengan simpul di bawahnya, dan garis miring menuju kaki kanan',
  'ꦫ': 'garis datar pendek di kiri atas yang menekuk ke bawah, dan satu lengkung di kanan',
  'ꦏ': 'lengkung di kiri, simpul kecil di tengah bawah, dan dua lengkung rapat di kanan',
};

final _aksara = RegExp('[\u{A980}-\u{A9DF}]');

/// Benar jika seluruh [text] berupa aksara Jawa.
bool isAksara(String text) => text.isNotEmpty && text.replaceAll(_aksara, '').isEmpty;

bool hasAksara(String text) => _aksara.hasMatch(text);

/// Teks pengganti untuk pembaca layar, atau null jika [text] tidak memuat aksara Jawa.
String? aksaraLabel(String text) => hasAksara(text)
    ? text.replaceAllMapped(
        _aksara,
        (match) => 'aksara dengan ${_shapes[match[0]] ?? 'bentuk lain'};',
      )
    : null;
