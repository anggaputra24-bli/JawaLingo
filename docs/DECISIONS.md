# Catatan keputusan

## Fase 1 (25 Desember 2026)

| Keputusan | Alasan |
|---|---|
| Server memakai Firebase Emulator dulu, bukan Blaze | Dipilih pemilik produk. Kode Functions sama, jadi bisa dipindah nanti. |
| Warna mengikuti token di prompt (Daun `#15805C`, Soga `#80451E`), bukan panduan identitas (`#087957`, `#73371F`) | Figma menang untuk tampilan. |
| Aset diambil dari `Jawalingo_Identitas/`, bukan diekspor dari Figma | SVG-nya sudah lengkap. Folder itu tetap menjadi sumber; salinan aplikasi ada di `assets/images/`. |
| Ukuran dan jarak komponen mengikuti `Jawalingo_Desain.pdf` | Kuota Figma MCP habis saat Fase 1, jadi Pustaka 02 (4:2) belum dicocokkan. |
| Kartu, chip, progres, tombol kembali, dan navigasi memakai widget Material yang diberi tema | Label pembaca layar dan area sentuh 48 dp sudah bawaan. |
| Label navigasi bawah berhenti membesar di 130% | Batas bawaan Material agar lima label tetap muat di 320 dp. |
| Riverpod belum dipasang | Belum ada state bersama; dipasang saat pertama dibutuhkan. |
| ID aplikasi `com.jawalingo.jawalingo` | Masih bisa diganti sebelum didaftarkan ke Firebase. |
| Versi web ditambahkan untuk pratinjau di iPhone, dijalankan dengan `--profile` | Mode debug memuat ribuan berkas dan tampil kosong saat diuji. Uji penerimaan tetap di Android. |

Paket tambahan: `go_router` (navigasi 5 tab) dan `flutter_svg` (menampilkan aset SVG).
