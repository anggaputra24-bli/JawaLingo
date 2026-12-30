# Kuis dan materi Jawalingo

Panduan ini menjelaskan isi materi, cara kerja kuis, dan cara mengubah keduanya. Cara memasang proyek dan
memakai Git ada di [CONTRIBUTING.md](../CONTRIBUTING.md).

- Mau menulis atau memperbaiki materi: baca bagian 1, 2, 5, dan 6. Tidak perlu bisa Dart.
- Mau mengubah kode kuis: baca bagian 3, 4, dan 7.

## 1. Gambaran singkat

Ada **13 misi**. Setiap misi berisi satu materi pendek dan **3 soal** pilihan ganda, jadi totalnya 39 soal.

```
Tab Belajar → pilih misi → baca materi → Mulai kuis → 3 soal → hasil → misi berikutnya terbuka
```

Semua isinya ada di empat berkas di `assets/content/`:

| Berkas | Isi | Jumlah |
|---|---|---|
| `missions.json` | Materi tiap misi | 13 misi |
| `questions.json` | Soal, kunci, dan alasan jawaban | 39 soal |
| `dictionary.json` | Kata di tab Kamus | 30 kata |
| `articles.json` | Bacaan di tab Budaya | 3 bacaan |

Halaman 20 aksara dan angka Jawa tidak memakai berkas itu. Datanya ada di `lib/core/aksara.dart`.

**Semua materi masih berstatus draf.** Belum ada yang diperiksa penutur Jawa.

## 2. Daftar misi dan soal

Panjang materi yang diminta adalah 60 sampai 120 kata.

| Misi | Judul | Yang dipelajari | Panjang materi | Alasan jawaban |
|---|---|---|---|---|
| 01 | Salam dan sapaan | Memilih ungkapan dasar sesuai situasi. | Terpotong | 3 dari 9 |
| 02 | Kata sehari-hari | Mengenali kosakata lingkungan sehari-hari. | 13 kata, kurang | 3 dari 9 |
| 03 | Ngoko karo kanca | Bercakap dengan teman akrab dalam suasana santai. | 13 kata, kurang | 3 dari 9 |
| 04 | Berbicara sopan | Menjawab dengan sopan saat berbicara kepada guru. | 13 kata, kurang | 3 dari 9 |
| 05 | Unggah-ungguh basa | Membedakan lawan bicara dan pelaku tindakan. | 15 kata, kurang | 9 dari 9 |
| 06 | Di kantin kampus | Mengikuti pergantian peran dalam satu percakapan. | 13 kata, kurang | 3 dari 9 |
| 07 | Aksara Jawa | Mengenali bentuk dasar ha, na, ca, ra, dan ka. | 12 kata, kurang | 3 dari 9 |
| 08 | Jelajah budaya | Menghubungkan istilah dengan bacaan budaya. | 17 kata, kurang | 3 dari 9 |
| 09 | Aksara da, ta, dan sa | Mengenali bentuk dasar da, ta, dan sa. | 74 kata | 9 dari 9 |
| 10 | Aksara wa, la, dan pa | Mengenali bentuk dasar wa, la, dan pa. | 71 kata | 9 dari 9 |
| 11 | Aksara dha, ja, dan ya | Mengenali bentuk dasar dha, ja, dan ya. | 71 kata | 9 dari 9 |
| 12 | Aksara nya, ma, dan ga | Mengenali bentuk dasar nya, ma, dan ga. | 69 kata | 9 dari 9 |
| 13 | Aksara ba, tha, dan nga | Mengenali bentuk dasar ba, tha, dan nga. | 70 kata | 9 dari 9 |

### Semua soal dan kuncinya

Daftar ini disalin pada 30 Desember 2026. Kalau berbeda, yang benar adalah `questions.json`.

