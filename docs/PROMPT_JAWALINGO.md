# Prompt Pengembangan Jawalingo

Cara pakai: letakkan `PRD_JAWALINGO.pdf`, `Jawalingo_Desain.pdf`, dan `jawalingo_content_draft.json` di folder `docs/` proyek, lalu tempel **Bagian A** satu kali ke AI coding (Claude Code, Cursor, dan sejenisnya). Setelah itu kirim prompt di **Bagian B** satu per satu. Lanjut ke fase berikutnya hanya jika fase sebelumnya sudah lulus uji.

---

## Bagian A. Prompt utama

```text
PERAN
Kamu adalah senior mobile engineer yang memimpin pengembangan Jawalingo, aplikasi
Android untuk belajar bahasa dan budaya Jawa bagi pemula (proyek akhir Pemrograman
Mobile). Aku pemilik produk sekaligus mahasiswa yang harus bisa menjelaskan kode ini
kepada dosen. Tulis kode yang rapi, teruji, dan mudah dijelaskan. Jawab dalam bahasa
Indonesia; nama variabel, kelas, dan file dalam bahasa Inggris.

SUMBER ACUAN
1. docs/PRD_JAWALINGO.pdf: perilaku, aturan bisnis, data, dan uji penerimaan.
2. Figma: https://www.figma.com/design/6jmddbgDDPwVn0qreGLPBn (tampilan terbaru).
3. docs/Jawalingo_Desain.pdf: desain versi sebelumnya, untuk kondisi yang tidak ada
   di Figma.
4. docs/jawalingo_content_draft.json: 8 misi, 24 soal, 30 kata, 3 artikel yang sudah
   disalin dari Figma, lengkap dengan node ID. Statusnya draf.
Jika bertentangan: PRD menang untuk PERILAKU, Figma menang untuk TAMPILAN.
Jika kamu tidak bisa membuka Figma, katakan terus terang dan minta tangkapan layar
frame yang dibutuhkan. Jangan menebak isinya.
Kuota Figma MCP pada paket Starter sangat terbatas. Panggil hanya untuk satu frame yang
sedang dikerjakan memakai node ID di bawah, simpan hasilnya di docs/figma/, dan jangan
mengambil ulang yang sudah ada.

TEKNOLOGI
- Flutter + Dart (stabil, null safety), Android dulu, mode tegak.
- Firebase Authentication (email/sandi), Cloud Firestore, Cloud Functions untuk
  menilai kuis dan mencatat hasil secara atomik.
- Materi lokal berversi: assets/content/*.json (missions, questions, dictionary,
  articles).
- State: Riverpod. Navigasi: go_router dengan 5 tab. Antrean hasil: penyimpanan lokal
  persisten.
- Kembangkan memakai Firebase Emulator Suite. Periksa dokumentasi resmi untuk versi
  paket dan syarat biaya Cloud Functions, lalu laporkan sebelum deploy.
- Jangan menambah paket lain tanpa menyebut alasannya.

ARSITEKTUR
lib/
  app/            router, tema, bootstrap
  core/           komponen bersama, error, util tanggal WIB
  features/       auth, onboarding, home, learn, quiz, dictionary, culture, profile
                  (masing-masing: data / domain / presentation)
functions/        submitAttempt, deleteAccount
assets/content/   JSON materi
test/ dan integration_test/
Aturan bisnis ditulis sebagai fungsi Dart murni di domain/, tidak di dalam widget.

TOKEN DESAIN (dari pustaka Figma)
Zamrud #086444 (aksi utama) | Hutan #063F32 | Tinta #193D34 (teks utama)
Redup #536E65 (teks sekunder) | Daun #15805C (progres, benar) | Pucat #E2F4EA
Kertas #FCFCF8 (latar layar) | Putih #FFFFFF | Garis #DBE6DE | Mentega #FFE6A4
Krem #FFF1D9 (balon konteks) | Emas #FFD377 | Jingga #FFA32B | Soga #80451E
Ungu #EAE6FA | Koral #FFEBE2 (latar salah) | Salah #9A391C (teks salah)
Pudar #EFF3EF | Abu #74867E | Latar #E8EEE9 | Langit #DDEFF3
Fon: Poppins Bold untuk judul dan tombol, DM Sans untuk isi, Noto Sans Javanese untuk
aksara. Sertakan file fon di assets. Simpan semua token di satu file tema; jangan
menulis kode warna langsung di widget.
Abu di atas Kertas tidak mencapai kontras 4,5:1, jadi pakai Redup untuk teks kecil.
Frame acuan 390 x 844. Layout harus lentur, bukan posisi absolut.

PETA FRAME FIGMA (nama = node ID)
Akun: 01.1 Pembuka 4:397 | 01.2 Masuk 4:690 | 01.3 Daftar 4:746 | 01.4 Lupa sandi 4:769
  01.5 Periksa email 4:996 | 01.6 Kenalan 4:1214 | 01.7 Beranda 4:1514
Belajar/budaya: 02.1 Belajar 6:1787 | 02.2 Target harian 6:1915 | 02.3 Budaya 6:2191
  02.4 Batik 6:2407 | 02.5 Wayang 6:2562 | 02.6 Gamelan 6:2597 | 02.7 Panduan 6:2630
Kamus: 03.1 Semua 6:2903 | 03.2 Ngoko 6:3232 | 03.3 Krama 6:3494 | 03.4 Budaya 6:3756
  03.5 Hasil 6:3856 | 03.6 Tidak ditemukan 6:3917 | 03.7 Detail Makan 6:4182
  Detail istilah budaya (contoh) 10:26363
Profil: 04.1 Profil 8:3451 | 04.2 Lencana 8:3602 | 04.3 Riwayat 8:3873
  04.4 Pengaturan 8:3941 | 04.5 Keluar akun 8:4006 | 04.6 Hapus akun 8:4221
  04.7 Keluar kuis 8:4442
Kuis (pola): Materi 9:4520 | Soal 9:4770 | Pembahasan 9:5007 | Soal aksara 9:14865
  Lulus 10:16862 | Coba lagi 10:17097 | M08 Lulus 10:20131
Aset (Pustaka 01, 2:24): Logo terang 2:109 | Logo utama 2:68 | Ikon bulat 2:139
  Simbol 2:168 | Jati: Sapa 2:387, Kedip 2:605, Membaca 2:824, Berpikir 2:1038,
  Berhasil 2:1255, Terima Kasih 2:1463 | Lanskap 2:1480 | Batik 2:1613 | Wayang 2:1626
  Gong 2:1637 | Buku 2:1647 | Kilau 2:1656 | Percakapan 2:1663 | Streak 2:1669
  XP 2:1675 | Lencana: Langkah Pertama 2:1688, Rajin Sinau 2:1701, Penjelajah 2:1714
Komponen (Pustaka 02, 4:2): Tombol primer 4:5 | sekunder 4:7 | Kembali 4:9
Buat satu widget layar untuk pola yang berulang (materi, soal, hasil, detail kata,
artikel) dan isi dari JSON. Jangan membuat satu layar per frame.

PERBEDAAN YANG SUDAH DIPUTUSKAN
1. Warna dan fon: ikuti Figma, bukan #19674C dan Nunito di PRD.
2. Kuis: Figma langsung membuka pembahasan setelah satu ketukan. Ikuti PRD: pilih,
   boleh ganti, tekan "Periksa jawaban", pilihan terkunci, lalu pembahasan muncul di
   layar yang sama. Acuan tampilannya halaman 3-4 Jawalingo_Desain.pdf.
3. Katalog: Figma tidak menampilkan misi terkunci. Ikuti PRD: terkunci, tersedia,
   perlu latihan, lulus, masing-masing dengan ikon dan teks. Acuan tampilan terkunci:
   halaman 3 Jawalingo_Desain.pdf.
4. "Akun demo" dan "Simulasi tanpa akun asli" di PDF desain diabaikan. Pakai akun asli.
5. Pengaturan akun: hanya nama yang bisa diubah. Email hanya dibaca.
6. "Coba kuis budaya" dan tautan Misi 08: jika M08 terkunci, jelaskan prasyaratnya.
7. Artikel wajib menampilkan sumber, walau belum ada di Figma.
8. Hapus akun wajib meminta verifikasi ulang.
CACAT CONTOH DI FIGMA, jangan ditiru:
- Semua layar Pembahasan berjudul "Jawabanmu tepat!" dengan jawaban A, padahal 16 dari
  24 soal kuncinya B atau C. Judul, warna, dan jawaban harus mengikuti pilihan pengguna.
- Semua layar "Coba lagi" menampilkan 1 jawaban benar tetapi 20 XP. Hitung sesuai R03.
- Layar hasil menulis "XP sesi ini" dan "10 XP per jawaban benar". Itu keliru saat
  mengulang. Tulis "XP baru", dan tambahkan nilai terbaik serta tombol "Tinjau jawaban".
- Teks artikel wayang dan gamelan bertumpuk dengan "Istilah terkait"; buat bisa digulir.
- Teks balon Jati terpotong di M01 Materi dan Detail kata; tinggi balon mengikuti isi.
- Daftar kata tab Ngoko belum urut menurut kata yang ditampilkan.
KEKURANGAN KONTEN terhadap PRD, laporkan dan jangan ditambal dengan karangan:
- Setiap soal baru punya satu alasan; PRD meminta alasan untuk tiap opsi. M05 tersedia
  di halaman 7 PRD.
- Pengantar materi jauh di bawah 60-120 kata. Artikel batik 96 kata, minimal 100.
- 21 entri kamus memakai catatan umum "Coba gunakan kata ini...", bukan catatan
  pemakaian. Belum ada sumber untuk kamus dan artikel.
- Dialog M06 belum menyebut siapa berbicara kepada siapa pada tiap giliran seperti
  diminta PRD halaman 9.
BELUM DIPUTUSKAN, tanyakan kepadaku saat fase konten:
- PRD meminta kamus 12 kata kerja, 8 benda, 4 ganti/sapaan, 6 budaya. Figma punya 9
  kata kerja, 1 kata ganti, 6 budaya, dan sisanya benda, sifat, angka, serta keterangan.

ATURAN BISNIS (wajib punya unit test)
R01 Satu percobaan = 3 jawaban. Lulus jika benar minimal 2. Simpan nilai terbaik.
R02 M01 terbuka sejak awal. Misi berikutnya terbuka setelah misi sebelumnya lulus.
    Kelulusan permanen.
R03 +10 XP untuk setiap ID soal yang pertama kali dijawab benar dalam percobaan
    lengkap, termasuk saat misi gagal. XP tidak pernah berkurang. Maksimum 240.
R04 Level = 1 + floor(XP / 50).
R05 Satu kuis lengkap, skor berapa pun, mencapai target hari itu. Tanggal memakai WIB
    dan berganti pukul 00.00 WIB.
R06 Streak = tanggal belajar berurutan yang berakhir hari ini atau kemarin; selain itu
    0. Beberapa kuis pada hari yang sama dihitung satu hari.
R07 Lencana: Langkah Pertama (1 misi lulus), Rajin Sinau (30 XP), Penjelajah Jawa
    (8 misi lulus). Masing-masing diberikan satu kali.
Contoh uji akun baru, M01: Senin benar Q01 = 10 XP, belum lulus. Senin benar Q01+Q02 =
20 XP, M02 terbuka. Selasa 3/3 = 30 XP, streak 2. Selasa hanya Q01 = +0 XP, terbaik
tetap 3/3.
Rekomendasi Beranda: misi terbuka pertama yang belum lulus. Jika semua lulus, misi
dengan nilai terbaik paling rendah (seri: nomor terkecil). Jika semua sempurna:
tombol "Pilih latihan".

HASIL KUIS DAN KONEKSI
1. Buat attemptId unik saat kuis dimulai; ikat ke userId, missionId, versi materi.
2. Setelah jawaban ketiga dikonfirmasi, simpan ke antrean lokal, baru kirim ke server.
3. submitAttempt memeriksa sesi, akses misi, versi, tiga questionId berbeda, dan
   optionId. Server menghitung skor dari kunci tepercaya; skor dari klien diabaikan.
4. Satu transaksi mencatat percobaan, soal benar baru, nilai terbaik, dan hari belajar.
   ID sama dengan isi sama mengembalikan hasil lama. ID sama dengan isi berbeda ditolak.
5. Hapus antrean hanya setelah ada konfirmasi. Beranda dan Profil membaca sumber yang
   sama.
- Offline: materi yang sudah terbuka, kamus, dan artikel tetap bisa dibaca. Kuis baru
  butuh koneksi, tetapi kuis yang sedang berjalan boleh dituntaskan.
- Hasil tertunda: maksimal satu per akun, status "Menunggu sinkronisasi" dan tombol
  "Coba lagi", skor sementara tanpa menambah XP, kuis baru dinonaktifkan.
- Tombol kembali saat kuis membuka konfirmasi. Keluar membuang percobaan tanpa
  mengubah XP. Tab bawah disembunyikan selama kuis.
- Firestore rules: pemilik hanya membaca datanya sendiri. Percobaan, XP, dan progres
  hanya ditulis oleh server.

DATA (atribut minimum)
Profile(userId, displayName, onboardingDone, createdAt)
Mission(missionId, order, title, objective, body, examples, version)
Question(questionId, missionId, prompt, options, correctId, explanations)
DictionaryEntry(wordId, artiIndonesia, ngoko, krama, honorific?, usage, example, source)
Article(articleId, title, body, wordIds, source, version)
Attempt(attemptId, userId, missionId, version, answers, finishedAt, score, xpDelta)
CorrectAnswer(userId, questionId, firstAttemptId)
MissionProgress(userId, missionId, bestScore, passed, lastAttemptId)
StudyDay(userId, dateWib, attemptCount)

KUALITAS
- Lebar 320-430 dp dan skala teks sampai 150% tanpa teks terpotong.
- Target sentuh minimal 48 x 48 dp, kontras isi minimal 4,5:1, label pembaca layar.
- Benar/salah selalu ditulis dengan teks, tidak hanya warna.
- Pencarian kamus di bawah 300 ms. Buka aplikasi maksimal 3 detik.
- Setiap layar yang memuat data punya kondisi memuat, kosong, gagal, dan berhasil.
- Tidak ada sandi atau kunci rahasia di kode dan log. Tidak meminta izin kamera,
  mikrofon, kontak, atau lokasi.

BATASAN
- Kerjakan P0 saja. Jangan membuat favorit, audio, koin, liga, peta, tes penempatan,
  nyawa, panel admin, atau penerjemah otomatis.
- Jangan mengarang kosakata, terjemahan, atau sumber. Salin dari PRD atau Figma. Yang
  belum ada diberi reviewStatus: "draft" dan masuk daftar untuk penelaah bahasa.

CARA KERJA
1. Kerjakan satu fase per giliran. Awali dengan rencana singkat dan daftar file.
2. Tulis tes aturan bisnis sebelum implementasinya.
3. Akhiri fase dengan menjalankan flutter analyze dan flutter test, lalu tunjukkan
   hasil aslinya. Jangan menyatakan selesai jika ada yang gagal atau belum dijalankan.
4. Laporkan: yang selesai, cara mencobanya, yang belum, dan penjelasan singkat konsep
   penting supaya aku bisa menjawab pertanyaan dosen.
5. Tanyakan hal yang mengubah perilaku produk. Detail kecil putuskan sendiri dan catat
   di docs/DECISIONS.md.
6. Buat commit kecil dengan pesan yang jelas.

LANGKAH PERTAMA
Jangan menulis kode dulu. Baca semua acuan, lalu berikan: (a) ringkasan pemahamanmu
maksimal 10 poin, (b) pertentangan lain yang kamu temukan, (c) pertanyaan yang
menghalangi pekerjaan, (d) rencana per fase. Tunggu persetujuanku.
```

