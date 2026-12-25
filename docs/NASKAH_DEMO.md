# Naskah demo 5 menit

Mengikuti urutan demo di PRD halaman 18.

## Persiapan (15 menit sebelum tampil)

1. Nyalakan server: `.\tool\emulators.ps1 -Jdk "<folder JDK>"`. Biarkan terminalnya terbuka.
2. Keluar dari akun di HP, jalankan `npm run demo`, lalu ketik sandi pilihanmu. Ulangi langkah ini
   setelah setiap latihan supaya semua akun kembali ke kondisi awal.
3. Pasang APK (lihat README, bagian "Memasang APK").
4. Masuk sebagai `baru@demo.test`, lalu tutup aplikasinya.
5. Matikan notifikasi HP, penuhi baterai, dan siapkan rekaman layar sebagai cadangan.

| Akun | Kondisi | Dipakai untuk |
|---|---|---|
| `baru@demo.test` (Raka) | Baru, 0 XP | M01, target harian, membuka M02 |
| `m05@demo.test` (Sari) | M01-M04 lulus, 110 XP | M05 |
| `lengkap@demo.test` (Bima) | Semua misi terbuka, 330 XP | Kamus, budaya, aksara, riwayat |

## Urutan tampil

### 0:00-0:45 · Masalah dan akun baru

**Layar:** buka aplikasi, Beranda Raka, lalu tab Belajar.

> "Di bahasa Jawa, arti kata saja tidak cukup. Kita juga harus memilih ragam: kepada teman berbeda
> dengan kepada dosen. Jawalingo melatih pilihan itu lewat situasi. Ini akun baru, belum punya XP.
> Misi 02 masih terkunci karena Misi 01 harus lulus dulu, minimal dua dari tiga jawaban benar."

### 0:45-2:15 · Misi 01

**Layar:** Salam dan sapaan → Mulai kuis.

| Soal | Pilih | Yang ditunjukkan |
|---|---|---|
| 1 | B, Sugeng enjing | "Jawabanmu tepat!" dan alasannya |
| 2 | A, Matur nuwun | Benar lagi |
| 3 | A, Sugeng dalu (sengaja salah) | "Belum tepat. Jawabannya C." |

Tekan **Lihat hasil**.

> "Dua dari tiga benar, jadi lulus dan dapat 20 XP. XP hanya untuk soal yang baru pertama kali benar,
> jadi mengulang kuis tidak bisa menambang XP. Nilainya dihitung server, bukan HP."

Tekan **Lanjut ke misi 02** untuk menunjukkan misinya sudah terbuka, lalu kembali ke Beranda dan
tunjukkan target harian 1/1.

### 2:15-3:30 · Misi 05: teman, dosen, dan Bapak

**Layar:** Profil → Pengaturan akun → Keluar dari akun → Keluar. Masuk sebagai `m05@demo.test`.
Belajar → Unggah-ungguh basa → Mulai kuis.

| Soal | Pilih | Yang dibandingkan |
|---|---|---|
| 1 | A, *Aku wis mangan* | Jawaban ngoko untuk teman |
| 2 | B, *Kula sampun nedha* | Jawaban krama untuk dosen: *nedha* karena yang makan diri sendiri |
| 3 | C, *Bapak sampun dhahar?* | *Dhahar* karena yang makan Bapak |

> "Lawan bicara menentukan ragamnya, tetapi pelaku tindakan menentukan katanya. Untuk diri sendiri kita
> tidak memakai kata penghormatan, sedangkan untuk Bapak kita pakai."

### 3:30-4:20 · Kamus, budaya, dan aksara

**Layar:** keluar, masuk sebagai `lengkap@demo.test`.

1. Kamus → ketik `nedha` → Makan. Tunjukkan ngoko, krama, dan bentuk penghormatannya.
2. Budaya → Batik tulis → ketuk istilah **Canting** → Kembali ke bacaan (posisi bacanya tetap).
3. Budaya → Kenali 20 aksara Jawa → ketuk satu huruf, lalu kembali → Kenali angka Jawa.
4. Belajar → Misi 13. Tunjukkan kuis aksara.

> "Pencarian menemukan kata lewat bahasa Indonesia, ngoko, maupun krama. Font aksara ikut di dalam
> aplikasi, jadi tampil di semua HP."

### 4:20-5:00 · Progres tersimpan

**Layar:** Profil → Riwayat belajar. Buka satu riwayat untuk meninjau jawaban, lalu tab Belajar untuk
nilai terbaik tiap misi. Tutup aplikasi dari daftar aplikasi terakhir, lalu buka lagi.

> "Tidak perlu masuk ulang dan progresnya utuh. Kalau koneksi putus saat kuis selesai, hasilnya
> disimpan di HP dan dikirim ulang dengan ID yang sama, jadi tidak pernah tercatat dua kali. Terima kasih."

## Jika ada masalah

| Masalah | Tindakan |
|---|---|
| "Kuis baru butuh koneksi" | Periksa terminal server dan sambungan HP ke hotspot laptop, lalu tekan Coba lagi. |
| Misi 01 sudah lulus di akun Raka | `npm run demo`, lalu masuk ulang. |
| Berganti akun memakan waktu | Pakai dua HP, atau lanjutkan dari rekaman layar. |

## Pertanyaan yang mungkin muncul

- **Mengapa XP dihitung di server?** Aplikasi di HP bisa diubah orang. Aturan basis data menolak semua
  tulisan XP dari HP; hanya fungsi `submitAttempt` yang boleh menulis.
- **Bagaimana mencegah hasil ganda?** Tiap percobaan punya ID acak. Server memeriksa ID itu di dalam
  satu transaksi; jika sudah ada, ia mengembalikan hasil lama tanpa menambah XP.
- **Apakah materinya sudah benar?** Masih draf. Sumber, alasan tiap opsi, dan tinjauan penutur belum
  lengkap; daftarnya di `docs/KONTEN_DRAFT.md`.
- **Apakah servernya daring?** Belum. Rilis kelas memakai Firebase Emulator di laptop. Aturan basis data
  dan fungsinya sama saat dipindahkan ke proyek Firebase asli.
