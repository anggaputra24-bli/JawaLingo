# Jawalingo

Aplikasi Android untuk belajar bahasa dan budaya Jawa bagi pemula.

## Menjalankan

1. Nyalakan server lokal dan biarkan terminalnya terbuka. Butuh Node 24 dan Java 21 atau
   lebih baru; tulis lokasi JDK-nya lewat `-Jdk`.

   ```
   npm install
   npm install --prefix functions
   .\tool\emulators.ps1 -Jdk "<folder JDK>"
   ```

2. Di terminal lain, jalankan aplikasinya di emulator Android:

   ```
   flutter pub get
   flutter run
   ```

   Di HP Android fisik: `flutter run --dart-define=EMULATOR_HOST=<IPv4 laptop>`.

Isi akun dan profil bisa dilihat di http://localhost:4000. Hentikan server dengan
Ctrl+C supaya datanya tersimpan di `.emulator-data` dan dimuat lagi berikutnya.

Galeri komponen (tidak ada di versi rilis): tombol "Galeri komponen" di tab Kamus.

### Melihat di iPhone lewat Safari

Versi web hanya untuk pratinjau; target aplikasinya tetap Android. Laptop dan iPhone harus di Wi-Fi
yang sama.

```
flutter run --profile -d web-server --web-hostname 0.0.0.0 --web-port 8090 --no-web-resources-cdn
```

Cari IPv4 Wi-Fi laptop dengan `ipconfig`, lalu buka `http://<IPv4>:8090` di Safari.

## Memeriksa

```
flutter analyze
flutter test
npm run test:rules                  # aturan Firestore; butuh server lokal
npm run test:functions              # penilaian dan hapus akun di server; butuh server lokal
flutter test integration_test       # U01-U03, U09-U11; butuh server lokal dan emulator Android
dart run tool/content_report.dart   # memperbarui docs/KONTEN_DRAFT.md
```

Acuan produk ada di `docs/`, keputusan teknis di `docs/DECISIONS.md`.
Lisensi fon (OFL) ada di `assets/fonts/`.