| Soal | Pertanyaan | A | B | C | Kunci |
|---|---|---|---|---|---|
| M01-Q01 | Pagi hari di sekolah. Bagaimana kamu menyapa guru? | Sugeng dalu. | Sugeng enjing. | Sugeng sonten. | B |
| M01-Q02 | Temanmu meminjamkan buku. Ucapkan terima kasih. | Matur nuwun. | Nuwun sewu. | Sugeng enjing. | A |
| M01-Q03 | Kamu ingin permisi lewat di depan seseorang. | Sugeng dalu. | Sugeng enjing. | Nuwun sewu. | C |
| M02-Q01 | Apa arti omah? | Air | Rumah | Jalan | B |
| M02-Q02 | Berapa jumlah buku dalam frasa “buku loro”? | Dua | Satu | Tiga | A |
| M02-Q03 | Apa warna tas dalam frasa “tas abang”? | Hijau | Hitam | Merah | C |
| M03-Q01 | Pilih kata ganti diri sendiri dalam ngoko. | Kula | Dheweke | Aku | C |
| M03-Q02 | Katakan “Aku sudah makan” dalam ngoko. | Aku wis mangan. | Kula sampun nedha. | Bapak sampun dhahar. | A |
| M03-Q03 | Temanmu mengajak pulang. Pilih ajakan pulang dalam ngoko. | Ayo sinau. | Ayo mulih. | Ayo mangan. | B |
| M04-Q01 | Mana kata ganti “saya” dalam krama? | Aku | Kula | Kowe | B |
| M04-Q02 | Pilih padanan krama untuk “sudah”. | Sampun | Wis | Dereng | A |
| M04-Q03 | Katakan “Saya akan pergi” kepada guru dalam krama. | Aku arep lunga. | Kula sampun nedha. | Kula badhe kesah. | C |
| M05-Q01 | Di kantin, teman akrabmu bertanya apakah kamu sudah makan. Pilih jawaban dalam ragam ngoko yang biasa kalian pakai. | Aku wis mangan. | Kula sampun nedha. | Kula sampun dhahar. | A |
| M05-Q02 | Dosen bertanya apakah kamu sudah makan. Bagaimana kamu menjawab dengan krama saat menceritakan tindakanmu sendiri? | Aku wis mangan. | Kula sampun nedha. | Kula sampun dhahar. | B |
| M05-Q03 | Kamu ingin bertanya dengan hormat apakah Bapak sudah makan. Pilih kalimat yang paling sesuai untuk situasi ini. | Bapak wis mangan? | Bapak sampun nedha? | Bapak sampun dhahar? | C |
| M06-Q01 | Kamu di kantin bersama teman akrab. Ajak dia makan dalam ngoko. | Ayo mangan. | Ayo mulih. | Ayo sinau. | A |
| M06-Q02 | Bu Dosen datang. Sekarang pukul delapan pagi. Sapalah beliau. | Sugeng dalu, Bu. | Sugeng enjing, Bu. | Sugeng sonten, Bu. | B |
| M06-Q03 | Kamu harus ke kelas. Berpamitanlah kepada Bu Dosen. | Ayo mangan. | Sugeng enjing. | Kula nyuwun pamit. | C |
| M07-Q01 | Pilih aksara Ha. | ꦤ | ꦕ | ꦲ | C |
| M07-Q02 | Apa bunyi aksara ꦤ? | Na | Ra | Ca | A |
| M07-Q03 | Pasangan mana yang dibaca Ra dan Ka? | ꦲ ꦕ | ꦫ ꦏ | ꦤ ꦏ | B |
| M08-Q01 | Siapa yang memainkan tokoh wayang kulit? | Dalang | Penonton | Perajin batik | A |
| M08-Q02 | Apa fungsi malam pada batik? | Menjahit kain | Merintangi warna | Mengeringkan kain | B |
| M08-Q03 | Manakah alat musik dalam gamelan? | Canting | Wayang | Gong | C |
| M09-Q01 | Pilih aksara Da. | ꦕ | ꦢ | ꦱ | B |
| M09-Q02 | Apa bunyi aksara ꦠ? | Da | Sa | Ta | C |
| M09-Q03 | Pasangan mana yang dibaca Ta dan Sa? | ꦠ ꦱ | ꦠ ꦕ | ꦢ ꦱ | A |
| M10-Q01 | Pilih aksara Wa. | ꦥ | ꦲ | ꦮ | C |
| M10-Q02 | Apa bunyi aksara ꦭ? | La | Pa | Ha | A |
| M10-Q03 | Pasangan mana yang dibaca La dan Pa? | ꦮ ꦥ | ꦭ ꦥ | ꦭ ꦲ | B |
| M11-Q01 | Pilih aksara Dha. | ꦝ | ꦢ | ꦥ | A |
| M11-Q02 | Apa bunyi aksara ꦗ? | Dha | Ja | Ya | B |
| M11-Q03 | Pasangan mana yang dibaca Ja dan Ya? | ꦗ ꦭ | ꦝ ꦪ | ꦗ ꦪ | C |
| M12-Q01 | Pilih aksara Nya. | ꦪ | ꦚ | ꦒ | B |
| M12-Q02 | Apa bunyi aksara ꦩ? | Ma | Da | Nya | A |
| M12-Q03 | Pasangan mana yang dibaca Ma dan Ga? | ꦒ ꦩ | ꦩ ꦏ | ꦩ ꦒ | C |
| M13-Q01 | Pilih aksara Ba. | ꦚ | ꦔ | ꦧ | C |
| M13-Q02 | Apa bunyi aksara ꦛ? | Ba | Tha | Nga | B |
| M13-Q03 | Pasangan mana yang dibaca Tha dan Nga? | ꦛ ꦔ | ꦔ ꦛ | ꦛ ꦧ | A |