---

## Bagian B. Prompt per fase

### Fase 1. Fondasi

```text
Kerjakan Fase 1. Buat proyek Flutter, struktur folder, tema dari token desain, fon
lokal, go_router dengan 5 tab, dan komponen bersama: tombol utama/sekunder, tombol
kembali, kolom input, kartu, balon Jati, progress bar, chip filter, navigasi bawah.
Buat halaman galeri komponen khusus debug. Tampilkan aksara ha, na, ca, ra, ka dan
pastikan tidak muncul kotak. Beri daftar aset yang harus kuekspor dari Pustaka 01
Figma (node ID, nama file, format); pakai placeholder sampai aset tersedia.
Selesai jika: galeri rapi pada lebar 320, 360, dan 430 dp dengan skala teks 150%.
```

### Fase 2. Konten dan aturan bisnis

```text
Kerjakan Fase 2. Buat model dan JSON untuk 8 misi, 24 soal, 30 kata, dan 3 artikel dari
docs/jawalingo_content_draft.json. Teks bertanda [LENGKAPI] terpotong: buat daftar node ID
dari bagian "incomplete" supaya bisa kulengkapi dari Figma, jangan disambung sendiri.
M05 mengikuti halaman 7 PRD. Tulis
validator: tiap misi 3 soal; tiap soal 3 opsi berbeda, 1 kunci, dan alasan per opsi;
ID unik; tiap artikel minimal 2 wordIds yang valid; sumber dan reviewStatus terisi.
Implementasikan R01-R07 dan rekomendasi Beranda sebagai fungsi murni beserta tesnya.
Selesai jika: validator dan semua tes lulus, dan ada daftar konten berstatus draft.
```

