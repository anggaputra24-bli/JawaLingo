/// Dua puluh aksara dasar (nglegena) menurut urutan hanacaraka, lima per baris. Kodenya mengikuti nama
/// huruf di blok Javanese pada standar Unicode, misalnya U+A99D "JAVANESE LETTER DDA" untuk dha.
const aksaraNglegena = [
  ('ꦲ', 'ha'), ('ꦤ', 'na'), ('ꦕ', 'ca'), ('ꦫ', 'ra'), ('ꦏ', 'ka'), //
  ('ꦢ', 'da'), ('ꦠ', 'ta'), ('ꦱ', 'sa'), ('ꦮ', 'wa'), ('ꦭ', 'la'), //
  ('ꦥ', 'pa'), ('ꦝ', 'dha'), ('ꦗ', 'ja'), ('ꦪ', 'ya'), ('ꦚ', 'nya'), //
  ('ꦩ', 'ma'), ('ꦒ', 'ga'), ('ꦧ', 'ba'), ('ꦛ', 'tha'), ('ꦔ', 'nga'), //
];

/// Bentuk angka 1 sampai 9 lalu 0, dari "Materi Aksara Jawa" bagian D.
const angkaJawa = [
  ('꧑', '1'), ('꧒', '2'), ('꧓', '3'), ('꧔', '4'), ('꧕', '5'), //
  ('꧖', '6'), ('꧗', '7'), ('꧘', '8'), ('꧙', '9'), ('꧐', '0'), //
];

/// Tulisan aksara untuk judul halaman. Status: draft, perlu ditinjau penelaah bahasa.
const judulAksara = {
  'Sinau basa': 'ꦱꦶꦤꦲꦸ ꦧꦱ',
  'Bausastra': 'ꦧꦲꦸꦱꦱ꧀ꦠꦿ',
  'Jelajah budaya': 'ꦗꦼꦭꦗꦃ ꦧꦸꦢꦪ',
  'Profilku': 'ꦥꦿꦺꦴꦥ꦳ꦶꦭ꧀ꦏꦸ',
  'Aksara Jawa': 'ꦲꦏ꧀ꦱꦫ ꦗꦮ',
  'Angka Jawa': 'ꦲꦁꦏ ꦗꦮ',
};

/// [number] dalam angka Jawa, diapit pada pangkat seperti di dalam kalimat: 28 menjadi ꧇꧒꧘꧇.
String tulisAngkaJawa(int number) {
  final glyphs = {for (final (glyph, digit) in angkaJawa) digit: glyph};
  return '꧇${'$number'.split('').map((digit) => glyphs[digit]).join()}꧇';
}

// Ciri visual aksara dasar untuk pembaca layar, tanpa menyebut bunyinya supaya kunci soal
// tidak bocor. Status: draft, perlu ditinjau penelaah bahasa.
const _shapes = {
  'ꦲ': 'lengkung di kiri, lekuk terbuka di tengah bawah, dan dua lengkung rapat di kanan',
  'ꦤ': 'lengkung di kiri, simpul kecil di tengah bawah, dan satu lengkung di kanan',
  'ꦕ': 'lengkung lebar di kiri dengan simpul di bawahnya, dan garis miring menuju kaki kanan',
  'ꦫ': 'garis datar pendek di kiri atas yang menekuk ke bawah, dan satu lengkung di kanan',
  'ꦏ': 'lengkung di kiri, simpul kecil di tengah bawah, dan dua lengkung rapat di kanan',
  'ꦢ': 'atap datar di kiri yang menyambung ke garis miring bersimpul, dan satu lengkung di kanan',
  'ꦠ': 'lengkung di kiri, garis berkelok seperti huruf S di tengah, dan satu lengkung rapat di kanan',
  'ꦱ': 'lengkung lebar di kiri dengan simpul di bawahnya, dan satu lengkung terpisah di kanan',
  'ꦮ': 'lengkung di kiri, lekuk terbuka di tengah bawah, dan ujung datar di kanan atas',
  'ꦭ': 'dua lengkung rapat di kiri, lekuk terbuka di tengah bawah, dan satu lengkung di kanan',
  'ꦥ': 'lengkung di kiri, lekuk terbuka di tengah bawah, dan satu lengkung di kanan',
  'ꦝ': 'lengkung di kiri, dua lekuk kecil di tengah bawah, dan satu lengkung di kanan',
  'ꦗ': 'lengkung di kiri, dan garis datar di kanan atas yang menekuk tajam ke dalam lalu turun ke kanan',
  'ꦪ': 'tiga lengkung berjajar yang dihubungkan dua lekuk terbuka di bawah',
  'ꦚ': 'lengkung di kiri, kait kecil di tengah, dan tiga kaki rapat di kanan',
  'ꦩ': 'atap datar di kiri, lekuk seperti angka tiga di tengah, dan satu lengkung di kanan',
  'ꦒ': 'kait terbuka di kiri dan tiga kaki rapat tanpa lekuk di bawah',
  'ꦧ': 'lengkung di kiri, kait kecil di tengah, dan dua kaki rapat di kanan',
  'ꦛ': 'lengkung di kiri, kait kecil di tengah, ekor melingkar di bawah, dan satu kaki di kanan',
  'ꦔ': 'lengkung di kiri, kait kecil di tengah, dan satu kaki di kanan',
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
