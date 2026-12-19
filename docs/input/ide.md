# IDE AWAL APLIKASI — LAPAKIN

## 1. Identitas Ide
**Nama aplikasi:** Lapakin  
**Deskripsi:** Aplikasi pemesanan multi-warung dan manajemen stok UMKM kampus berbasis mobile.  
**Platform:** Android (Flutter).  
**Backend yang direncanakan:** Supabase.  
**Target pengguna:** Mahasiswa, masyarakat sekitar kampus, dan pemilik warung/UMKM.

## 2. Latar Belakang
Di lingkungan kampus terdapat warung makanan, minuman, dan kebutuhan harian yang digunakan mahasiswa serta masyarakat sekitar. Informasi produk, harga, dan ketersediaan barang dari setiap warung sering kali harus dicari secara terpisah. Di sisi penjual, pencatatan produk, persediaan, dan pesanan dapat masih dilakukan secara manual.

Lapakin diusulkan sebagai aplikasi yang menghubungkan pembeli dengan berbagai warung dalam satu platform sekaligus menyediakan sarana bagi penjual untuk mengelola produk, stok, pesanan, dan informasi penjualan.

## 3. Permasalahan yang Ingin Diatasi
### Dari sisi pembeli
1. Informasi produk dan harga dari berbagai warung belum terpusat.
2. Pembeli sulit memastikan ketersediaan produk sebelum datang.
3. Pemesanan dari beberapa warung belum terintegrasi dalam satu aplikasi.
4. Pembeli membutuhkan informasi lokasi warung dan pilihan pengambilan/pengantaran.

### Dari sisi penjual
1. Pengelolaan katalog dan stok berpotensi masih dilakukan secara manual.
2. Penjual dapat terlambat mengetahui stok yang menipis.
3. Pesanan masuk dan perubahan status perlu dikelola secara teratur.
4. Penjual membutuhkan rekap penjualan yang lebih mudah dipantau.

## 4. Target Pengguna
- **Guest:** Pengunjung yang dapat menjelajahi katalog dan menggunakan keranjang tanpa login.
- **Buyer:** Pengguna terdaftar yang dapat melakukan checkout dan memantau pesanan.
- **Seller:** Pemilik warung yang mengelola profil warung, produk, stok, dan pesanan.

## 5. Solusi yang Diusulkan
Lapakin menyediakan etalase multi-warung, pencarian produk, detail warung dan produk, serta keranjang belanja. Guest dapat menjelajahi katalog tanpa membuat akun; login sebagai Buyer diperlukan ketika akan checkout.

Buyer dapat memilih produk dari beberapa warung dalam satu keranjang. Saat checkout, pesanan dikelompokkan dan diteruskan kepada warung masing-masing. Metode pemenuhan pesanan direncanakan berupa Pickup atau Delivery, sesuai layanan yang disediakan penjual.

Seller memperoleh fasilitas untuk mengelola profil warung, katalog, foto produk, harga modal, harga jual, stok, pesanan masuk, dan laporan penjualan. Sistem direncanakan menghubungkan transaksi dengan perubahan stok serta memberikan peringatan ketika stok mencapai batas minimum.

## 6. Gambaran Alur
### Pembeli
1. Membuka aplikasi dan menjelajahi katalog.
2. Mencari warung atau produk.
3. Melihat detail dan menambahkan produk ke keranjang.
4. Login atau registrasi sebagai Buyer untuk checkout.
5. Memilih produk, metode Pickup/Delivery, dan informasi yang diperlukan.
6. Mengonfirmasi pesanan dan memantau statusnya.

### Penjual
1. Registrasi atau login sebagai Seller.
2. Mengatur profil dan informasi warung.
3. Menambahkan produk, foto, harga, dan stok.
4. Menerima serta memproses pesanan.
5. Memperbarui status pesanan dan memantau penjualan.

## 7. Teknologi yang Direncanakan
- Flutter dan Dart.
- Supabase Auth, PostgreSQL Database, Storage, dan Row Level Security.
- Provider untuk state management.
- Repository Pattern untuk pemisahan akses data.
- SharedPreferences untuk keranjang lokal.
- Image Picker untuk kamera/galeri.
- Geolocator dan peta untuk kebutuhan lokasi.
- Google Maps untuk membuka lokasi.
- Local Notifications untuk peringatan stok.
- fl_chart untuk grafik penjualan.

## 8. Hasil yang Diharapkan
Menghasilkan aplikasi Android yang mengintegrasikan pencarian dan pemesanan produk dari berbagai warung dengan pengelolaan produk, persediaan, pesanan, dan pencatatan penjualan bagi penjual.

## 9. Batasan Proyek

Untuk menjaga ruang lingkup pengembangan agar sesuai dengan waktu dan ketentuan proyek UAS, Lapakin memiliki batasan sebagai berikut:

1. Aplikasi dikembangkan menggunakan Flutter dan difokuskan untuk perangkat Android.
2. Pengguna aplikasi terdiri atas Guest, Buyer, dan Seller. Guest dapat menjelajahi katalog dan menggunakan keranjang, sedangkan checkout memerlukan akun Buyer.
3. Satu akun Seller hanya dapat memiliki satu warung, dan satu warung hanya dapat dimiliki oleh satu akun Seller.
4. Pemesanan dari beberapa warung dalam satu proses checkout akan dipisahkan menjadi pesanan masing-masing warung.
5. Metode pembayaran dibatasi pada pembayaran tunai, termasuk pembayaran saat pengambilan atau pengantaran (COD). Aplikasi tidak menyediakan payment gateway.
6. Metode pemenuhan pesanan dibatasi pada Pickup dan Delivery sesuai layanan yang diaktifkan oleh masing-masing Seller.
7. Aplikasi tidak menyediakan pelacakan kurir secara real-time. Informasi lokasi digunakan untuk membantu menentukan lokasi warung dan tujuan pengantaran.
8. Pengelolaan stok, pesanan, dan laporan penjualan hanya dapat diakses oleh Seller yang memiliki warung terkait.
9. Harga modal produk merupakan informasi internal Seller dan tidak ditampilkan kepada Guest maupun Buyer.
10. Penyimpanan data utama menggunakan Supabase, sedangkan keranjang Guest disimpan secara lokal pada perangkat.
11. Fitur perangkat yang digunakan meliputi kamera/galeri, GPS/lokasi, penyimpanan lokal, dan notifikasi lokal sesuai kebutuhan aplikasi.
12. Aplikasi difokuskan pada pemesanan dan pengelolaan operasional warung, bukan sistem akuntansi atau pengiriman profesional yang kompleks.

## 10. Hasil Klarifikasi dan Persetujuan Kelompok

Seluruh lima anggota kelompok telah membahas dan menyetujui aturan bisnis berikut pada 17 Desember 2026:

1. **Registrasi dan peran:** Pengguna memilih Buyer atau Seller saat registrasi. Peran langsung diberikan setelah registrasi berhasil tanpa persetujuan Admin. Satu akun Seller hanya dapat memiliki satu warung, dan satu warung hanya dimiliki satu Seller. Akun Seller dapat dibuat sebelum warung didaftarkan.
2. **Keranjang dan checkout:** Guest menggunakan keranjang lokal. Setelah login atau registrasi, keranjang Guest digabungkan dengan keranjang Buyer. Kuantitas produk yang sama dijumlahkan dan produk dikelompokkan berdasarkan warung. Buyer dapat memilih sebagian atau seluruh produk untuk checkout.
3. **Validasi checkout:** Sistem memeriksa kembali harga dan stok sebelum pesanan dibuat. Jika harga berubah atau stok tidak mencukupi, Buyer diberi informasi dan diminta menyesuaikan keranjang. Pesanan dari beberapa warung dipisahkan menjadi pesanan masing-masing warung dalam satu checkout group. Keranjang hanya menghapus produk terpilih yang berhasil dipesan setelah checkout berhasil.
4. **Pembayaran:** Pembayaran hanya tunai, termasuk pembayaran saat pengambilan atau COD. Buyer tidak dapat menandai pesanan sebagai sudah dibayar sendiri. Seller mengonfirmasi penerimaan uang.
5. **Pengiriman:** Buyer dapat memilih Pickup atau Delivery apabila layanan Delivery diaktifkan Seller. Lokasi tujuan ditentukan melalui GPS atau pemilihan pada peta. Biaya Delivery dihitung berdasarkan jarak garis lurus dikalikan tarif per kilometer yang ditetapkan Seller. Tidak tersedia pelacakan kurir real-time.
6. **Pembatalan:** Buyer dapat membatalkan satu pesanan warung secara mandiri selama statusnya Menunggu Konfirmasi. Pembatalan tidak memengaruhi pesanan warung lain dalam checkout group yang sama. Setelah status menjadi Diproses, Buyer tidak dapat membatalkan pesanan secara langsung.
7. **Pengelolaan stok:** Stok dikurangi ketika Seller menerima pesanan dan memulai proses dengan mengubah status menjadi Diproses. Jika pesanan dibatalkan setelah stok dikurangi, stok dikembalikan sesuai jumlah barang. Pengembalian stok hanya boleh dilakukan satu kali.
8. **Status pesanan:** Alur pesanan adalah Menunggu Konfirmasi → Diproses → Siap Diambil atau Dalam Pengantaran → Selesai. Dibatalkan merupakan status alternatif sesuai aturan pembatalan.
9. **Laporan penjualan:** Laporan Seller mencakup omzet, harga modal barang terjual (HPP), laba kotor, jumlah pesanan, jumlah produk terjual, dan grafik penjualan berdasarkan periode. Hanya pesanan berstatus Selesai dengan pembayaran yang telah dikonfirmasi Seller yang dihitung. Informasi harga modal dan laba hanya dapat diakses Seller pemilik warung.
10. **Snapshot harga:** Setiap item pesanan menyimpan harga jual dan harga modal pada saat transaksi dibuat. Perubahan harga produk berikutnya tidak mengubah transaksi lama. Laporan menggunakan snapshot harga historis.
11. **Fitur perangkat:** Aplikasi memanfaatkan kamera, galeri, GPS/lokasi, peta, penyimpanan lokal, dan notifikasi lokal sesuai kebutuhan fitur.

**Catatan:** Persetujuan di atas merupakan kesepakatan aturan bisnis kelompok. Detail teknis seperti struktur tabel, transaksi atomik, mekanisme keamanan RLS, pencatatan pergerakan stok, dan transisi status secara terperinci tetap dibahas pada tahap perancangan arsitektur.

> **Status dokumen:** Ide awal Lapakin telah ditinjau dan disetujui oleh seluruh lima anggota kelompok pada 17 Desember 2026. Dokumen ini menjadi dasar kebutuhan produk dalam `docs/PRD.md`. Rincian teknis implementasi tetap dibahas dan disepakati melalui `docs/ARCHITECTURE.md` sebelum pengembangan fitur dimulai.