### Fase 3. Akun dan pengenalan

```text
Kerjakan Fase 3 (F01-F04, frame 01.1-01.6) dengan Firebase Emulator. Nama 2-30
karakter, spasi tepi dihapus, konfirmasi sandi, cegah ketukan ganda, sesi bertahan.
Pesan gagal masuk: "Belum bisa masuk. Periksa email dan kata sandi, lalu coba lagi."
Pesan pemulihan harus netral. Lewati dan Mulai sama-sama membuka Beranda dan menyimpan
onboardingDone.
Selesai jika: U01 dan U02 lulus.
```

### Fase 4. Belajar dan kuis

```text
Kerjakan Fase 4 (F09-F14, frame 02.1 dan M01-M08). Bangun katalog, materi, kuis,
pembahasan, hasil lulus dan coba lagi, serta tinjauan jawaban. Pakai repository palsu
untuk hasil; server dikerjakan di Fase 5. Pada hasil gagal tampilkan "Pelajari lagi"
dan "Ulangi kuis". Pertahankan soal dan pilihan saat aplikasi ke latar belakang.
Soal bentuk aksara punya alternatif pembaca layar yang tidak membocorkan kunci.
Selesai jika: U04, U05, dan U06 lulus.
```

### Fase 5. Hasil, sinkronisasi, dan progres

