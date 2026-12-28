# Catatan keputusan

## Fase 1 (25 Desember 2026)

| Keputusan | Alasan |
|---|---|
| Server memakai Firebase Emulator dulu, bukan Blaze | Dipilih pemilik produk. Kode Functions sama, jadi bisa dipindah nanti. |
| Warna mengikuti token di prompt (Daun `#15805C`, Soga `#80451E`), bukan panduan identitas (`#087957`, `#73371F`) | Figma menang untuk tampilan. |
| Aset diambil dari `Jawalingo_Identitas/`, bukan diekspor dari Figma | SVG-nya sudah lengkap. Folder itu tetap menjadi sumber; salinan aplikasi ada di `assets/images/`. |
| Ukuran dan jarak mengikuti ekspor Figma di `docs/figma/Jawalingo/` | Lebih baru daripada `Jawalingo_Desain.pdf`. |
| Kartu, chip, progres, tombol kembali, dan navigasi memakai widget Material yang diberi tema | Label pembaca layar dan area sentuh 48 dp sudah bawaan. |
| Label navigasi bawah berhenti membesar di 130%, atau 110% di layar di bawah 360 dp | Kelima nama tetap berjarak dan tiap tab tetap minimal 48 dp. |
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
| Kartu "Pilihan Untukmu" membuka detail kata dan bacaannya | Mengikuti kartu di Figma. |
| Profil dan progres dibaca dari salinan di perangkat dulu | Saat offline, Firestore menunggu jaringan sekitar 10 detik per dokumen, sehingga membuka aplikasi makan 20 detik. |
| Data emulator disimpan di `.emulator-data` | Akun percobaan tidak hilang saat server dimatikan dengan Ctrl+C. |
| Paket baru: `cloud_functions`, `shared_preferences`, `firebase-functions`, `firebase-admin` | Memanggil server, antrean lokal, dan menulis fungsinya. |

## Penyamaan dengan ekspor Figma

| Keputusan | Alasan |
|---|---|
| Alur antarlayar mengikuti label tombol pada ekspor Figma | Panah prototype tidak ikut terekspor dan kuota Figma MCP habis. |
| Tombol "Periksa jawaban" tetap ada; pembahasan tampil di layar soal | PRD: pilihan boleh diubah sebelum dikunci. Figma langsung membuka pembahasan saat jawaban diketuk. |
| Judul pembahasan mengikuti jawaban pengguna | Di Figma judulnya selalu "Jawabanmu tepat!". |
| Hasil menulis "XP baru" dan nilai terbaik, bukan "XP sesi ini" dan "10 XP per jawaban benar" | Mengulang soal yang sudah benar tidak menambah XP. |
| Katalog menulis "Terkunci" dan "Tersedia" | PRD meminta status misi dan prasyaratnya terbaca. |
| "Tujuan" di materi dan "Tinjau jawaban" di hasil tetap ada | Diminta PRD, tidak ada di Figma. |
| Pengenalan memakai teks Figma; syarat lulus ada di materi, aturan XP di Panduan belajar | Teks Figma tidak memuat keduanya. |
| Panduan belajar dikerjakan lebih awal | Dibuka dari tautan di halaman masuk. Sebelum masuk, tombolnya mengarah ke halaman masuk. |
| Buang hasil tertunda memakai pola layar "Keluar dari kuis?" | Satu pola konfirmasi untuk semua. |

## Fase 6: kamus, budaya, dan profil

| Keputusan | Alasan |
|---|---|
| Teks yang dulu terpotong diisi dari ekspor PNG Figma | Tinggal pengantar M01 yang memang terpotong di gambarnya. Kata terakhir artikel wayang ("kecil") sebagian tertutup, perlu dicek penelaah. |
| Sumber yang kosong ditulis "belum dicantumkan" | PRD mewajibkan sumber, tetapi penyusunnya belum memberi. Tidak dikarang. |
| Bentuk penghormatan mendapat kartu sendiri di detail kata | PRD memintanya; di Figma hanya disebut dalam balon. |
| Kata yang dibuka dari bacaan bertombol "Kembali ke bacaan" | PRD S10: kembali ke asalnya, dan posisi baca bertahan. |
| Keluar akun ditahan sampai hasil tertunda terkirim | PRD F06 hanya menawarkan sinkronisasi atau batal, supaya hasil tidak hilang diam-diam. |
| Keluar akun menghapus salinan Firestore di perangkat | Akun lain di HP yang sama tidak menemukan data akun lama. |
| Ubah nama memakai transaksi | Transaksi gagal saat offline, jadi aplikasi tidak mengaku menyimpan sebelum server mencatat. |
| Hapus akun lewat Cloud Function `deleteAccount` | Klien tidak boleh menghapus percobaan dan progres. Server menuntut verifikasi sandi paling lama 5 menit sebelumnya. |
| Penanda `deleting` di profil bertahan sampai identitas akun terhapus | Jika prosesnya terhenti, aplikasi langsung membuka halaman untuk melanjutkannya dan kuis baru ditolak. |
| Riwayat menampilkan 50 percobaan terakhir | Cukup untuk kelas dan membatasi biaya baca. |


## Fase 7: uji akhir dan rilis

