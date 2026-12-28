# Jawalingo

Aplikasi Android untuk belajar bahasa dan budaya Jawa bagi pemula: 13 misi berisi 39 soal, 30 kata
kamus, dan 3 bacaan budaya. Dibuat dengan Flutter dan Firebase.

Versi 1.0.0 masih memakai Firebase Emulator di laptop, jadi laptopnya harus menyala saat aplikasi
dipakai. Isi materinya masih draf; lihat `docs/KONTEN_DRAFT.md`.

Panduan singkat sehari-hari ada di [CARA_MENJALANKAN.md](CARA_MENJALANKAN.md). Anggota tim baru mulai dari
[CONTRIBUTING.md](CONTRIBUTING.md).

## Yang dibutuhkan

- Flutter 3.50 dan Android SDK
- Node 24
- JDK 21 atau lebih baru

## 1. Menyalakan server

Sekali saja di awal:

```
npm install
npm install --prefix functions
```

Setiap kali dipakai, dan biarkan terminalnya terbuka:

```
.\tool\emulators.ps1 -Jdk "<folder JDK>"
```

Hentikan dengan Ctrl+C supaya data tersimpan di `.emulator-data` dan dimuat lagi berikutnya. Isi basis
data bisa dilihat di http://localhost:4000.

## 2. Membuat akun demo

```
npm run demo
```

Skrip ini menanyakan kata sandi, lalu membuat tiga akun. Sandinya tidak disimpan di berkas mana pun.
Menjalankannya lagi mengembalikan ketiga akun ke kondisi awal tanpa menyentuh akun lain.

| Akun | Kondisi |
|---|---|
| `baru@demo.test` | Akun baru, 0 XP |
| `m05@demo.test` | M01-M04 lulus |
| `lengkap@demo.test` | Semua misi terbuka |

Urutan tampilnya ada di `docs/NASKAH_DEMO.md`.

## 3. Menjalankan aplikasi

Di emulator Android:

```
flutter pub get
flutter run
```

### Memasang APK

Alamat server ditanam saat APK dibangun, jadi pilih sesuai tempat memasangnya.

| Dipasang di | Perintah |
|---|---|
| Emulator Android | `flutter build apk --release` |
| HP, lewat hotspot laptop | `flutter build apk --release --dart-define=EMULATOR_HOST=192.168.137.1` |
| HP, lewat Wi-Fi yang sama | `flutter build apk --release --dart-define=EMULATOR_HOST=<IPv4 laptop>` |

Hasilnya `build/app/outputs/flutter-apk/app-release.apk`. Hotspot Windows selalu memakai alamat
192.168.137.1, jadi APK-nya tidak perlu dibangun ulang saat berpindah tempat.

Di HP:

1. Nyalakan Mobile hotspot di laptop, lalu sambungkan HP ke hotspot itu.
2. Buka `http://192.168.137.1:9099` di browser HP. Jika muncul tulisan `"ready": true`, server
   terjangkau. Jika tidak, izinkan Node.js dan Java di Windows Firewall.
3. Kirim APK ke HP, buka, dan izinkan pemasangan dari sumber itu.

### Kunci tanda tangan

APK rilis ditandatangani dengan `android/jawalingo-release.jks`, yang sandinya ada di
`android/key.properties`. Keduanya sengaja tidak masuk git. **Cadangkan keduanya**: tanpa kunci yang
sama, versi baru tidak bisa dipasang di atas versi lama. Jika berkasnya tidak ada, APK memakai kunci
debug dan tetap bisa dicoba.

### Pratinjau di iPhone

Versi web hanya untuk melihat tampilan; target aplikasinya tetap Android. Laptop dan iPhone harus di
Wi-Fi yang sama.

```
npm run web
```

Setelah selesai dibangun, terminal menulis alamat untuk dibuka di Safari. Biarkan terminalnya
terbuka. `flutter run` juga bisa, tetapi mengirim sekitar 18 MB tanpa kompresi; ini sekitar 4 MB.

## Memeriksa

```
flutter analyze
flutter test
npm run test:rules                  # aturan Firestore; butuh server
npm run test:functions              # penilaian dan hapus akun; butuh server
dart run tool/content_report.dart   # memeriksa materi, memperbarui docs/KONTEN_DRAFT.md
```

Uji di emulator Android, satu berkas setiap kali; butuh server:

```
flutter test integration_test/auth_test.dart        # U01, U02
flutter test integration_test/account_test.dart     # U03
flutter test integration_test/learning_test.dart    # U04-U08
flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/search_speed_test.dart    # N02
flutter test integration_test/progress_test.dart    # U09-U11
```

Jangan menjalankan uji saat APK sedang dibangun; keduanya menulis berkas yang sama.

## Dokumen

| Berkas | Isi |
|---|---|
| `docs/PRD_JAWALINGO.pdf` | Kebutuhan produk |
| `docs/TEST_REPORT.md` | Hasil uji U01-U12 dan N01-N07 |
| `docs/NASKAH_DEMO.md` | Naskah demo 5 menit |
| `docs/KONTEN_DRAFT.md` | Kekurangan materi |
| `docs/DECISIONS.md` | Keputusan teknis dan alasannya |

Lisensi fon (OFL) ada di `assets/fonts/`.
