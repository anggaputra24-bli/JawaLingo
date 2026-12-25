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

## Fase 2 (25 Desember 2026)

| Keputusan | Alasan |
|---|---|
| Validator memisahkan "tidak sah" dan "belum lengkap" | Materi draf boleh belum lengkap dan tercatat di `KONTEN_DRAFT.md`. Begitu berstatus `approved`, kekurangan yang sama menjadi kesalahan. |
| XP, level, streak, dan lencana dihitung, tidak disimpan | Yang disimpan hanya soal benar, nilai terbaik, dan tanggal belajar, jadi angkanya tidak bisa saling bertentangan. |
| Tujuan misi disalin dari PRD halaman 6 | Tidak ada di Figma. |
| Soal dan alasan M05 disalin dari PRD halaman 7 | Alasan yang aslinya satu paragraf dibagi per opsi; kata "Pilihan A/B" ditambahkan seperlunya. |
| 21 catatan "Coba gunakan kata ini..." dikosongkan | Bukan catatan pemakaian, jadi dihitung belum ada. |
| Alasan tunggal dari Figma dipasang pada opsi yang benar | Alasan untuk opsi salah menunggu penyusun. |
| `source` dibiarkan kosong | PRD menyebut rujukan yang harus dipakai, tetapi isinya belum diperiksa terhadap rujukan itu. |
| Kamus sementara memakai 30 kata dari Figma | Komposisi menurut PRD belum diputuskan. |

## Fase 3 (25 Desember 2026)

| Keputusan | Alasan |
|---|---|
| Kamus tetap 30 kata dari Figma; penelaah bahasa ditentukan nanti | Diputuskan pemilik produk. |
| Proyek Firebase `demo-jawalingo` hanya ada di emulator | Awalan `demo-` menjamin tidak ada layanan asli yang tersentuh. Opsi asli diisi sebelum rilis. |
| Emulator Firestore memakai port 8085 | Port bawaan 8080 sudah dipakai di laptop. |
| Firebase CLI dipasang di folder proyek (`node_modules`) | Tidak mengubah pengaturan laptop. |
| Profil dibuat saat pertama dibaca, bukan di formulir daftar | Akun yang koneksinya putus di tengah pendaftaran tetap mendapat profil saat masuk lagi. |
| Halaman yang terbuka ditentukan `redirectFor` di router | Satu tempat menentukan akses; halaman tidak perlu berpindah sendiri. |
| "Periksa email" menjadi kondisi kedua halaman lupa sandi | Isinya hanya pesan netral dan tombol kembali. |
| Tampilan daftar, lupa sandi, dan periksa email disusun dari pola halaman masuk | Frame 01.3-01.5 tidak ada di PDF desain dan kuota Figma habis. |
| Tombol "Keluar" sementara di tab Profil | Dibutuhkan untuk uji akun; versi lengkapnya di Fase 6. |
| `kotlin.incremental=false` | Proyek di drive D dan paket pub di drive C membuat cache Kotlin gagal di Windows. |

## Fase 4 (25 Desember 2026)

| Keputusan | Alasan |
|---|---|
| Hasil kuis disimpan di memori (`MemoryProgressRepository`) | Sesuai prompt Fase 4. Progres hilang saat aplikasi ditutup sampai server dibuat di Fase 5. |
| Percobaan dikirim saat jawaban ketiga diperiksa | Pengguna yang menutup layar sebelum "Lihat hasil" tidak kehilangan percobaan lengkapnya. |
| Keluar di tengah kuis membuang jawaban setelah konfirmasi | Percobaan yang tidak lengkap tidak dinilai dan tidak memberi XP. |
| Soal dan pilihan bertahan saat aplikasi di latar belakang, tetapi tidak jika sistem mematikan aplikasi | Sesi kuis hanya ada di memori. |
| Misi terkunci tetap bisa dibuka, isinya prasyarat dan tombol ke misi yang bisa dikerjakan | Pengguna tahu apa yang harus dilakukan (U04). |
| Jika alasan opsi salah belum ditulis, yang tampil alasan jawaban benar | Penjelasan tidak dikarang; kekurangannya tercatat di `KONTEN_DRAFT.md`. |
| Aksara dibacakan sebagai ciri visual (`lib/core/aksara.dart`) | Nama huruf akan membocorkan kunci. Deskripsinya draf dan perlu ditinjau penelaah. |
| `firebase-tools` dikunci di 15.40 | Versi 16 mewajibkan Java 25, sedangkan laptop memakai JDK 21. |

## Fase 5 (25 Desember 2026)

| Keputusan | Alasan |
|---|---|
| Aplikasi diuji di Android; versi web hanya pratinjau | Ditegaskan pemilik produk. |
| Progres satu akun disimpan dalam satu dokumen `progress/{userId}` | Soal benar, nilai misi, dan hari belajar berubah bersamaan, jadi Beranda dan Profil tidak pernah membaca setengah pembaruan. Isinya kecil (24 soal, 8 misi, satu angka per hari belajar). |
| Percobaan disimpan di `users/{userId}/attempts/{attemptId}` | ID dokumen yang unik mencegah satu percobaan tercatat dua kali. |
| Server memakai kunci dari `functions/answer-key.json`, dibuat otomatis dari `assets/content` | Satu sumber materi; kunci di server tidak bisa berbeda dari aplikasi. |
| Kunci jawaban juga ada di aplikasi | Pembahasan harus tampil saat offline. Server tetap menghitung skor sendiri dan mengabaikan skor kiriman. |
| Waktu selesai yang melewati jam server dibatasi ke jam server | Jam HP bisa salah. Hasil tidak ditolak, tetapi tanggal belajar tidak bisa di masa depan. |
| Coba lagi otomatis tiap 15 detik, saat aplikasi dibuka, dan saat kembali ke layar | Tidak perlu paket pemantau koneksi. |
| "Butuh koneksi" diperiksa dengan membaca server saat kuis dibuka | Status Wi-Fi tidak menjamin server bisa dihubungi. |
| Tampilan Target harian (02.2) disusun dari pola Beranda | Frame-nya tidak ada di PDF desain dan kuota Figma habis. |
| Kartu "Pilihan Jati" membuka tab Kamus dan Budaya | Halaman detailnya dikerjakan di Fase 6. |
| Profil dan progres dibaca dari salinan di perangkat dulu | Saat offline, Firestore menunggu jaringan sekitar 10 detik per dokumen, sehingga membuka aplikasi makan 20 detik. |
| Data emulator disimpan di `.emulator-data` | Akun percobaan tidak hilang saat server dimatikan dengan Ctrl+C. |
| Paket baru: `cloud_functions`, `shared_preferences`, `firebase-functions`, `firebase-admin` | Memanggil server, antrean lokal, dan menulis fungsinya. |
