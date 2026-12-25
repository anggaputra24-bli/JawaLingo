# Jawalingo

Aplikasi Android untuk belajar bahasa dan budaya Jawa bagi pemula.

## Menjalankan

```
flutter pub get
flutter run
```

Galeri komponen (tidak ada di versi rilis): tombol "Galeri komponen" di tiap tab.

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
dart run tool/content_report.dart   # memperbarui docs/KONTEN_DRAFT.md
```

Acuan produk ada di `docs/`, keputusan teknis di `docs/DECISIONS.md`.
Lisensi fon (OFL) ada di `assets/fonts/`.