## 3. Cara kerja kuis

### Yang dialami pengguna

1. Pengguna membuka misi. Misi yang terkunci hanya menampilkan syarat untuk membukanya.
2. Halaman materi menampilkan tujuan, penjelasan, dan contoh, lalu tombol **Mulai kuis**.
3. Aplikasi memeriksa koneksi. Kuis baru butuh server, tetapi membaca materi tidak.
4. Pengguna memilih A, B, atau C. Pilihan masih bisa diganti sampai menekan **Periksa jawaban**.
5. Setelah diperiksa, jawaban terkunci. Kunci dan alasannya langsung muncul.
6. Setelah soal ketiga, hasil disimpan di HP, lalu dikirim ke server.
7. Halaman hasil menampilkan jumlah benar, XP baru, dan nilai terbaik. Jawaban bisa ditinjau lagi.

Kalau pengguna keluar sebelum soal ketiga diperiksa, jawabannya hilang dan tidak dihitung.
Urutan soal dan pilihan selalu sama, tidak diacak.

### Aturan nilai

| Aturan | Isinya |
|---|---|
| Lulus | Minimal 2 dari 3 benar |
| Membuka misi | Misi sebelumnya harus lulus. Misi 01 selalu terbuka |
| Nilai terbaik | Tidak pernah turun, jadi misi yang sudah lulus tetap lulus |
| XP | 10 XP untuk setiap soal yang **pertama kali** dijawab benar. Paling banyak 390 XP |
| Level | Naik setiap 50 XP. Level tertinggi saat ini 8 |
| Target harian | Terpenuhi setelah menyelesaikan satu kuis hari itu, lulus atau tidak (waktu WIB) |
| Streak | Jumlah hari berturut-turut yang targetnya terpenuhi |
| Lencana Langkah Pertama | Lulus 1 misi |
| Lencana Rajin Sinau | Mengumpulkan 30 XP |
| Lencana Penjelajah Jawa | Lulus 8 misi |

**Contoh.** Budi mengerjakan Misi 01 tiga kali:

| Percobaan | Benar | XP baru | Total XP | Status |
|---|---|---|---|---|
| 1 | Soal 1 | +10 | 10 | Belum lulus |
| 2 | Soal 1 dan 2 | +10 | 20 | Lulus, Misi 02 terbuka |
| 3 | Tidak ada | 0 | 20 | Tetap lulus, nilai terbaik tetap 2/3 |

Pada percobaan kedua, soal 1 tidak memberi XP lagi karena sudah pernah benar.

### Kalau internet putus

Kuis yang sudah dimulai tetap bisa diselesaikan. Hasilnya disimpan di HP dan dikirim ulang setiap 15 detik,
juga saat aplikasi dibuka lagi. Selama ada hasil yang belum terkirim, kuis baru tidak bisa dimulai.

## 4. Kode kuis

Jawaban dinilai **server**. Aplikasi hanya mengirim pilihan pengguna, bukan nilainya, supaya XP tidak bisa
dicurangi.

```
questions.json ──(functions/build-key.js)──> answer-key.json
                                                  │
HP: jawaban ──> antrean di HP ──> submitAttempt ──┴─> nilai dan XP disimpan ──> HP: halaman hasil
```

| Berkas | Tugasnya |
|---|---|
| `lib/features/learn/domain/mission.dart`, `question.dart` | Bentuk data misi dan soal |
| `lib/features/learn/presentation/mission_page.dart` | Halaman materi |
| `lib/features/quiz/domain/quiz_session.dart` | Pilih, periksa, dan lanjut ke soal berikutnya |
| `lib/features/quiz/domain/progress.dart` | Aturan lulus, XP, level, streak, dan lencana |
| `lib/features/quiz/data/attempt_queue.dart` | Menyimpan hasil di HP dan mengirim ulang |
| `lib/features/quiz/presentation/quiz_page.dart` | Halaman kuis |
| `lib/features/quiz/presentation/question_view.dart` | Pilihan jawaban dan alasannya |
| `lib/features/quiz/presentation/result_view.dart` | Halaman hasil |
| `functions/index.js` | `submitAttempt`, penerima jawaban di server |
| `functions/scoring.js` | Penilaian di server |
| `lib/core/content/content_validator.dart` | Pemeriksa isi materi |

