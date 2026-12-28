# Cara menjalankan Jawalingo

Panduan singkat untuk laptop ini. Penjelasan lengkapnya ada di `README.md`.

Semua perintah dijalankan di terminal VS Code (menu **Terminal → New Terminal**) dari folder
`D:\jawalingo`. **Jangan tutup terminalnya** selama aplikasi dipakai.

## 1. Nyalakan server (selalu pertama)

Terminal pertama:

```
.\tool\emulators.ps1 -Jdk 'D:\jdk-21'
```

Tunggu sampai muncul tulisan **All emulators ready**.

## 2. Buka aplikasinya

Pilih salah satu.

### Di iPhone (pratinjau lewat Safari)

Terminal kedua:

```
npm run web
```

1. Tunggu beberapa menit sampai muncul daftar alamat.
2. Buka alamat yang bertanda **(Wi-Fi)** di Safari, misalnya `http://192.168.18.88:8091`.
   Laptop dan iPhone harus di Wi-Fi yang sama.

### Di HP Android (aplikasi aslinya)

1. Nyalakan **Mobile hotspot** di laptop, lalu sambungkan HP ke hotspot itu.
2. Kirim `rilis\jawalingo-1.0.0-hotspot.apk` ke HP, buka, lalu izinkan pemasangannya.

### Di emulator Android

Nyalakan emulatornya dulu, lalu di terminal kedua:

```
flutter run
```

## 3. Akun demo

Cukup sekali, saat server menyala:

```
npm run demo
```

Pilih sandinya sendiri. Akunnya: `baru@demo.test`, `m05@demo.test`, dan `lengkap@demo.test`.
Menjalankannya lagi mengembalikan ketiganya ke kondisi awal; akun lain tidak berubah.

## 4. Mematikan

Tekan **Ctrl+C** di tiap terminal, lalu tunggu sampai selesai. Jangan langsung menutup terminal
server, karena data akun dan progres baru disimpan saat Ctrl+C.

## Kalau bermasalah

| Masalah | Coba ini |
|---|---|
| Layar iPhone putih atau berputar terus | Tutup tabnya, lalu buka alamatnya di tab baru atau tab Privat |
| Alamat tidak bisa dibuka | Pastikan Wi-Fi-nya sama dan VPN mati, lalu lihat lagi alamat di terminal karena bisa berubah |
| Tidak bisa masuk akun | Pastikan terminal server masih menyala |
| `address already in use` atau `port taken` | Masih ada server lama; tekan Ctrl+C di terminal lamanya |
| Perubahan kode tidak muncul di iPhone | Ctrl+C di terminal web, jalankan `npm run web` lagi, lalu muat ulang Safari |
