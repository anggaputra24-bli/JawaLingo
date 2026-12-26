# Laporan uji Jawalingo 1.0.0

Tanggal uji: 25-26 Desember 2026. Acuan: PRD halaman 14 (N01-N07) dan 15 (U01-U12).

## Ringkasan

**Aplikasi belum siap dirilis sebagai versi final.** Semua alur fitur (U01-U11) lulus di emulator
Android. Yang masih menghambat:

1. **N07, konten:** belum ada sumber dan tinjauan penutur, dan 42 dari 117 opsi belum punya alasan.
2. **N01, waktu buka:** harus diukur di HP Android fisik. Di emulator hasilnya belum memenuhi target.
3. **N04, pembaca layar:** perlu dicoba dengan TalkBack di HP fisik.

| Status | Uji |
|---|---|
| Lulus | U01-U11, N02, N03, N05, N06 |
| Perlu diuji manual | N01, N04 (bagian TalkBack) |
| Gagal | N07, dan karena itu U12 |

## Lingkungan uji

| Hal | Isi |
|---|---|
| Aplikasi | 1.0.0 (kode versi 1) |
| Perangkat | Emulator Android `sdk_gphone64_x86_64`, Android 17 (API 37), 1080 x 2400 |
| Laptop | Windows 11, RAM 16 GB. Emulator dan server berjalan di laptop yang sama |
| Server | Firebase Emulator 15.40, proyek `demo-jawalingo` |
| HP fisik | Belum tersedia |

U01-U11 dijalankan sebagai uji otomatis pada build debug, karena uji integrasi Flutter tidak berjalan
di build rilis. N02 memakai mode profile, yang dikompilasi seperti rilis. N01, N03, N06, dan ulangan U07 memakai APK rilis.

## Skenario penerimaan

Bukti "Android" berarti lulus di emulator dengan server sungguhan. Bukti "widget" dan "server" adalah
tes otomatis tambahan untuk aturan yang sama.

| ID | Hasil aktual | Status | Bukti |
|---|---|---|---|
| U01 | Konfirmasi sandi yang salah ditolak di formulir. Satu profil dibuat, panduan tidak berulang, M01 terbuka. | Lulus | Android: `auth_test.dart` |
| U02 | Pesan sandi keliru bersifat umum. Tautan pemulihan diterima akun uji dan sandi baru bisa dipakai. | Lulus | Android: `auth_test.dart` |
| U03 | Data A tidak terlihat di B, pembatalan aman, B terhapus dan tidak bisa masuk lagi, A utuh. | Lulus | Android: `account_test.dart`; server: `delete.test.mjs` |
| U04 | M02 menyebut prasyarat M01. Setelah membaca M01: 0 XP dan 0 riwayat. | Lulus | Android: `learning_test.dart` |
| U05 | Hanya B yang tercatat, penjelasan menyebut tindakan diri sendiri, skor bertambah sekali. | Lulus | Android: `learning_test.dart` |
| U06 | XP 10, 20, 20. Terbaik 2/3, M02 tetap terbuka, tinjauan sesuai sesi. | Lulus | Android: `learning_test.dart`; server: `submit.test.mjs` |
| U07 | Entri Makan tampil, kata kunci pulih, "xyzxyz" memberi pilihan hapus. | Lulus | Android: `learning_test.dart`; [APK rilis](bukti/u07-kamus-apk-rilis.png) |
| U08 | Tiga artikel dan enam istilah terbuka, posisi baca pulih, lima aksara utuh di tiga lebar layar. | Lulus | Android: `learning_test.dart`; [tangkapan layar](bukti/n03-lebar-320-360-430-teks-150.png) |
| U09 | Rentetan 1, 1, 2, lalu 0. Target kosong lagi pada hari baru. | Lulus | Android: `progress_test.dart` |
| U10 | Berhenti di 390 XP, level 8, tiga lencana (PRD: 240 XP, level 5; kini ada 13 misi). Latihan ulang tetap memenuhi target. | Lulus | Android: `progress_test.dart` |
| U11 | Hasil tertunda pulih setelah dibuka ulang. Satu catatan, 20 XP, satu tanggal belajar. | Lulus | Android: `progress_test.dart`; server: `submit.test.mjs` |
| U12 | Protokol N01-N07 dijalankan pada APK rilis, tetapi materinya belum final. | Gagal | Tabel di bawah |

## Kualitas produk

| ID | Hasil aktual | Status |
|---|---|---|
| N01 | Lihat rincian di bawah. | Perlu diuji manual |
| N02 | Mode profile di emulator, tiga putaran: 30 dari 30 pencarian di bawah 300 ms, paling lambat 149 ms (`search_speed_test.dart`). Mode debug lebih lambat, 8 dari 10, tetapi tidak dipakai pengguna. Saat server lambat lebih dari 1 detik, tombol menulis "Menyimpan…" dan ketukan ganda hanya mengirim satu kali. | Lulus |
| N03 | Lebar 320, 360, dan 430 dp dengan teks 150%: tidak ada tata letak yang meluap di semua layar. | Lulus |
| N04 | Target sentuh 48 dp, label kontrol, dan kontras 4,5:1 diperiksa otomatis di semua layar. "Jawabanmu tepat!" dan "Belum tepat" selalu berupa teks. TalkBack belum dicoba. | Perlu diuji manual |
| N05 | 10 simulasi gangguan: tidak ada hasil ganda atau hilang. Diulang di Android lewat U11. | Lulus |
| N06 | Akun lain dan tamu ditolak membaca data. Sandi dan email tidak ada di log perangkat (46.378 baris) maupun di APK. Tidak ada izin kamera, mikrofon, kontak, atau lokasi. | Lulus |
| N07 | Setiap soal punya satu kunci. Sisanya belum terpenuhi; lihat rincian. | Gagal |

