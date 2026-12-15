# ARCHITECTURE — LAPAKIN

**Status:** Arsitektur dan kontrak teknis telah disepakati oleh seluruh anggota kelompok dan menjadi acuan dalam pengembangan aplikasi Lapakin.

## 1. Prinsip Arsitektur
Lapakin menggunakan pola:

`Screen → Provider → Repository → Data Source`

- **Screen:** UI dan interaksi pengguna.
- **Provider:** state, validasi alur, loading, dan error.
- **Repository:** abstraksi operasi data.
- **Data Source:** Supabase, SharedPreferences, dan API/perangkat yang relevan.

Screen tidak boleh menjalankan query Supabase secara langsung.

## 2. Teknologi Rencana
- Flutter / Dart.
- Provider.
- Supabase Auth, PostgreSQL, Storage, RLS.
- SharedPreferences untuk keranjang lokal.
- Image Picker, Geolocator, Flutter Map, Google Maps.
- Local Notifications.
- fl_chart.

Versi paket dan konfigurasi final ditentukan saat inisialisasi proyek.

## 3. Usulan Struktur Folder
```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── routes/
│   └── theme/
├── core/
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── utils/
│   └── widgets/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
└── features/
    ├── auth/
    ├── marketplace/
    ├── cart/
    ├── checkout/
    ├── buyer_orders/
    ├── seller_dashboard/
    ├── store/
    ├── products/
    ├── inventory/
    ├── seller_orders/
    └── reports/
```
Setiap feature dapat memiliki `screens/`, `providers/`, dan `repositories/` sesuai kebutuhan. Struktur final disepakati sebelum tiap anggota membuat file.

## 4. Modul dan Pemilik
| Modul | Penanggung jawab awal |
|---|---|
| Auth, role, profil, navigasi | Anggota 1 |
| Marketplace dan keranjang | Anggota 2 |
| Checkout dan transaksi Buyer | Anggota 3 |
| Dashboard, warung, produk, stok | Anggota 4 |
| Pesanan Seller dan laporan | Anggota 5 |

Pembagian ini mengikuti rancangan awal dan perlu dikonfirmasi kelompok.

## 5. Domain Data yang Dibutuhkan
Entitas konseptual yang diperkirakan diperlukan:
- `profiles`: identitas pengguna dan role.
- `stores`: data warung dan pemilik.
- `products`: katalog produk dan informasi stok.
- `checkout_groups`: pengelompokan satu proses checkout.
- `orders`: pesanan per warung.
- `order_items`: rincian item dan snapshot harga.
- `stock_movements`: riwayat perubahan stok.

Nama tabel, kolom, tipe data, foreign key, indeks, enum/status, dan kebijakan RLS belum final. Semua harus ditetapkan dalam rancangan database/migration sebelum modul bergantung padanya dibuat.

## 6. Aturan Integrasi Penting
1. Produk dalam katalog publik hanya menampilkan informasi yang aman untuk Guest/Buyer.
2. Harga modal hanya dapat diakses pihak Seller yang berwenang.
3. Satu proses checkout yang memuat produk beberapa warung perlu menghasilkan pesanan terpisah per warung dan memiliki pengenal grup.
4. Validasi harga dan stok dilakukan kembali di server/database saat pesanan dibuat atau diproses.
5. Operasi stok yang kritis harus atomik dan mencegah stok negatif.
6. Pengembalian stok akibat pembatalan harus idempoten agar tidak terjadi pengembalian ganda.
7. Simpan snapshot harga jual dan harga modal pada item transaksi bila diperlukan untuk laporan historis.
8. Seller hanya boleh mengakses warung dan pesanan miliknya melalui RLS.

## 7. Kontrak Antar-Modul yang Harus Disepakati
- Format objek produk yang diterima keranjang.
- Format item keranjang dan penyimpanan lokal.
- Payload dari keranjang ke checkout.
- Bentuk `checkout_group` dan pesanan per warung.
- Daftar status pesanan dan transisi yang sah.
- Mekanisme operasi stok di database.
- Bentuk data laporan dan definisi omzet/laba kotor.

Jangan membuat kontrak sendiri ketika modul lain sudah bergantung padanya.

## 8. Keputusan Terbuka
- Strategi migrasi SQL dan pengelolaan schema.
- Strategi autentikasi dan pembuatan profil/role.
- Status pesanan dan pembatalan.
- Rumus ongkos kirim.
- Mekanisme transaksi atomik (misalnya database function/RPC).
- Kebijakan akses foto Storage.
- Penanganan keranjang lokal setelah login.
- Pilihan routing dan dependency injection (jika diperlukan).

## 9. Prinsip Keamanan
RLS wajib diaktifkan pada tabel yang terekspos. Kebijakan harus membatasi data berdasarkan identitas pengguna, role, dan kepemilikan warung. Jangan menganggap validasi UI sebagai kontrol keamanan.