| Keputusan | Alasan |
|---|---|
| Versi 1.0.0 tetap memakai Firebase Emulator di laptop | Proyek Firebase asli butuh paket Blaze untuk Cloud Functions dan persetujuan pemilik produk. |
| Dua APK: untuk emulator Android dan untuk hotspot laptop (192.168.137.1) | Alamat server ditanam saat membangun. Alamat hotspot Windows tidak berubah saat pindah tempat. |
| HTTP diizinkan di APK rilis | Firebase Emulator tidak punya HTTPS. Hapus `android/app/src/release/AndroidManifest.xml` saat pindah ke Firebase asli. |
| Kunci rilis di `android/key.properties` dan `.jks`, di luar git | Sandi tidak boleh ada di kode. Tanpa berkas itu, APK memakai kunci debug. |
| Cadangan otomatis Android dimatikan | Sesi masuk dan hasil tertunda tidak ikut tersalin ke cloud atau HP lain. |
| Kalimat materi yang terpotong tidak ditampilkan | Tanda `[LENGKAPI]` di M01 sebelumnya terlihat pengguna. Kelanjutannya tidak dikarang dan tetap tercatat di `KONTEN_DRAFT.md`. |
| Akun demo dibuat lewat `submitAttempt` | Progresnya melewati aturan yang sama dengan pengguna biasa. |
| Kontras 4,5:1 diperiksa otomatis di uji tata letak | Perubahan warna yang melanggar N04 langsung menggagalkan tes. |
| Memori Gradle diturunkan dari 8 GB ke 3 GB | Laptop 16 GB kehabisan RAM saat emulator Android ikut menyala. |
| Semua kolom sandi punya tombol lihat/sembunyikan; awalnya tersembunyi | Diminta pemilik produk; tidak ada di Figma. Dipasang di komponennya supaya Masuk, Daftar, dan Hapus akun seragam. |

## Fase 8: aksara Jawa (tambahan di luar PRD)

| Keputusan | Alasan |
|---|---|
| Halaman 20 aksara dasar dibuka dari tab Budaya | Diminta pemilik produk. PRD hanya meminta lima aksara di Misi 07. |
| Huruf dan bunyinya mengikuti nama huruf di blok Javanese pada standar Unicode | Tidak mengarang; bisa diperiksa siapa pun. |
| Halaman ini tidak memberi XP | XP hanya dari kuis (R03). |
| Aksara tampil di daftar kamus dan di detail kata | Diminta pemilik produk; di detail saja mudah terlewat. |
| Judul beraksara hanya di tab Belajar, Kamus, Budaya, dan Profil, serta halaman aksara dan angka; Latin tetap ada di bawahnya | Halaman akun, kuis, dan semua tombol tetap Latin supaya pemula tidak salah langkah. |
| Tulisan aksara di kamus disimpan sebagai data, bukan diubah otomatis saat aplikasi berjalan | Ejaan Latin tidak membedakan pepet dan taling, jadi penelaah harus bisa memperbaikinya kata per kata. |
| Selama belum disetujui, detail kata menulis "masih draf dan menunggu tinjauan" | Tulisannya disusun dari aturan, belum diperiksa penutur. |
| Lima misi tambahan M09-M13 untuk 15 aksara sisanya | Diminta pemilik produk. PRD menetapkan 8 misi, 24 soal, 240 XP; sekarang 13 misi, 39 soal, dan paling banyak 390 XP (level 8). |
| Misi aksara baru diletakkan setelah M08 | Urutan dan progres delapan misi pertama tidak berubah. |
| Lencana Penjelajah Jawa tetap untuk delapan misi | R07 di PRD tidak diubah. Hitungannya berhenti di 8/8. |
| Tiap opsi soal aksara baru punya alasan | N07 menuntutnya; isinya hanya bentuk dan bunyi huruf menurut Unicode. |
| Halaman angka Jawa memakai contoh "Materi Aksara Jawa" (Setya Amrih Prasaja, S.S.) dan mencantumkan sumbernya | Materi dari pemilik produk. Contoh "2000 rupiah" tidak dipakai karena aksaranya di PDF menunjukkan 200. |
| Tes membaca balik tiap tulisan aksara menjadi Latin | Menangkap salah ketik; tidak menangkap pilihan pepet atau taling yang keliru. |

## Fase 9: animasi (tambahan di luar PRD dan Figma)

| Keputusan | Alasan |
|---|---|
| Tombol dan kartu mengecil ke 96% selama ditekan (`PressEffect`) | Diminta pemilik produk supaya belajar tidak membosankan. Dikerjakan satu per satu. |
| Efeknya batal saat jari menggulir, dan mati jika animasi HP dimatikan | Daftar tidak ikut bergerak saat digulir; pengguna yang peka gerakan tidak terganggu. |
| Pilihan di kuis bereaksi sekali saat diperiksa: benar membesar, salah bergoyang (`MoveOnce`) | Memberi tanggapan langsung. Benar dan salah tetap ditulis sebagai teks; halaman tinjauan tidak bergerak. |
| XP hasil kuis dihitung naik 0,8 detik, tetapi pembaca layar langsung membaca angka akhirnya | TalkBack tidak menyebut angka yang masih berubah. |
| Tidak ada animasi yang berputar terus atau menahan tombol | Tidak mengganggu saat membaca dan hemat baterai. |
| Penanda tab di navbar bisa digeser, halamannya baru terbuka saat jari dilepas (`AppBottomNav`) | Diminta pemilik produk (28 Des), menggantikan halaman yang ikut bergeser. Menggeser tengah layar tidak lagi memindahkan tab. |
| Navbar dengan cekungan dan titik di atas tab aktif; titiknya melompat saat berpindah | Gambar rujukan kedua pemilik produk (28 Des), menggantikan navbar Figma dan bentuk kapsul. Titiknya hijau karena titik putih tidak terlihat di latar aplikasi. |
| Gambar SVG disimpan sebagai hasil jadi (`AppSvg`) | Sebelumnya semua gambar digambar ulang tiap frame. Waktu gambar saat menggeser tab turun dari 26,6 ke 14,2 ms di emulator, sama dengan halaman kosong (`tab_smooth_test.dart`). |