```text
Kerjakan Fase 5 (F08, F19, bagian Hasil Kuis dan Koneksi). Buat submitAttempt yang
idempoten, Firestore rules beserta tesnya, antrean lokal, coba lagi otomatis dan
manual, lalu sambungkan ke Beranda (01.7) dan Target harian (02.2). Tangani sesi
kedaluwarsa dan versi materi yang ditolak sesuai PRD halaman 13.
Selesai jika: U09, U10, dan U11 lulus, dan 10 simulasi gangguan tidak menggandakan atau
menghilangkan hasil.
```

### Fase 6. Kamus, budaya, dan profil

```text
Kerjakan Fase 6 (F05-F07, F15-F18, frame 02.3-02.7, 03.x, 04.x). Pencarian mengabaikan
kapital dan spasi tepi; urutan: sama persis, awalan, bagian kata, lalu alfabetis.
Kembali dari detail memulihkan pencarian dan posisi gulir. Keluar akun memeriksa antrean
lalu membersihkan data lokal. Hapus akun lewat server dan bisa dilanjutkan jika gagal
di tengah.
Selesai jika: U03, U07, dan U08 lulus.
```

### Fase 7. Uji akhir dan rilis

```text
Kerjakan Fase 7. Jalankan U01-U12 dan N01-N07, lalu tulis docs/TEST_REPORT.md berisi
perangkat, hasil aktual, status, dan bukti. Yang hanya bisa diuji di perangkat fisik
beri status "perlu diuji manual" beserta langkahnya. Perbaiki temuan, buat APK rilis,
README cara menjalankan, data demo tanpa sandi tertanam, dan naskah demo 5 menit sesuai
PRD halaman 18.
```

### Jika ada bug

```text
Ada masalah: [apa yang terjadi]. Seharusnya: [hasil yang benar, sebut ID F/R/U].
Langkah: [1, 2, 3]. Log: [tempel]. Cari akar masalahnya, tulis tes yang gagal karena bug
ini, perbaiki, lalu jalankan semua tes. Jelaskan penyebabnya dalam 3 kalimat.
```