### N01: waktu buka

Diukur pada APK rilis di emulator. Angka ini **tidak menentukan kelulusan**, karena PRD meminta HP fisik.

| Kondisi | 10 percobaan (detik) | Maksimal 3 detik |
|---|---|---|
| Belum masuk, sampai layar pembuka | 1,9 · 1,6 · 1,5 · 1,2 · 1,3 · 1,7 · 1,6 · 1,7 · 1,6 · 1,5 | 10 dari 10 |
| Sudah masuk, sampai Beranda | 1,2 · 2,3 · 3,1 · 3,2 · 2,8 · 2,8 · 3,6 · tiga kali Beranda belum tampil saat rekaman berakhir | 4 dari 10 |

Pengukuran kedua memakai rekaman layar, yang ikut membebani emulator. Emulator, server, dan perekam
memakai satu laptop, jadi hasil di HP bisa berbeda.

### N07: konten

| Syarat | Keadaan |
|---|---|
| Satu kunci per soal | 39 dari 39 |
| Alasan untuk setiap opsi | 75 dari 117 |
| Sumber entri kamus | 0 dari 30 |
| Sumber artikel | 0 dari 3 |
| Sudah ditinjau penelaah | 0; semua masih "draft" |
| Teks lengkap | Pengantar M01 terpotong di desainnya |

Rincian per bagian ada di [KONTEN_DRAFT.md](KONTEN_DRAFT.md).

## Langkah uji manual di HP Android

Pasang `jawalingo-1.0.0-hotspot.apk` sesuai README, lalu catat merek HP, versi Android, dan hasilnya.

**N01, waktu buka**

1. Masuk sebagai `lengkap@demo.test`.
2. Tutup aplikasi lewat Setelan → Aplikasi → Jawalingo → Paksa berhenti.
3. Rekam layar, lalu ketuk ikon Jawalingo.
4. Hitung waktu dari ketukan sampai Beranda tampil. Ulangi 10 kali.
5. Lulus jika sedikitnya 9 percobaan maksimal 3 detik.

**N04, TalkBack**

1. Nyalakan Setelan → Aksesibilitas → TalkBack.
2. Selesaikan M01 hanya dengan usapan dan ketukan ganda.
3. Pastikan pilihan jawaban, "Jawabanmu tepat!", dan "Belum tepat" terbaca, serta urutannya dari atas
   ke bawah.
4. Buka soal M07. Aksara harus dibacakan sebagai ciri bentuk tanpa menyebut bunyinya.

**Tambahan di HP fisik**

1. Selesaikan M01 dengan mode pesawat dinyalakan sebelum jawaban ketiga, tutup aplikasi, matikan mode
   pesawat, lalu buka lagi. Hasil harus tercatat satu kali di Riwayat belajar.
2. Pastikan kelima aksara tampil utuh.

## Temuan dan perbaikan

| Temuan | Perbaikan | Uji ulang |
|---|---|---|
| Tanda kerja `[LENGKAPI]` terlihat pengguna di materi M01 | Hanya kalimat yang utuh yang tampil | `content_test.dart` |
| APK rilis tidak diizinkan menghubungi server lokal lewat HTTP | Diizinkan khusus selama memakai Firebase Emulator | Masuk dan belajar di APK rilis |
| Sesi dan hasil tertunda ikut cadangan otomatis Android | Cadangan dimatikan | Diperiksa di perangkat |
| Tombol "Mulai" berkedip sebelum Beranda terbuka | Diganti indikator muat | Dilihat di APK rilis |
| Layar buka berkedip hitam di mode gelap | Warnanya disamakan dengan latar aplikasi | Dilihat di APK rilis |
| Ikon aplikasi berupa kotak di dalam lingkaran putih | Ikon menyesuaikan bentuk perangkat | Dilihat di APK rilis |
| Tab Belajar gagal terbuka saat misi lebih dari 8 | Misi tanpa ikon khusus memakai ikon umum | Tes otomatis; dilihat di APK rilis |
| Ekor angka Jawa 2, 3, dan 5 menimpa tulisan di bawahnya | Kotak angka ditinggikan | Dilihat di APK rilis |
| Kuis gagal dinilai setelah server dinyalakan di laptop yang sibuk, karena fungsi tidak selesai dimuat dalam 10 detik | Batas muat fungsi dinaikkan menjadi 90 detik (`tool/emulators.ps1`) | Kuis Misi 13 di APK rilis |
| APK rilis gagal dibangun karena plugin tes ikut terdaftar. Daftar plugin ditulis ulang di tengah build, kemungkinan oleh ekstensi Flutter di VS Code | Tutup VS Code saat membangun APK, atau bangun dari salinan proyek | APK dari salinan proyek berhasil dibangun |
| U03 dan U07 gagal pada percobaan pertama | Kesalahan pada skrip uji, bukan aplikasi: kolom diisi ulang sebelum papan ketik siap | Lulus setelah skripnya dibetulkan |

## Penanggung jawab tindak lanjut

Nama anggota tim belum ditentukan.

| Pekerjaan | Peran menurut PRD | Nama |
|---|---|---|
| Sumber, alasan opsi, teks M01, dan penelaah | Tim konten | |
| Uji manual N01 dan N04 di HP | Data dan pengujian | |
| Pindah ke proyek Firebase asli | Data dan pengujian | |
