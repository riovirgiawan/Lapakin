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

> Dokumen ini merupakan catatan gagasan awal. Kebutuhan terperinci, prioritas, aturan bisnis, dan kriteria penerimaan ditetapkan dalam `docs/PRD.md` setelah disepakati kelompok.