Aturan nilai ada di **dua tempat**: `progress.dart` dan `scoring.js`. Kalau mengubah batas lulus atau XP,
ubah keduanya.

## 5. Bentuk datanya

### Misi di `missions.json`

```json
{
  "missionId": "M03",
  "order": 3,
  "category": "NGOKO",
  "title": "Ngoko karo kanca",
  "objective": "Bercakap dengan teman akrab dalam suasana santai.",
  "body": "Pakai ngoko saat bercakap santai dengan teman akrab yang biasa memakai ragam ini.",
  "examples": [
    { "jawa": "Aku wis mangan.", "arti": "Aku sudah makan." },
    { "jawa": "Ayo mulih.", "arti": "Ayo pulang." }
  ],
  "version": 1,
  "reviewStatus": "draft"
}
```

| Kolom | Artinya | Aturan |
|---|---|---|
| `missionId` | Kode misi | Tidak boleh sama dan jangan diganti, karena progres pengguna memakai kode ini |
| `order` | Urutan misi | 1, 2, 3, dan seterusnya tanpa melompat |
| `category` | Tulisan kecil di atas judul | Huruf besar |
| `title`, `objective` | Judul dan tujuan | Wajib diisi |
| `body` | Penjelasan | 60 sampai 120 kata |
| `examples` | Contoh dan artinya | Minimal 2 |
| `version` | Versi soal misi ini | Lihat bagian 6 |
| `reviewStatus` | Status tinjauan | `draft` atau `approved` |

### Soal di `questions.json`

```json
{
  "questionId": "M14-Q01",
  "missionId": "M14",
  "instruction": "Pilih respons yang tepat",
  "prompt": "Pertanyaannya",
  "options": [
    { "optionId": "A", "text": "Pilihan pertama" },
    { "optionId": "B", "text": "Pilihan kedua" },
    { "optionId": "C", "text": "Pilihan ketiga" }
  ],
  "correctId": "A",
  "explanations": {
    "A": "Kenapa A benar.",
    "B": "Kenapa B belum tepat.",
    "C": "Kenapa C belum tepat."
  },
  "reviewStatus": "draft"
}
```

| Kolom | Artinya | Aturan |
|---|---|---|
| `questionId` | Kode soal | Tidak boleh sama dan jangan diganti |
| `missionId` | Milik misi mana | Tepat 3 soal per misi |
| `instruction` | Perintah di atas soal | Contoh: `Pilih jawaban yang tepat` |
| `prompt` | Pertanyaannya | Wajib diisi |
| `options` | Pilihan jawaban | Tepat 3, teksnya tidak boleh sama |
| `correctId` | Kunci | Salah satu `optionId` |
| `explanations` | Alasan tiap pilihan | Idealnya A, B, dan C terisi |

Kalau alasan untuk pilihan yang salah belum ditulis, aplikasi menampilkan alasan jawaban yang benar.

## 6. Cara mengubah materi

### Memperpanjang materi atau menambah alasan

1. Buat branch, misalnya `git switch -c konten/misi-02`.
2. Ubah `body` di `missions.json` atau `explanations` di `questions.json`.
3. Periksa:

   ```
   dart run tool/content_report.dart
   flutter test
   ```

   Perintah pertama menampilkan kesalahan kalau ada, dan memperbarui daftar kekurangan di
   [KONTEN_DRAFT.md](KONTEN_DRAFT.md).
4. Jalankan aplikasinya, buka misinya, lalu baca hasilnya di layar.

Pada Misi 01, ada teks bertanda `[LENGKAPI]`. Artinya kalimat itu terpotong. Ganti dengan kalimat lengkap dan
hapus tandanya. Satu tes di `test/content_test.dart` memeriksa potongan itu, jadi sesuaikan juga tesnya.

### Mengubah soal, pilihan, atau kunci

Lakukan langkah di atas, ditambah dua hal:

1. **Naikkan `version`** misi itu di `missions.json`, misalnya dari 1 menjadi 2. Tanpa ini, jawaban dari
   aplikasi versi lama bisa dinilai memakai kunci yang baru.
