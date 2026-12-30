# Panduan bergabung mengerjakan Jawalingo

Panduan ini untuk anggota tim yang baru bergabung, dari laptop kosong sampai perubahan pertamamu masuk
ke proyek. Kerjakan bagian 1 sampai 4 sekali saja. Setelah itu, yang dipakai sehari-hari hanya
[bagian 5](#5-alur-kerja-sehari-hari).

Perintah di sini untuk Windows.

**Isi**

1. [Mendapat akses](#1-mendapat-akses)
2. [Memasang alat](#2-memasang-alat)
3. [Mengunduh dan menyiapkan proyek](#3-mengunduh-dan-menyiapkan-proyek)
4. [Menjalankan aplikasi pertama kali](#4-menjalankan-aplikasi-pertama-kali)
5. [Alur kerja sehari-hari](#5-alur-kerja-sehari-hari)
6. [Memeriksa dan menggabungkan pekerjaan teman](#6-memeriksa-dan-menggabungkan-pekerjaan-teman)
7. [Mengatasi konflik](#7-mengatasi-konflik)
8. [Mengenal isi proyek](#8-mengenal-isi-proyek)
9. [Mengubah materi](#9-mengubah-materi)
10. [Aturan bersama](#10-aturan-bersama)
11. [Kalau bermasalah](#11-kalau-bermasalah)
12. [Pekerjaan yang masih terbuka](#12-pekerjaan-yang-masih-terbuka)

## 1. Mendapat akses

**Pemilik repo**

1. Buka https://github.com/anggaputra24-bli/JawaLingo.
2. Pilih **Settings → Collaborators → Add people**.
3. Masukkan username GitHub anggota baru, lalu kirim undangannya.

**Anggota baru**

1. Buat akun di https://github.com kalau belum punya, lalu kirim username-nya ke pemilik repo.
2. Terima undangan lewat email atau notifikasi GitHub. Sebelum diterima, kamu bisa mengunduh proyek,
   tetapi belum bisa mengunggah perubahan.

## 2. Memasang alat

| Alat | Versi | Kegunaan | Unduh |
|---|---|---|---|
| Git | terbaru | Mencatat dan berbagi perubahan | https://git-scm.com |
| Flutter | 3.50 | Membuat aplikasinya | https://docs.flutter.dev/get-started |
| Android Studio | terbaru | Android SDK dan emulator HP | https://developer.android.com/studio |
| Node.js | 24 | Menjalankan server | https://nodejs.org |
| JDK | 21 | Dibutuhkan server basis data | https://adoptium.net |
| VS Code | terbaru | Menulis kode; pasang juga ekstensi **Flutter** | https://code.visualstudio.com |

Catat folder tempat JDK dipasang, misalnya `C:\Program Files\Eclipse Adoptium\jdk-21...`. Folder ini
dipakai setiap kali menyalakan server.

Buka terminal baru, lalu pastikan semuanya terpasang:

```
git --version
flutter --version
node --version
flutter doctor
```

Di hasil `flutter doctor`, bagian **Flutter** dan **Android toolchain** harus bertanda centang. Kalau
diminta menyetujui lisensi Android, jalankan `flutter doctor --android-licenses` dan jawab `y`.

Terakhir, kenalkan dirimu ke Git. Pakai email yang terdaftar di akun GitHub-mu:

```
git config --global user.name "Nama Kamu"
git config --global user.email "email-github-kamu"
```

Repo ini publik dan email itu terlihat di setiap commit. Kalau tidak ingin email aslimu terlihat, pakai
alamat `noreply` dari GitHub di **Settings → Emails → Keep my email addresses private**.

## 3. Mengunduh dan menyiapkan proyek

Pilih folder yang pendek dan tidak disinkronkan OneDrive, misalnya `D:\`. Lalu jalankan satu per satu:

```
git clone https://github.com/anggaputra24-bli/JawaLingo.git
cd JawaLingo
npm install
npm install --prefix functions
flutter pub get
```

| Perintah | Yang dilakukan |
|---|---|
| `git clone` | Mengunduh proyek beserta riwayatnya |
| `npm install` | Memasang alat server |
| `npm install --prefix functions` | Memasang paket untuk kode server |
| `flutter pub get` | Memasang paket aplikasi |

Buka foldernya di VS Code dengan `code .`, lalu pastikan proyeknya sehat:

```
flutter analyze
flutter test
```

Hasil yang benar: `No issues found!` dan `All tests passed!`. Kalau di sini sudah gagal, bereskan dulu
sebelum mengubah apa pun.

## 4. Menjalankan aplikasi pertama kali

Aplikasi ini butuh server yang berjalan di laptop. Siapkan dua terminal di folder proyek.

**Terminal 1, server.** Ganti foldernya dengan folder JDK-mu:

```
.\tool\emulators.ps1 -Jdk "C:\Program Files\Eclipse Adoptium\jdk-21..."
```

Tunggu sampai muncul **All emulators ready**. Saat pertama kali, server mengunduh berkas tambahan, jadi
butuh internet. Kalau Windows Firewall bertanya, izinkan.

**Terminal 2, aplikasi.** Nyalakan emulator HP dari Android Studio (**Device Manager → tombol putar**),
lalu:

```
flutter run
```

Pertama kali bisa memakan waktu lama. Selama `flutter run` berjalan, tekan `r` di terminalnya untuk
memuat perubahan kode, `R` untuk memulai ulang aplikasi, dan `q` untuk berhenti.

**Akun untuk mencoba.** Buat akun baru di aplikasi, atau jalankan ini di terminal ketiga selagi server
menyala:

```
npm run demo
```

Kamu akan diminta menentukan sandinya. Setelah itu tersedia `baru@demo.test`, `m05@demo.test`, dan
`lengkap@demo.test`.

**Data di laptopmu terpisah.** Akun dan progres tersimpan di laptop masing-masing dan tidak ikut ke
GitHub. Jangan memakai sandi asli, karena ini server percobaan.

**Mematikan server:** tekan Ctrl+C di terminal 1 dan tunggu sampai selesai. Kalau terminalnya langsung
ditutup, data terbaru tidak tersimpan.

Cara membuka di HP Android dan iPhone ada di [CARA_MENJALANKAN.md](CARA_MENJALANKAN.md).

## 5. Alur kerja sehari-hari

Semua orang bekerja di **branch** sendiri, yaitu salinan kerja yang terpisah. Branch `main` berisi versi
yang selalu bisa dijalankan, jadi jangan mengubahnya langsung.

```
main ──────●───────────────●──────  selalu bisa dijalankan
            \             /
             ●───●───●───●          branch kamu, lalu pull request
```

### Langkah 1. Ambil versi terbaru

Lakukan setiap kali memulai tugas baru:

```
git switch main
git pull
flutter pub get
```

Kalau `package.json` ikut berubah, jalankan juga `npm install`.

### Langkah 2. Buat branch

Satu branch untuk satu tugas. Namanya huruf kecil dan menjelaskan isinya:

```
git switch -c konten/alasan-misi-01
```

| Awalan | Untuk | Contoh |
|---|---|---|
| `fitur/` | Hal baru | `fitur/kosakata-favorit` |
| `perbaikan/` | Membetulkan yang salah | `perbaikan/tombol-tertutup` |
| `konten/` | Materi, sumber, alasan jawaban | `konten/sumber-kamus` |
| `dokumen/` | Panduan dan laporan | `dokumen/uji-hp` |

### Langkah 3. Kerjakan, lalu periksa

```
dart format lib test
flutter analyze
flutter test
```

Kalau ada yang gagal, betulkan sebelum lanjut. Kalau mengubah server atau aturan basis data, nyalakan
server lalu jalankan juga:

```
npm run test:functions
npm run test:rules
```

### Langkah 4. Simpan sebagai commit

Lihat dulu apa saja yang berubah, supaya tidak ada berkas yang ikut tanpa sengaja:

```
git status
git diff
```

Lalu simpan:

```
git add lib/features/quiz
git commit -m "fix: tombol periksa tidak lagi tertutup papan ketik"
```

Ganti `lib/features/quiz` dengan berkas atau folder yang kamu ubah. Buat commit kecil dan sering. Pesannya
diawali jenis perubahan, lalu ditulis dalam bahasa Indonesia:

| Awalan | Untuk |
|---|---|
| `feat:` | Fitur baru |
| `fix:` | Perbaikan kesalahan |
| `content:` | Materi |
| `test:` | Tes |
| `docs:` | Dokumen |
| `perf:` | Membuat lebih cepat |

### Langkah 5. Unggah

```
git push -u origin konten/alasan-misi-01
```

Saat pertama kali, jendela masuk GitHub akan terbuka di browser. Untuk unggahan berikutnya di branch yang
sama, cukup `git push`.

### Langkah 6. Buat pull request

Pull request adalah permintaan supaya branch-mu digabungkan ke `main`.

1. Buka repo di GitHub, lalu klik **Compare & pull request**.
2. Isi judul dan jelaskan tiga hal: apa yang berubah, cara mencobanya, dan apa yang belum selesai.
   Sertakan tangkapan layar kalau tampilannya berubah.
3. Klik **Create pull request**, lalu kabari temanmu untuk memeriksanya.

Kalau diminta memperbaiki sesuatu, ubah di branch yang sama, lalu commit dan `git push` lagi. Pull request
akan diperbarui otomatis.

### Langkah 7. Setelah digabungkan

```
git switch main
git pull
git branch -d konten/alasan-misi-01
```

## 6. Memeriksa dan menggabungkan pekerjaan teman

1. Buka pull request-nya, lalu baca tab **Files changed**.
2. Coba di laptopmu:
   ```
   git fetch
   git switch nama-branch-teman
   flutter pub get
   flutter test
   flutter run
   ```
3. Kalau ada yang perlu dibetulkan, klik baris kodenya di GitHub dan tulis komentar.
4. Kalau sudah baik, klik **Review changes → Approve**, lalu **Merge pull request**.

Yang perlu diperhatikan:

- Apakah tesnya lulus dan fiturnya benar-benar jalan?
- Apakah ada berkas yang seharusnya tidak ikut?
- Untuk materi: apakah sumbernya jelas dan bukan karangan?

## 7. Mengatasi konflik

Konflik terjadi kalau dua orang mengubah baris yang sama. Ini wajar dan tidak merusak apa pun.

1. Pastikan perubahanmu sudah di-commit, lalu bawa versi terbaru `main` ke branch-mu:
   ```
   git fetch
   git merge origin/main
   ```
2. Buka berkas yang ditandai konflik di VS Code. Bentuknya seperti ini:
   ```
   <<<<<<< HEAD
   versi kamu
   =======
   versi di main
   >>>>>>> origin/main
   ```
3. Pilih **Accept Current**, **Accept Incoming**, atau gabungkan sendiri. Pastikan ketiga baris tandanya
   hilang. Kalau ragu, tanyakan ke teman yang menulisnya.
4. Jalankan `flutter test`, lalu simpan:
   ```
   git add .
   git commit
   git push
   ```

Kalau bingung di tengah jalan, `git merge --abort` mengembalikan keadaan sebelum penggabungan.

**Supaya jarang konflik:** bagi tugas per folder, buat branch yang umurnya pendek, dan kabari teman
sebelum mengubah berkas yang dipakai banyak halaman seperti `lib/app/theme.dart`, `lib/app/router.dart`,
dan isi `lib/core/widgets/`.

## 8. Mengenal isi proyek

| Folder | Isinya |
|---|---|
| `lib/app/` | Tema warna, daftar halaman, navigasi bawah |
| `lib/core/` | Komponen bersama: tombol, kartu, gambar, animasi, aksara |
| `lib/features/` | Fitur, satu folder per bagian |
| `assets/content/` | Semua materi: misi, soal, kamus, dan bacaan |
| `functions/` | Kode server: menilai kuis dan menghapus akun |
| `firebase/` | Aturan akses basis data dan tes server |
| `test/` | Tes otomatis tanpa HP |
| `integration_test/` | Tes di emulator Android |
| `tool/` | Skrip bantu |
| `docs/` | Kebutuhan produk, desain, keputusan, laporan uji |

Fitur di `lib/features/`:

| Folder | Bagian aplikasi |
|---|---|
| `auth` | Masuk, daftar, lupa sandi |
| `onboarding` | Perkenalan dan panduan belajar |
| `home` | Beranda dan target harian |
| `learn` | Daftar misi dan materi |
| `quiz` | Kuis, hasil, dan pengiriman nilai |
| `dictionary` | Kamus |
| `culture` | Bacaan budaya, aksara, dan angka Jawa |
| `profile` | Profil, lencana, riwayat, pengaturan |

Di dalam tiap fitur, kode dipisah menjadi `presentation` (tampilan), `domain` (aturan), dan `data`
(sambungan ke server). Tidak semua fitur punya ketiganya.

**Perjalanan nilai kuis:** aplikasi mengirim jawaban, server menilainya sendiri, lalu server menyimpan XP.
Aplikasi tidak pernah menulis XP langsung, supaya nilainya tidak bisa dicurangi.

Sebelum mengubah sesuatu yang terlihat aneh, baca [docs/DECISIONS.md](docs/DECISIONS.md). Mungkin itu
sengaja, dan alasannya tertulis di sana.

## 9. Mengubah materi

Materi ada di `assets/content/` dalam format JSON. Ini bisa dikerjakan tanpa menulis kode Dart.

Penjelasan lengkap tentang kuis, daftar soal, dan cara menambah misi ada di
[docs/KUIS_DAN_MATERI.md](docs/KUIS_DAN_MATERI.md).

**Menambah alasan jawaban** di `questions.json`. Alasan ditulis per pilihan:

```json
"correctId": "B",
"explanations": {
  "A": "Dalu berarti malam, sedangkan situasinya pagi.",
  "B": "Enjing berarti pagi. Sonten berarti sore dan dalu berarti malam.",
  "C": "Sonten berarti sore, sedangkan situasinya pagi."
}
```

**Menambah sumber** di `dictionary.json` atau `articles.json`:

```json
"source": "Judul rujukan, penulis atau lembaga, tahun, halaman"
```

Setelah mengubah materi:

1. Jalankan `dart run tool/content_report.dart`. Perintah ini memeriksa materi dan memperbarui
   [docs/KONTEN_DRAFT.md](docs/KONTEN_DRAFT.md), yaitu daftar yang masih kurang. Jangan mengubah berkas itu
   dengan tangan.
2. Jalankan `flutter test`.
3. Kalau mengubah soal atau kunci jawaban, matikan lalu nyalakan lagi server. Kunci di server dibuat saat
   server dinyalakan.

**Aturan materi**

- Jangan mengarang kosakata, terjemahan, tulisan aksara, atau sumber. Kalau belum tahu, biarkan kosong.
- `reviewStatus` tetap `"draft"` sampai materinya benar-benar diperiksa penutur Jawa. Baru setelah itu
  diganti menjadi `"approved"`.

## 10. Aturan bersama

**Jangan pernah diunggah**

| Berkas | Alasannya |
|---|---|
| `android/key.properties`, `*.jks` | Kunci dan sandi APK |
| `.emulator-data/` | Data akun |
| `rilis/`, `build/`, `node_modules/` | Hasil build dan unduhan |

Semuanya sudah diabaikan lewat `.gitignore`. Jangan memakai `git add -f` untuk memaksanya. Kalau rahasia
telanjur terunggah, segera kabari pemilik repo. Menghapus berkasnya saja tidak cukup, karena isinya masih
ada di riwayat.

**Kode**

- Nama di kode memakai bahasa Inggris. Teks di layar dan komentar memakai bahasa Indonesia.
- Warna diambil dari `lib/app/theme.dart`, jangan menulis kode warna di halaman.
- Pakai komponen yang sudah ada di `lib/core/widgets/`, misalnya `AppButton`, `AppCard`, dan `AppSvg` untuk
  gambar.
- Jangan menambah paket baru tanpa membicarakannya dulu.
- Fitur baru atau perbaikan disertai tes.
- Kalau mengambil keputusan yang tidak jelas dari kodenya, tambahkan satu baris di `docs/DECISIONS.md`.

**Tampilan**

- Tetap rapi di layar selebar 320 sampai 430 dp dengan teks 150%.
- Tombol dan area sentuh minimal 48 dp.
- Benar dan salah selalu ditulis dengan teks, bukan hanya warna.
- Animasi berhenti kalau pengguna mematikan animasi di HP.
- Kalau PRD dan Figma berbeda, PRD menentukan cara kerja dan Figma menentukan tampilan.

**Membangun APK**

- APK resmi dibangun oleh pemegang kunci. Tanpa kunci itu, APK-mu memakai kunci percobaan. APK itu tetap
  bisa dipasang, tetapi Jawalingo versi resmi di HP itu harus dihapus dulu.
- Jangan menjalankan tes saat APK sedang dibangun.

## 11. Kalau bermasalah

| Masalah | Penyebab dan jalan keluarnya |
|---|---|
| `running scripts is disabled on this system` | Jalankan sekali: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, lalu jawab `Y` |
| `JDK tidak ditemukan` | Folder setelah `-Jdk` salah. Pilih folder yang di dalamnya ada `bin\java.exe` |
| `port taken` atau `address already in use` | Server lama masih menyala. Tekan Ctrl+C di terminalnya |
| `flutter` atau `node` tidak dikenali | Tutup semua terminal dan VS Code, lalu buka lagi. Kalau tetap, alatnya belum masuk PATH |
| `flutter run` tidak menemukan HP | Nyalakan emulatornya dulu, lalu cek dengan `flutter devices` |
| Aplikasi terbuka tetapi tidak bisa masuk | Server belum menyala. Akun dari laptop teman juga tidak ada di laptopmu |
| `Permission denied` atau `403` saat `git push` | Undangan belum diterima, atau Git masuk dengan akun lain |
| `rejected` atau `fetch first` saat `git push` | Ada perubahan baru di GitHub. Jalankan `git pull`, lalu `git push` lagi |
| Telanjur mengubah di `main`, belum di-commit | `git switch -c nama-branch`. Perubahannya ikut pindah |
| Laptop sangat lambat saat membangun | Tutup emulator dan aplikasi berat lain. RAM 16 GB bisa penuh |
| Build APK gagal: `integration_test does not exist` | Unduh salinan proyek di folder lain dengan `git clone`, lalu bangun dari sana tanpa membukanya di VS Code |

Kalau tetap macet, kirim ke teman: perintah yang dijalankan, pesan error lengkapnya, dan apa yang terakhir
kamu ubah.

## 12. Pekerjaan yang masih terbuka

Cocok untuk memulai, karena jarang bentrok dengan perubahan kode:

| Pekerjaan | Di mana | Perlu menulis kode? |
|---|---|---|
| 42 alasan jawaban untuk Misi 1 sampai 8 | `questions.json` | Tidak |
| Sumber untuk 30 kata kamus | `dictionary.json` | Tidak |
| Sumber untuk 3 bacaan budaya | `articles.json` | Tidak |
| Melengkapi materi Misi 1 sampai 8 yang masih terlalu pendek atau terpotong | `missions.json` | Tidak |
| Mencari penutur Jawa untuk meninjau materi | | Tidak |
| Mengukur waktu buka dan mencoba TalkBack di HP Android | [docs/TEST_REPORT.md](docs/TEST_REPORT.md) | Tidak |

Rincian materi yang kurang ada di [docs/KONTEN_DRAFT.md](docs/KONTEN_DRAFT.md). Sebelum mulai, kabari tim
bagian mana yang kamu ambil supaya tidak dikerjakan dua kali.