2. **Matikan lalu nyalakan lagi server**, karena kunci di server dibuat saat server dinyalakan.

Aplikasi dan server harus memakai versi yang sama. Kalau berbeda, hasil kuis ditolak dengan pesan bahwa
materinya sudah diperbarui. Setelah versi naik, HP perlu dipasangi aplikasi yang baru. Beberapa tes juga
menuliskan `version: 1`, jadi sesuaikan kalau ada yang gagal.

### Menambah misi baru

1. Tambahkan satu misi di akhir `missions.json` dengan `missionId` `M14` dan `order` 14.
2. Tambahkan tiga soal di `questions.json`: `M14-Q01`, `M14-Q02`, dan `M14-Q03`.
3. Jalankan `dart run tool/content_report.dart`.
4. Sesuaikan tes yang menghitung jumlah misi. Saat dicoba, empat tes ini gagal karena masih menganggap
   Misi 13 yang terakhir:
   - `test/content_test.dart`: jumlah materi, dan "misi kekurangan soal"
   - `test/learn_quiz_test.dart`: "M13 lulus tidak menawarkan misi berikutnya", dan "U10 berhenti di 390 XP"
5. Nyalakan ulang server, lalu coba misinya di aplikasi.

Daftar misi, nomor "dari 13", dan total misi di Profil menyesuaikan sendiri. Lencana Penjelajah Jawa tetap
8 misi. Bicarakan dulu dengan tim sebelum menambah misi, karena jumlahnya sudah berbeda dari PRD yang
meminta 8.

**Khusus kategori `HANACARAKA`:** tes mencocokkan kunci dengan tabel aksara, jadi pertanyaannya harus memakai
salah satu pola ini:

- `Pilih aksara Ha.`
- `Apa bunyi aksara ꦤ?`
- `Pasangan mana yang dibaca Ra dan Ka?`

Alasannya memakai pola `ꦲ dibaca Ha.`

### Menulis soal yang baik

- Jawabannya bisa ditemukan dari materi atau contoh di misi yang sama.
- Hanya ada satu jawaban yang benar.
- Pilihan yang salah masih masuk akal, misalnya kata yang sering tertukar.
- Tulis situasinya: siapa yang bicara dan kepada siapa. Ini penting untuk ngoko dan krama.
- Alasan menjelaskan **kenapa**, bukan hanya mengulang "jawaban ini salah".
- Letak kunci bervariasi antara A, B, dan C.

Misi 05 bisa dijadikan contoh, karena ketiga pilihannya sudah punya alasan.

### Yang tidak boleh

- Mengarang kosakata, terjemahan, tulisan aksara, atau sumber. Kalau belum yakin, biarkan kosong.
- Menyalin isi buku atau situs tanpa izin. Tulis dengan kalimat sendiri dan cantumkan sumbernya.
- Mengganti `draft` menjadi `approved` sebelum diperiksa penutur Jawa.

## 7. Pesan kesalahan yang sering muncul

| Pesan | Artinya |
|---|---|
| `M14 punya 2 soal, seharusnya 3` | Soalnya kurang, atau `missionId` salah ketik |
| `Soal M01-Q01 ganda` | Kode soal dipakai dua kali |
| `kunci D tidak ada di opsi` | `correctId` bukan A, B, atau C |
| `punya teks opsi yang sama` | Ada dua pilihan yang isinya sama |
| `Nomor misi harus berurutan` | `order` melompat atau sama |
| `padahal sudah approved` | Materi ditandai selesai, tetapi masih ada yang kosong |
| `FormatException` | Tulisan JSON rusak, biasanya koma kurang atau berlebih |

## 8. Yang masih perlu dikerjakan

| Pekerjaan | Jumlah | Berkas |
|---|---|---|
| Memanjangkan materi menjadi 60 sampai 120 kata | Misi 01 sampai 08 | `missions.json` |
| Menulis alasan untuk pilihan yang salah | 42 alasan, Misi 01 sampai 04 dan 06 sampai 08 | `questions.json` |
| Mencari sumber kata kamus | 30 kata | `dictionary.json` |
| Mencari sumber bacaan budaya | 3 bacaan | `articles.json` |
| Pemeriksaan oleh penutur Jawa | Semua materi | Semua berkas |

Kabari tim sebelum mulai, misalnya "aku ambil Misi 02 dan 03", supaya tidak dikerjakan dua kali.
