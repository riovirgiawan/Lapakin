# ARCHITECTURE — LAPAKIN

**Status:** Rancangan arsitektur dan kontrak teknis berdasarkan diskusi serta persetujuan seluruh lima anggota kelompok pada 17 Desember 2026. Dokumen ini menjadi acuan bersama untuk implementasi. Detail yang secara eksplisit ditandai **Catatan implementasi** masih perlu dipastikan saat pengerjaan task terkait, tanpa mengubah keputusan bisnis yang telah disetujui.

**Acuan utama:** `docs/PRD.md`, `docs/input/ide.md`, `AGENTS.md`, dan `docs/TASKS.md`.

---

## 1. Prinsip Arsitektur

Lapakin menggunakan pola:

`Screen → Provider → Repository → Data Source`

- **Screen:** menampilkan UI dan menerima interaksi pengguna.
- **Provider:** mengelola state, validasi alur UI, loading, dan error.
- **Repository:** menjadi abstraksi operasi data dan aturan akses dari sisi aplikasi.
- **Data Source:** berkomunikasi dengan Supabase, SharedPreferences, API, atau layanan perangkat.

Screen tidak boleh menjalankan query Supabase secara langsung. Aturan keamanan dan validasi penting tetap wajib diterapkan di database/backend; validasi UI bukan pengganti keamanan server.

## 2. Teknologi

- Flutter dan Dart untuk aplikasi Android.
- Provider untuk state management.
- Supabase Auth untuk autentikasi.
- PostgreSQL untuk data utama, constraint, transaksi, trigger, dan RPC.
- Supabase Row Level Security (RLS) untuk pembatasan akses data.
- Supabase Storage untuk foto produk.
- Supabase Edge Functions untuk proses server, termasuk pengiriman push notification melalui FCM.
- Firebase Cloud Messaging (FCM) untuk push notification.
- Flutter Local Notifications untuk menampilkan notifikasi pada perangkat.
- SharedPreferences untuk keranjang Guest secara lokal.
- Image Picker untuk kamera dan galeri.
- Geolocator untuk GPS.
- Flutter Map dan latlong2 untuk pemilihan lokasi pada peta.
- Google Maps URI untuk membuka navigasi eksternal bila diperlukan.
- fl_chart untuk grafik laporan.
- Supabase CLI dan SQL migrations untuk mengelola perubahan database secara terstruktur.

Versi paket dan konfigurasi final dicatat di `pubspec.yaml` dan diuji melalui `flutter analyze`, `flutter test`, serta pengujian pada HP Android.


## 3. Struktur Folder

Lapakin menggunakan struktur folder berbasis fitur (feature-based).
Setiap modul ditempatkan berdasarkan domain dan tanggung jawab task,
bukan berdasarkan nama anggota kelompok.

Struktur utama proyek:

```text

lib/
├── main.dart
├── core/
│   ├── config/
│   ├── services/
│   ├── theme/
│   └── utils/
├── shared/
│   ├── models/
│   └── widgets/
└── features/
    ├── auth/
    ├── profile/
    ├── guest/
    ├── buyer/
    ├── seller/
    ├── marketplace/
    ├── cart/
    ├── checkout/
    ├── buyer_orders/
    ├── store/
    ├── products/
    ├── inventory/
    ├── seller_orders/
    └── reports/


supabase/
└── migrations/

docs/
├── input/
├── ai-log/
├── PRD.md
├── ARCHITECTURE.md
└── TASKS.md
```

### 3.1 Pembagian Modul Berdasarkan Task

| Modul | Task | Penanggung jawab |
|---|---|---|
| auth | T01-T02 | Anggota 1 |
| profile | T03 | Anggota 1 |
| guest, buyer, seller | T04 | Anggota 1 |
| marketplace | T05-T07 | Anggota 2 |
| cart | T08 | Anggota 2 |
| checkout | T09-T11 | Anggota 3 |
| buyer_orders | T12 | Anggota 3 |
| seller, store | T13-T14 | Anggota 4 |
| products | T15 | Anggota 4 |
| inventory | T16 | Anggota 4 |
| seller_orders | T17-T18 | Anggota 5 |
| Integrasi transaksi backend | T19 | Anggota 5, berkoordinasi dengan Anggota 3 dan 4 |
| reports | T20 | Anggota 5 |

Folder `seller` yang sudah ada digunakan untuk halaman dashboard dan navigasi Seller. Pengaturan data warung ditempatkan pada modul `store`.

### 3.2 Struktur Internal Fitur

Fitur dapat menggunakan susunan berikut sesuai kebutuhan:

- `data/models/`: model data milik fitur.
- `data/repositories/`: abstraksi operasi data fitur.
- `providers/`: pengelolaan state, loading, error, dan alur UI.
- `presentation/screens/`: halaman aplikasi.
- `presentation/widgets/`: komponen UI khusus fitur.

Folder tidak wajib dibuat jika belum diperlukan.

### 3.3 Kode Bersama dan Integrasi Backend

- `lib/core/config/`: konfigurasi aplikasi.
- `lib/core/services/`: layanan perangkat dan layanan umum lintas fitur.
- `lib/core/theme/`: tema, warna, tipografi, dan spacing.
- `lib/core/utils/`: fungsi bantu umum.
- `lib/shared/widgets/`: komponen UI yang digunakan beberapa fitur.
- `lib/shared/models/`: model data yang digunakan lintas fitur, seperti
  `Store`, `Product`, `Order`, dan `OrderItem`, agar tidak terjadi
  duplikasi model dengan struktur berbeda antaranggota.
- `supabase/migrations/`: SQL migration, tabel, constraint, RLS, trigger, dan RPC.

Repository menjadi penghubung antara Provider dan data source. Screen tidak boleh menjalankan query Supabase secara langsung.

Operasi transaksi yang melibatkan banyak tabel, seperti checkout,
penerimaan pesanan, pengurangan stok, pembatalan, pengembalian stok,
konfirmasi pembayaran, dan perubahan status, dijalankan melalui RPC
atau mekanisme backend tepercaya sesuai kontrak database.

Perubahan pada layanan bersama, model lintas fitur, atau kontrak integrasi
harus dikoordinasikan dengan anggota yang menggunakan modul tersebut.

## 4. Modul dan Penanggung Jawab

| Modul | Penanggung jawab |
|---|---|
| Auth, role, profil, navigasi | Anggota 1 |
| Marketplace dan keranjang | Anggota 2 |
| Checkout dan transaksi Buyer | Anggota 3 |
| Dashboard, warung, produk, stok | Anggota 4 |
| Pesanan Seller dan laporan | Anggota 5 |

Pembagian task terperinci, dependensi, file yang direncanakan, dan kriteria pengujian mengikuti `docs/TASKS.md`. Perubahan kepemilikan task harus dikoordinasikan dan dicatat oleh kelompok.

## 5. Rancangan Database

Database menggunakan PostgreSQL pada Supabase. Seluruh tabel utama menggunakan UUID sebagai primary key, kecuali ada kebutuhan teknis khusus yang didokumentasikan.

Email pengguna tidak disimpan ulang di tabel `profiles`, karena sumber email adalah Supabase Auth (`auth.users`).

### 5.1 Tabel `profiles`

Menyimpan profil dan role pengguna aplikasi.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key sekaligus FK ke `auth.users.id` |
| full_name | TEXT | NOT NULL |
| role | TEXT | `buyer` atau `seller` |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Ketentuan:
- Satu akun Auth memiliki tepat satu profil.
- Pendaftaran dengan pilihan Buyer langsung menetapkan role `buyer`.
- Pendaftaran dengan pilihan Seller langsung menetapkan role `seller`.
- Tidak ada persetujuan Admin untuk mengaktifkan role Seller.
- Profil dibuat melalui trigger setelah pendaftaran Auth berhasil.
- Jika pembuatan profil gagal, proses pendaftaran harus gagal sehingga tidak meninggalkan akun tanpa profil.
- Role tidak boleh diubah sembarangan oleh pengguna melalui update profil biasa.

### 5.2 Tabel `stores`

Menyimpan data warung milik Seller.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| owner_id | UUID | FK ke `profiles.id`, UNIQUE |
| store_name | TEXT | NOT NULL |
| description | TEXT | Nullable |
| address | TEXT | NOT NULL |
| latitude | DOUBLE PRECISION | Nullable |
| longitude | DOUBLE PRECISION | Nullable |
| delivery_enabled | BOOLEAN | Default `false` |
| delivery_fee_per_km | NUMERIC | Nullable sampai Delivery diaktifkan |
| is_active | BOOLEAN | Default `true` |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Ketentuan:
- Satu Seller hanya boleh memiliki satu warung.
- Satu warung hanya dimiliki satu Seller.
- `owner_id` harus merujuk profil dengan role `seller`.
- Alamat warung wajib diisi.
- Koordinat boleh kosong saat awal pendaftaran.
- Delivery nonaktif secara default.
- Delivery hanya dapat diaktifkan jika koordinat warung valid dan tarif per kilometer telah diisi dengan nilai yang valid.
- Pickup tetap dapat digunakan walaupun koordinat warung belum tersedia.
- Nama warung tidak harus unik secara global.
- Warung aktif secara default setelah dibuat.
- Seller pemilik warung dapat mengaktifkan atau menonaktifkan warung.
- Warung dengan `is_active = false` tidak ditawarkan untuk transaksi baru.
- Menonaktifkan warung tidak menghapus produk, pesanan, atau riwayat transaksi.
- Perubahan status warung hanya boleh dilakukan oleh Seller pemiliknya.

### 5.3 Tabel `products`

Menyimpan katalog produk setiap warung.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| store_id | UUID | FK ke `stores.id` |
| product_name | TEXT | NOT NULL |
| description | TEXT | Nullable |
| image_url | TEXT | Nullable |
| cost_price | NUMERIC | HPP/modal produk |
| selling_price | NUMERIC | Harga jual |
| stock | INTEGER | Default 0, tidak boleh negatif |
| minimum_stock | INTEGER | Default 0, tidak boleh negatif |
| is_active | BOOLEAN | Default `true` |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Ketentuan:
- Produk dimiliki oleh satu warung.
- Harga jual harus lebih dari nol.
- HPP/modal tidak boleh negatif.
- Stok dan batas minimum stok tidak boleh negatif.
- `cost_price` hanya boleh dibaca oleh Seller pemilik warung dan proses backend yang berwenang.
- Buyer dan Guest tidak boleh memperoleh HPP melalui query maupun response API.
- Produk yang pernah digunakan dalam transaksi tidak boleh dihapus permanen; Seller dapat menonaktifkannya.
- Produk yang belum pernah digunakan dalam transaksi dapat dihapus jika tidak melanggar relasi data.
- Produk tidak aktif atau stok habis tetap dapat ditampilkan sebagai produk bermasalah di keranjang, tetapi tidak dapat di-checkout.

### 5.4 Tabel `checkout_groups`

Mewakili satu proses checkout yang dapat menghasilkan beberapa pesanan untuk warung berbeda.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| buyer_id | UUID | FK ke `profiles.id` |
| group_code | TEXT | Kode checkout, UNIQUE |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Ketentuan:
- Satu checkout group dimiliki satu Buyer.
- Satu checkout group dapat memiliki beberapa `orders`.
- Status checkout group tidak disimpan sebagai status terpisah.
- Status kelompok pesanan diturunkan dari status masing-masing `orders`.
- Tidak ada `total_amount` kelompok yang menjadi sumber kebenaran transaksi; total dihitung dari pesanan anak.

### 5.5 Tabel `orders`

Menyimpan satu pesanan untuk satu warung.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| checkout_group_id | UUID | FK ke `checkout_groups.id` |
| store_id | UUID | FK ke `stores.id` |
| buyer_id | UUID | FK ke `profiles.id` |
| order_code | TEXT | Kode pesanan |
| status | TEXT | Status pesanan |
| delivery_method | TEXT | `pickup` atau `delivery` |
| delivery_address | TEXT | Nullable untuk Pickup |
| delivery_latitude | DOUBLE PRECISION | Nullable untuk Pickup |
| delivery_longitude | DOUBLE PRECISION | Nullable untuk Pickup |
| delivery_distance_km | NUMERIC | Snapshot jarak Delivery |
| delivery_fee | NUMERIC | Snapshot biaya Delivery |
| subtotal | NUMERIC | Total harga item |
| total_amount | NUMERIC | Subtotal ditambah biaya Delivery |
| payment_method | TEXT | `cash` |
| payment_status | TEXT | `unpaid` atau `paid` |
| payment_confirmed_by | UUID | Nullable, FK ke `profiles.id` |
| payment_confirmed_at | TIMESTAMPTZ | Nullable |
| cancellation_reason | TEXT | Nullable |
| cancelled_at | TIMESTAMPTZ | Nullable |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Status pesanan yang digunakan:
- `Menunggu Konfirmasi`
- `Diproses`
- `Siap Diambil`
- `Dalam Pengantaran`
- `Selesai`
- `Dibatalkan`

Ketentuan:
- Satu `orders` hanya berisi produk dari satu warung.
- Satu checkout multi-warung menghasilkan satu checkout group dan satu pesanan anak untuk setiap warung yang terlibat.
- Buyer dapat membatalkan satu pesanan anak secara mandiri selama statusnya `Menunggu Konfirmasi`.
- Seller dapat membatalkan pesanan ketika status `Menunggu Konfirmasi` atau `Diproses`, dengan alasan pembatalan wajib dicatat.
- Setelah status `Diproses`, Buyer tidak dapat membatalkan pesanan secara langsung.
- Pesanan Pickup mengikuti alur `Menunggu Konfirmasi → Diproses → Siap Diambil → Selesai`.
- Pesanan Delivery mengikuti alur `Menunggu Konfirmasi → Diproses → Dalam Pengantaran → Selesai`.
- Kedua alur dapat berakhir pada `Dibatalkan` sesuai aturan pembatalan.
- Metode pembayaran hanya `cash`.
- Status pembayaran hanya `unpaid` atau `paid`.
- Pembayaran dikonfirmasi oleh Seller, bukan Buyer.
- `payment_confirmed_by` dan `payment_confirmed_at` harus konsisten dengan `payment_status`.
- Status `Selesai` hanya dapat diberikan setelah pembayaran dikonfirmasi.
- Untuk Pickup, alamat dan koordinat tujuan Delivery tidak diperlukan.
- Biaya dan jarak Delivery disimpan sebagai snapshot agar perubahan tarif warung tidak mengubah transaksi lama.

### 5.6 Tabel `order_items`

Menyimpan rincian produk dalam pesanan beserta snapshot informasi transaksi.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| order_id | UUID | FK ke `orders.id` |
| product_id | UUID | Nullable, FK ke `products.id` |
| product_name_snapshot | TEXT | Nama produk saat transaksi |
| quantity | INTEGER | Harus lebih dari 0 |
| selling_price_snapshot | NUMERIC | Harga jual saat transaksi |
| cost_price_snapshot | NUMERIC | HPP saat transaksi |
| subtotal | NUMERIC | Kuantitas × harga jual snapshot |
| created_at | TIMESTAMPTZ | Waktu pembuatan |

Ketentuan:
- Snapshot nama, harga jual, dan HPP tidak berubah ketika data produk diperbarui.
- `product_id` boleh menjadi NULL jika produk terkait dihapus melalui prosedur yang diizinkan.
- Riwayat transaksi tetap dapat ditampilkan meskipun produk sudah tidak aktif.
- Buyer hanya boleh melihat informasi transaksi yang memang menjadi haknya.
- HPP snapshot hanya boleh diakses Seller pemilik warung dan backend yang berwenang.
- Subtotal item dihitung dari kuantitas dikalikan harga jual snapshot.

### 5.7 Tabel `stock_movements`

Mencatat seluruh perubahan stok agar pergerakan persediaan dapat ditelusuri.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| product_id | UUID | FK ke `products.id` |
| order_id | UUID | Nullable, FK ke `orders.id` |
| movement_type | TEXT | `in`, `out`, `restore`, atau `adjustment` |
| quantity | INTEGER | Harus lebih dari 0 |
| stock_before | INTEGER | Tidak boleh negatif |
| stock_after | INTEGER | Tidak boleh negatif |
| notes | TEXT | Nullable |
| created_by | UUID | FK ke `profiles.id` |
| idempotency_key | TEXT | UNIQUE untuk mencegah pencatatan ganda |
| created_at | TIMESTAMPTZ | Waktu pencatatan |

Ketentuan:
- `out` digunakan untuk pengurangan stok ketika pesanan mulai diproses.
- `restore` digunakan untuk mengembalikan stok akibat pembatalan setelah stok dikurangi.
- `in` digunakan untuk penambahan stok.
- `adjustment` digunakan untuk penyesuaian stok manual.
- Setiap perubahan stok harus disertai pencatatan pergerakan stok dalam transaksi database yang sama.
- Perubahan stok tidak boleh menghasilkan nilai negatif.
- `idempotency_key` mencegah satu operasi stok tercatat lebih dari sekali.
- Perubahan stok pesanan harus dilakukan melalui mekanisme backend/RPC yang tervalidasi.

### 5.8 Tabel `cart_items`

Menyimpan keranjang Buyer di backend.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| buyer_id | UUID | FK ke `profiles.id` |
| product_id | UUID | FK ke `products.id` |
| quantity | INTEGER | Harus lebih dari 0 |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Ketentuan:
- Hanya profil Buyer yang dapat memiliki item keranjang.
- Kombinasi `buyer_id` dan `product_id` harus unik.
- Harga tidak disimpan sebagai harga final dalam keranjang.
- Harga dan stok selalu divalidasi ulang saat checkout.
- Produk nonaktif atau stok habis tetap dapat ditampilkan sebagai item bermasalah, tetapi tidak dapat di-checkout.

### 5.9 Tabel `device_tokens`

Menyimpan token perangkat untuk push notification.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| user_id | UUID | FK ke `profiles.id` |
| fcm_token | TEXT | UNIQUE dan NOT NULL |
| platform | TEXT | `android` atau `ios` |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | Waktu perubahan |

Ketentuan:
- Satu pengguna dapat memiliki beberapa token dari perangkat berbeda.
- Token dapat diperbarui ketika FCM memberikan token baru.
- Pengguna hanya dapat mengelola token miliknya sendiri melalui mekanisme yang aman.
- Token tidak boleh ditampilkan kepada pengguna lain.
- Token yang tidak valid harus dinonaktifkan atau dihapus melalui proses server yang berwenang.

### 5.10 Tabel `notification_events`

Menyimpan antrean dan riwayat event notifikasi.

| Kolom | Tipe | Ketentuan |
|---|---|---|
| id | UUID | Primary key |
| user_id | UUID | FK ke `profiles.id` |
| event_type | TEXT | Jenis event notifikasi |
| reference_id | UUID | Nullable, referensi data terkait |
| payload | JSONB | Data notifikasi yang diperlukan |
| status | TEXT | `pending`, `sent`, atau `failed` |
| retry_count | INTEGER | Default 0, tidak boleh negatif |
| created_at | TIMESTAMPTZ | Waktu pembuatan |
| sent_at | TIMESTAMPTZ | Nullable |

Ketentuan:
- Hanya proses server tepercaya, seperti Supabase Edge Functions atau mekanisme database yang terotorisasi, yang boleh membuat atau memperbarui event.
- Buyer dan Seller tidak boleh membuat, mengubah, atau menghapus event secara langsung.
- Pengguna hanya boleh membaca event miliknya sendiri.
- Seller tidak boleh membaca event pengguna lain.
- Payload tidak boleh menyimpan password, auth token, service key, atau informasi rahasia.
- Pengiriman ulang menggunakan mekanisme retry yang dibatasi.
- Event yang sudah `sent` tidak boleh dibuat ulang hanya karena proses pengiriman dipanggil kembali.

## 6. Relasi Antar Tabel dan Aturan Retensi Data

### 6.1 Relasi Antar Tabel

Relasi utama database Lapakin:

| Relasi | Kardinalitas | Keterangan |
|---|---|---|
| `auth.users` → `profiles` | 1 : 1 | Satu akun Auth memiliki satu profil |
| `profiles` → `stores` | 1 : 0..1 | Satu Seller memiliki maksimal satu warung |
| `stores` → `products` | 1 : N | Satu warung memiliki banyak produk |
| `profiles` (Buyer) → `checkout_groups` | 1 : N | Buyer dapat melakukan banyak checkout |
| `checkout_groups` → `orders` | 1 : N | Satu checkout dapat menghasilkan beberapa pesanan |
| `stores` → `orders` | 1 : N | Satu warung menerima banyak pesanan |
| `orders` → `order_items` | 1 : N | Satu pesanan memiliki banyak item |
| `products` → `order_items` | 1 : N | Produk dapat muncul pada banyak item transaksi |
| `products` → `stock_movements` | 1 : N | Produk memiliki riwayat perubahan stok |
| `profiles` (Buyer) → `cart_items` | 1 : N | Buyer memiliki banyak item keranjang |
| `products` → `cart_items` | 1 : N | Produk dapat berada di keranjang banyak Buyer |
| `profiles` → `device_tokens` | 1 : N | Pengguna dapat memiliki beberapa token perangkat |
| `profiles` → `notification_events` | 1 : N | Pengguna dapat memiliki banyak event notifikasi |

### 6.2 Kebijakan Retensi dan Penghapusan

- Produk yang pernah digunakan dalam transaksi tidak boleh dihapus permanen. Gunakan `is_active = false`.
- Riwayat pesanan dan item transaksi harus tetap tersedia.
- Snapshot nama produk, harga jual, dan HPP harus dipertahankan.
- Akun dengan riwayat transaksi tidak boleh dihapus dengan cara yang menghapus riwayat transaksi.
- Akun yang tidak lagi digunakan dapat dinonaktifkan melalui prosedur yang menjaga integritas data.
- Seller yang masih memiliki pesanan aktif harus menyelesaikan atau menangani pesanan tersebut sebelum penonaktifan.
- Penghapusan akun Auth tidak boleh menyebabkan cascade delete terhadap riwayat transaksi.

**Catatan implementasi:** aturan FK `ON DELETE`, penonaktifan akun, dan penanganan data pribadi harus diuji sebelum fitur penghapusan akun dibuat. Jangan menggunakan cascade delete yang menghilangkan data transaksi.

## 7. Aturan Transaksi dan Proses Bisnis

### 7.1 Multi-Warung Checkout

- Buyer dapat memilih sebagian atau seluruh item dari keranjang.
- Item dikelompokkan berdasarkan warung.
- Satu proses checkout menghasilkan satu `checkout_groups`.
- Setiap warung yang produknya dipilih mendapatkan satu baris `orders`.
- Setiap pesanan memiliki rincian `order_items` sendiri.
- Semua pesanan dalam satu checkout dibuat secara atomik.
- Jika salah satu bagian gagal divalidasi atau disimpan, seluruh transaksi checkout dibatalkan.
- Tidak boleh ada pesanan sebagian yang tercipta tanpa sepengetahuan Buyer.

### 7.2 Validasi Ulang Saat Checkout

Sebelum pesanan dibuat, backend harus memeriksa kembali:

1. Identitas dan role Buyer.
2. Keberadaan serta status aktif produk.
3. Kepemilikan produk terhadap warung.
4. Harga jual terbaru.
5. Jumlah stok terbaru.
6. Jumlah yang diminta Buyer.
7. Ketersediaan metode Pickup atau Delivery.
8. Koordinat dan tarif Delivery jika Delivery dipilih.

Jika harga berubah:
- Buyer harus diberi informasi harga terbaru.
- Buyer harus menyetujui perubahan sebelum checkout dilanjutkan.

Jika stok tidak mencukupi:
- Buyer harus diberi tahu jumlah stok terbaru.
- Buyer harus menyesuaikan atau menghapus item.
- Sistem tidak boleh diam-diam mengurangi jumlah pesanan.

Setelah seluruh validasi berhasil dan Buyer menyetujui perubahan, checkout dapat diproses dalam transaksi database.

### 7.3 Pengelolaan Stok

Stok tidak dikurangi saat Buyer membuat checkout atau ketika pesanan masih `Menunggu Konfirmasi`.

Stok dikurangi secara atomik ketika Seller menerima pesanan dan mengubah status menjadi `Diproses`.

Proses pengurangan stok:
1. Backend memeriksa identitas Seller dan kepemilikan warung.
2. Backend memeriksa status pesanan masih `Menunggu Konfirmasi`.
3. Produk yang terlibat dikunci menggunakan mekanisme row locking seperti `SELECT ... FOR UPDATE`.
4. Penguncian produk dilakukan dalam urutan ID yang konsisten untuk mengurangi risiko deadlock.
5. Backend memeriksa stok terbaru setiap produk.
6. Jika stok tidak cukup, seluruh operasi gagal tanpa mengubah stok maupun status.
7. Jika stok cukup, stok dikurangi dan `stock_movements` dicatat.
8. Status pesanan diubah menjadi `Diproses`.
9. Semua perubahan disimpan dalam satu transaksi database.

Jika satu item gagal diproses, seluruh pengurangan stok untuk pesanan tersebut harus dibatalkan.

### 7.4 Pembatalan Pesanan dan Pengembalian Stok

Buyer:
- Hanya boleh membatalkan pesanan miliknya.
- Hanya dapat membatalkan pesanan saat status `Menunggu Konfirmasi`.
- Pembatalan satu pesanan anak tidak membatalkan pesanan lain dalam checkout group yang sama.

Seller:
- Dapat membatalkan pesanan milik warungnya ketika status `Menunggu Konfirmasi` atau `Diproses`.
- Wajib mengisi alasan pembatalan.
- Tidak boleh membatalkan pesanan yang sudah selesai atau sudah dibatalkan.

Pengembalian stok:
- Jika pesanan dibatalkan sebelum stok dikurangi, stok tidak perlu dikembalikan.
- Jika stok sudah dikurangi, stok harus dikembalikan tepat satu kali.
- Pengembalian stok dan perubahan status harus berada dalam satu transaksi database.
- Gunakan `idempotency_key` untuk mencegah pengembalian stok ganda.
- Jika proses gagal, seluruh perubahan harus rollback.

Kolom `cancellation_reason` dan `cancelled_at` digunakan untuk menyimpan informasi pembatalan.

### 7.5 Status Pesanan

Alur Pickup:

`Menunggu Konfirmasi → Diproses → Siap Diambil → Selesai`

Alur Delivery:

`Menunggu Konfirmasi → Diproses → Dalam Pengantaran → Selesai`

Kedua alur memiliki status akhir alternatif:

`Dibatalkan`

Ketentuan:
- Buyer tidak boleh mengubah status pesanan secara langsung.
- Seller hanya boleh mengubah status pesanan milik warungnya.
- Perubahan status harus mengikuti transisi yang diizinkan.
- Status `Siap Diambil` hanya berlaku untuk Pickup.
- Status `Dalam Pengantaran` hanya berlaku untuk Delivery.
- Status `Selesai` hanya dapat diberikan setelah pembayaran dikonfirmasi.
- Perubahan status dilakukan melalui RPC/backend yang memvalidasi role, kepemilikan, dan status sebelumnya.

### 7.6 Pembayaran Tunai

- Metode pembayaran hanya tunai (`cash`).
- Buyer membayar ketika mengambil pesanan atau ketika pesanan COD diterima.
- Buyer tidak dapat menandai pesanan sebagai sudah dibayar.
- Seller yang berhak mengonfirmasi penerimaan uang.
- Konfirmasi pembayaran hanya dapat dilakukan oleh Seller pemilik warung.
- Pesanan yang sudah dibatalkan tidak dapat dikonfirmasi pembayarannya.
- Pesanan yang sudah dibayar tidak boleh dikonfirmasi ulang.
- Konfirmasi pembayaran menyimpan `payment_confirmed_by` dan `payment_confirmed_at`.
- Konfirmasi pembayaran dilakukan secara atomik melalui RPC/backend.

Konfirmasi pembayaran hanya diperbolehkan ketika status pesanan `Siap Diambil` atau `Dalam Pengantaran`.

### 7.7 Biaya Delivery

- Buyer dapat memilih Pickup atau Delivery.
- Delivery hanya tersedia jika Seller mengaktifkannya.
- Seller harus memiliki koordinat warung valid dan tarif per kilometer yang valid untuk mengaktifkan Delivery.
- Lokasi tujuan dipilih Buyer melalui GPS atau peta.
- Jarak dihitung menggunakan rumus Haversine berdasarkan garis lurus antara koordinat warung dan tujuan.
- Biaya dihitung dari jarak dikalikan tarif per kilometer milik Seller.
- Hasil biaya dibulatkan ke atas ke rupiah penuh.
- Jarak dan biaya yang digunakan saat transaksi disimpan sebagai snapshot pada `orders`.
- Perubahan tarif Seller tidak mengubah pesanan yang sudah dibuat.
- Sistem tidak menyediakan pelacakan kurir secara real-time.

Rumus konseptual:

`Biaya Delivery = pembulatan ke atas (Jarak Haversine × Tarif per Kilometer)`

### 7.8 Laporan Penjualan

Laporan Seller meliputi:
- Omzet.
- Harga pokok penjualan (HPP).
- Laba kotor.
- Jumlah pesanan.
- Jumlah produk terjual.
- Grafik berdasarkan periode.

Ketentuan:
- Hanya pesanan berstatus `Selesai` dan pembayaran berstatus `paid` yang dihitung.
- Pesanan batal, belum selesai, atau belum dikonfirmasi pembayarannya tidak dihitung.
- HPP diambil dari `cost_price_snapshot`, bukan harga modal produk saat ini.
- Laba kotor dihitung berdasarkan snapshot harga jual dan HPP transaksi.
- Seller hanya dapat melihat laporan warung miliknya.
- Informasi HPP dan laba tidak boleh dibocorkan ke Buyer atau Seller lain.

## 8. Keranjang Guest dan Buyer

### 8.1 Keranjang Guest

- Guest dapat melihat katalog dan detail produk.
- Guest dapat menambahkan produk ke keranjang tanpa login.
- Keranjang Guest disimpan secara lokal menggunakan SharedPreferences.
- Guest belum dapat melakukan checkout.
- Ketika Guest memilih checkout, aplikasi meminta login atau registrasi.

### 8.2 Penggabungan Keranjang Setelah Login

Setelah login atau registrasi berhasil:
1. Aplikasi mengambil keranjang lokal Guest.
2. Aplikasi mengambil keranjang Buyer dari Supabase.
3. Item dengan produk yang sama digabung dengan menjumlahkan kuantitas.
4. Item dikelompokkan berdasarkan warung.
5. Aplikasi menyinkronkan hasil penggabungan ke keranjang Buyer.
6. Jika seluruh proses sinkronisasi berhasil, keranjang lokal boleh dikosongkan.
7. Jika sinkronisasi gagal, keranjang lokal harus tetap dipertahankan agar data Guest tidak hilang.

### 8.3 Validasi Keranjang

- Produk nonaktif atau stok habis tetap dapat ditampilkan sebagai item bermasalah.
- Harga terbaru harus diambil dari database saat checkout.
- Stok harus divalidasi ulang saat checkout.
- Hanya item yang dipilih dan berhasil dipesan yang dihapus dari keranjang.
- Item yang tidak dipilih atau gagal diproses tetap berada di keranjang.

## 9. Keamanan dan Row Level Security (RLS)

Semua tabel yang dapat diakses melalui Supabase API harus memiliki kebijakan RLS yang sesuai.

### 9.1 Matriks Akses

| Data | Guest | Buyer | Seller |
|---|---|---|---|
| Katalog produk aktif | Baca publik | Baca | Baca |
| Profil sendiri | Tidak ada | Baca/ubah data yang diizinkan | Baca/ubah data yang diizinkan |
| Profil pengguna lain | Tidak ada | Tidak ada | Tidak ada |
| Data warung | Baca informasi publik | Baca informasi publik | Kelola warung sendiri |
| Produk | Baca produk aktif | Baca produk aktif | Kelola produk warung sendiri |
| HPP produk | Tidak ada | Tidak ada | Baca milik sendiri |
| Keranjang | Lokal | Kelola milik sendiri | Tidak ada |
| Checkout dan pesanan | Tidak ada | Kelola sesuai hak Buyer | Baca dan proses pesanan warung sendiri |
| Item transaksi | Tidak ada | Baca pesanan sendiri | Baca pesanan warung sendiri |
| Pergerakan stok | Tidak ada | Tidak ada | Baca data warung sendiri |
| Token perangkat | Tidak ada | Kelola milik sendiri melalui mekanisme aman | Kelola milik sendiri melalui mekanisme aman |
| Event notifikasi | Tidak ada | Baca milik sendiri | Baca milik sendiri |

### 9.2 Aturan Keamanan Tambahan

- Seller tidak boleh membaca atau mengubah data warung Seller lain.
- Buyer tidak boleh membaca pesanan Buyer lain.
- Guest hanya boleh membaca katalog publik.
- Buyer tidak boleh mengubah HPP.
- Buyer tidak boleh mengubah stok.
- Buyer tidak boleh mengubah status pesanan secara langsung.
- Buyer tidak boleh mengonfirmasi pembayaran sendiri.
- Seller tidak boleh mengubah data pesanan milik warung lain.
- Seller hanya dapat melihat HPP dan laporan keuangan warungnya sendiri.
- `notification_events` hanya dapat dibuat dan diperbarui oleh proses server tepercaya.
- Pengguna hanya dapat membaca event notifikasinya sendiri.
- Service role key, FCM credential, dan secret lainnya hanya boleh berada di lingkungan server, tidak di aplikasi Flutter maupun repository GitHub.

Operasi sensitif harus menggunakan RPC atau mekanisme backend yang memvalidasi identitas, role, kepemilikan, dan kondisi data terkini.

## 10. Database RPC dan Operasi Sensitif

Operasi yang mengubah transaksi, stok, pembayaran, dan notifikasi harus dijalankan melalui fungsi database (RPC) atau proses backend tepercaya. Aplikasi Flutter tidak boleh mengubah data sensitif dengan query langsung tanpa validasi server.

### 10.1 RPC Checkout

Tanggung jawab:
- Memastikan pemanggil adalah Buyer.
- Memvalidasi produk aktif dan warung terkait.
- Memvalidasi harga dan stok terbaru.
- Memastikan item yang dipilih valid.
- Memvalidasi metode Pickup atau Delivery.
- Memvalidasi lokasi dan biaya Delivery jika dipilih.
- Membuat satu `checkout_groups`.
- Membuat satu `orders` untuk setiap warung.
- Membuat `order_items` dengan snapshot harga dan nama produk.
- Menjalankan seluruh proses dalam satu transaksi atomik.
- Tidak mengurangi stok saat checkout.

Jika validasi gagal, seluruh transaksi checkout harus rollback.

### 10.2 RPC Penerimaan Pesanan dan Pengurangan Stok

Tanggung jawab:
- Memastikan pemanggil adalah Seller pemilik warung.
- Memastikan status pesanan masih `Menunggu Konfirmasi`.
- Mengunci baris produk yang terkait sebelum memeriksa stok.
- Memeriksa stok terbaru.
- Mengurangi stok sesuai kuantitas pesanan.
- Mencatat `stock_movements`.
- Mengubah status menjadi `Diproses`.
- Menyimpan seluruh perubahan dalam satu transaksi.

Jika stok tidak cukup atau operasi gagal, tidak boleh ada pengurangan stok maupun perubahan status yang tersimpan sebagian.

### 10.3 RPC Pembatalan Pesanan

Tanggung jawab:
- Memvalidasi identitas pemanggil.
- Memvalidasi role dan kepemilikan pesanan.
- Memvalidasi status pesanan.
- Memastikan Buyer hanya membatalkan pesanan sendiri pada status `Menunggu Konfirmasi`.
- Memastikan Seller hanya membatalkan pesanan warung sendiri pada status `Menunggu Konfirmasi` atau `Diproses`.
- Memastikan alasan pembatalan Seller dicatat.
- Mengembalikan stok jika sebelumnya sudah dikurangi.
- Mencegah pengembalian stok ganda menggunakan idempotency key.
- Mengubah status menjadi `Dibatalkan`.
- Menjalankan seluruh perubahan dalam satu transaksi.

### 10.4 RPC Konfirmasi Pembayaran

Tanggung jawab:
- Memastikan pemanggil adalah Seller pemilik warung.
- Memastikan pesanan tidak dibatalkan.
- Memastikan status pesanan `Siap Diambil` atau `Dalam Pengantaran`.
- Memastikan pembayaran belum dikonfirmasi.
- Mengubah `payment_status` menjadi `paid`.
- Menyimpan `payment_confirmed_by` dan `payment_confirmed_at`.
- Melakukan perubahan secara atomik.

Buyer tidak boleh memanggil operasi yang dapat mengubah status pembayaran menjadi `paid`.

### 10.5 RPC Perubahan Status Pesanan

Tanggung jawab:
- Memvalidasi Seller pemilik warung.
- Memvalidasi status sebelumnya.
- Memvalidasi status tujuan.
- Memastikan metode Delivery sesuai dengan status `Dalam Pengantaran`.
- Memastikan metode Pickup sesuai dengan status `Siap Diambil`.
- Memastikan pembayaran sudah dikonfirmasi sebelum status `Selesai`.
- Menolak transisi status yang tidak diperbolehkan.

### 10.6 RPC dan Proses Notifikasi

Operasi notifikasi harus:
- Memastikan event berasal dari perubahan data yang sah.
- Membuat event melalui proses server tepercaya.
- Memastikan `user_id` merupakan penerima yang benar.
- Menyimpan payload seminimal mungkin.
- Mencegah pengiriman ganda.
- Mengatur retry secara terbatas.
- Tidak mengubah status pesanan atau stok hanya karena notifikasi dikirim.

**Catatan implementasi:** nama fungsi, parameter, return type, dan strategi error response ditentukan saat migration dibuat. Semua fungsi harus memiliki pemeriksaan otorisasi, bukan hanya mengandalkan RLS pada aplikasi.

## 11. Trigger Database

Trigger digunakan untuk kebutuhan otomatis yang konsisten dan tidak menggantikan operasi transaksi utama.

Trigger yang direncanakan:

1. **Profile creation trigger**
   - Membuat `profiles` setelah akun Auth berhasil dibuat.
   - Mengambil identitas dan role sesuai proses registrasi yang tervalidasi.
   - Mencegah profil ganda.

2. **Updated-at trigger**
   - Memperbarui `updated_at` pada tabel yang memilikinya ketika data berubah.

3. **Order item snapshot protection**
   - Melindungi snapshot transaksi dari perubahan yang tidak sah.
   - Snapshot tidak boleh ikut berubah ketika data produk diperbarui.

Aturan penting:
- Pengurangan stok tidak dilakukan melalui trigger tersembunyi.
- Pengembalian stok tidak dilakukan melalui trigger tersembunyi.
- Konfirmasi pembayaran tidak dilakukan melalui trigger tersembunyi.
- Perubahan status pesanan dilakukan melalui RPC yang tervalidasi.
- Pembuatan dan pengiriman event notifikasi dilakukan melalui mekanisme server tepercaya.

## 12. Supabase Storage

Supabase Storage digunakan untuk menyimpan foto produk.

Rancangan awal:
- Bucket yang diusulkan: `product-images`.
- Foto produk dapat dibaca publik untuk kebutuhan katalog.
- Upload, penggantian, dan penghapusan foto hanya dapat dilakukan Seller pemilik produk/warung melalui kebijakan yang tervalidasi.
- Path penyimpanan foto harus dapat mengidentifikasi pemilik warung dan produk.
- URL foto disimpan pada `products.image_url`.
- Foto yang gagal diunggah tidak boleh menghasilkan data produk dengan URL yang tidak valid.

**Catatan implementasi:** nama bucket `product-images`, batas ukuran 5 MB, serta format JPG/JPEG/PNG merupakan konfigurasi teknis awal yang perlu diperiksa saat pembuatan Storage. Konfigurasi tersebut bukan perubahan terhadap aturan bisnis yang telah disepakati.

Alur upload:
1. Seller memilih foto dari kamera atau galeri.
2. Aplikasi memeriksa format dan ukuran file.
3. Aplikasi mengunggah foto ke bucket.
4. Backend/Storage memvalidasi identitas dan hak akses Seller.
5. Setelah upload berhasil, URL/path disimpan ke data produk.
6. Jika penyimpanan data produk gagal setelah upload, file sementara perlu dibersihkan agar tidak menjadi file yatim.
7. Saat foto diganti, file lama hanya dihapus setelah foto baru dan perubahan data berhasil disimpan.

## 13. Push Notification dan FCM

Arsitektur notifikasi menggunakan:

`Flutter App → Supabase Database → Edge Function → Firebase Cloud Messaging → Perangkat Pengguna`

Alur:
1. Aplikasi memperoleh FCM token dari perangkat.
2. Token disimpan atau diperbarui pada `device_tokens`.
3. Perubahan transaksi yang sah menghasilkan event notifikasi melalui proses server tepercaya.
4. Event disimpan dalam `notification_events`.
5. Supabase Edge Function memproses event setelah transaksi database berhasil commit.
6. Edge Function mengambil token penerima yang sesuai.
7. Edge Function mengirim notifikasi melalui FCM.
8. Hasil pengiriman dicatat sebagai `sent` atau `failed`.
9. Kegagalan pengiriman dapat dicoba ulang dengan batas retry.
10. Token yang sudah tidak valid dinonaktifkan atau dihapus melalui proses server.

Ketentuan:
- FCM credential dan service account hanya disimpan sebagai secret di lingkungan server.
- Tidak ada service key atau secret di aplikasi Flutter.
- Buyer hanya menerima notifikasi yang ditujukan kepada dirinya.
- Seller hanya menerima notifikasi terkait warung dan pesanan miliknya.
- Kegagalan push notification tidak membatalkan transaksi database.
- Notifikasi tidak boleh menjadi sumber kebenaran status pesanan.
- Status pesanan tetap diambil dari database.

## 14. Supabase CLI dan SQL Migrations

Perubahan struktur database, RLS, RPC, trigger, dan Storage harus dikelola menggunakan Supabase CLI dan SQL migrations.

Struktur:

```text
supabase/
├── config.toml
└── migrations/
    ├── <timestamp>_create_profiles.sql
    ├── <timestamp>_create_stores_products.sql
    ├── <timestamp>_create_orders.sql
    ├── <timestamp>_create_cart_and_stock.sql
    ├── <timestamp>_create_rls_policies.sql
    ├── <timestamp>_create_transaction_rpcs.sql
    └── <timestamp>_create_notification_system.sql
```

Ketentuan:
- Setiap perubahan database dibuat sebagai migration baru.
- Migration yang sudah diterapkan tidak boleh diedit atau ditulis ulang untuk mengubah sejarah.
- Perubahan berikutnya harus dibuat dalam migration baru.
- Migration harus diuji di lingkungan development sebelum digunakan pada lingkungan produksi.
- RLS, policy, RPC, trigger, dan konfigurasi Storage harus tercatat dalam repository.
- Tidak boleh memasukkan password, service role key, atau secret ke file migration.
- Perubahan schema harus dikoordinasikan dengan seluruh anggota yang menggunakan tabel terkait.

## 15. Indeks dan Constraint

Constraint database wajib menjaga integritas data, meskipun aplikasi mengirimkan request yang tidak valid.

Constraint yang harus diterapkan:
- Role hanya `buyer` atau `seller`.
- Satu Seller maksimal memiliki satu warung.
- Harga jual lebih dari nol.
- HPP tidak negatif.
- Stok dan minimum stok tidak negatif.
- Kuantitas item pesanan dan keranjang lebih dari nol.
- Status pesanan hanya nilai yang diizinkan.
- Metode pengiriman hanya `pickup` atau `delivery`.
- Metode pembayaran hanya `cash`.
- Status pembayaran hanya `unpaid` atau `paid`.
- Data konfirmasi pembayaran harus konsisten.
- Produk yang digunakan transaksi harus mempertahankan snapshot.
- Pergerakan stok hanya menggunakan tipe yang diizinkan.
- Kuantitas pergerakan stok harus positif.
- Stok sebelum dan sesudah perubahan tidak negatif.
- `idempotency_key` harus unik.
- Kombinasi Buyer dan produk dalam keranjang harus unik.
- Retry notifikasi tidak boleh negatif.

Indeks perlu dipertimbangkan pada:
- `stores.owner_id`
- `products.store_id`
- `products.is_active`
- `checkout_groups.buyer_id`
- `orders.checkout_group_id`
- `orders.store_id`
- `orders.buyer_id`
- `orders.status`
- `order_items.order_id`
- `stock_movements.product_id`
- `cart_items.buyer_id`
- `device_tokens.user_id`
- `notification_events.user_id`
- `notification_events.status`

Indeks dan constraint final ditentukan berdasarkan query aktual dan hasil pengujian.

## 16. Kontrak Integrasi Antaranggota

Agar pekerjaan lima anggota dapat digabungkan, kontrak berikut harus dipatuhi:

### 16.1 Kontrak Auth dan Profil

- Auth menggunakan Supabase Auth.
- `profiles.id` sama dengan `auth.users.id`.
- Role hanya `buyer` atau `seller`.
- Modul lain mengambil profil dan role dari sumber data yang konsisten.
- Modul lain tidak boleh membuat profil atau menetapkan role sendiri.

### 16.2 Kontrak Produk dan Warung

- Produk selalu memiliki `store_id`.
- Data warung dan produk hanya dapat dikelola Seller pemilik.
- Marketplace membaca katalog publik.
- HPP tidak boleh dikirim ke UI Buyer atau Guest.
- Status aktif produk menjadi acuan kelayakan checkout.

### 16.3 Kontrak Keranjang dan Checkout

- Keranjang Guest berasal dari penyimpanan lokal.
- Keranjang Buyer berasal dari `cart_items`.
- Penggabungan dilakukan setelah autentikasi berhasil.
- Checkout hanya mengirim item yang dipilih.
- Backend menjadi sumber validasi harga, stok, dan kepemilikan produk.
- Checkout menghasilkan satu group dan pesanan anak per warung.

### 16.4 Kontrak Pesanan dan Stok

- Checkout tidak mengurangi stok.
- Status `Diproses` menandai proses penerimaan Seller dan pengurangan stok atomik.
- Perubahan stok harus dicatat dalam `stock_movements`.
- Pembatalan setelah pengurangan stok harus mengembalikan stok tepat satu kali.
- Perubahan status pesanan dilakukan melalui RPC/backend.
- Buyer dan Seller hanya boleh melakukan tindakan sesuai hak masing-masing.

### 16.5 Kontrak Pembayaran dan Laporan

- Pembayaran hanya tunai.
- Seller mengonfirmasi pembayaran.
- Buyer tidak boleh mengubah status pembayaran.
- Laporan hanya menghitung pesanan `Selesai` dan `paid`.
- HPP dan laba menggunakan snapshot transaksi.
- Data laporan hanya tersedia bagi Seller pemilik warung.

### 16.6 Kontrak Lokasi dan Delivery

- Koordinat warung berasal dari pengaturan Seller.
- Koordinat tujuan berasal dari pilihan Buyer.
- Delivery hanya tersedia jika Seller mengaktifkannya.
- Biaya dihitung menggunakan jarak garis lurus dan tarif Seller.
- Jarak dan biaya disimpan pada pesanan sebagai snapshot.
- Pickup tidak membutuhkan koordinat tujuan.

## 17. Catatan Implementasi dan Hal yang Perlu Divalidasi

Keputusan bisnis yang telah disetujui seluruh anggota tidak boleh diubah sepihak saat implementasi.

Detail teknis berikut perlu dipastikan melalui migration, pengujian, dan integrasi:
- Tipe data final untuk nilai uang dan jarak.
- Format kode checkout dan kode pesanan.
- Nama dan parameter setiap RPC.
- Detail kebijakan FK dan penonaktifan akun.
- Format path Storage dan konfigurasi bucket final.
- Format event dan payload notifikasi.
- Strategi penanganan error serta response antarfitur.
- Strategi pengujian transaksi bersamaan.
- Indeks berdasarkan query aktual.
- Penanganan kegagalan jaringan dan sinkronisasi keranjang.

Jika ditemukan konflik dengan keputusan bisnis yang telah disetujui, hentikan bagian implementasi yang terdampak dan bawa masalahnya untuk dibahas bersama kelompok. Jangan diam-diam mengubah aturan bisnis.

## 18. Pengujian Wajib

Pengujian dilakukan bertahap melalui unit test, integration test, dan pengujian langsung di HP Android.

Skenario penting:
1. Buyer tidak dapat membuka data pesanan Buyer lain.
2. Seller tidak dapat membaca atau mengubah produk dan pesanan warung lain.
3. Buyer tidak dapat mengubah HPP atau stok.
4. Guest dapat browsing dan menyimpan keranjang lokal tanpa login.
5. Keranjang Guest berhasil digabung setelah login.
6. Keranjang lokal tidak hilang ketika sinkronisasi gagal.
7. Checkout multi-warung menghasilkan satu group dan pesanan anak yang sesuai.
8. Checkout gagal seluruhnya ketika satu item tidak valid.
9. Harga berubah dan Buyer harus menyetujui harga terbaru.
10. Stok tidak cukup menyebabkan checkout atau penerimaan pesanan gagal sesuai tahapnya.
11. Stok tidak dikurangi sebelum Seller memproses pesanan.
12. Penerimaan pesanan mengurangi stok tepat satu kali.
13. Pembatalan setelah pengurangan stok mengembalikan stok tepat satu kali.
14. Buyer tidak dapat membatalkan pesanan setelah masuk `Diproses`.
15. Seller tidak dapat mengonfirmasi pembayaran pesanan warung lain.
16. Buyer tidak dapat menandai pesanan sebagai `paid`.
17. Pesanan belum selesai atau belum dibayar tidak masuk laporan.
18. Delivery tidak tersedia jika Seller belum mengaktifkannya.
19. Foto produk tidak dapat diunggah atau diubah oleh Seller lain.
20. Kegagalan FCM tidak membatalkan transaksi.
21. Notifikasi pengguna tidak dapat dibaca oleh pengguna lain.

Skenario negatif minimal tiga kasus harus didokumentasikan dan benar-benar diuji. Jangan menyatakan pengujian berhasil sebelum ada bukti hasil pengujian.

## 19. Status Dokumen dan Persetujuan Kelompok

Dokumen ini mencatat rancangan arsitektur dan kontrak teknis berdasarkan diskusi yang telah disetujui oleh seluruh lima anggota kelompok pada 17 Desember 2026.

Nama anggota:
1. Md. Pradiptha Pradnyaswari
2. Kadek Ayu Aulia
3. I Gusti Ayu Putu Jelantik
4. Kadek Martini Aristianti
5. Gede Rio Virgiawan Saputra

Dokumen ini menjadi acuan bersama dalam pembagian dan integrasi implementasi Lapakin.

Persetujuan atas rancangan tidak berarti seluruh fitur sudah selesai dibuat atau diuji. Setiap implementasi tetap harus:
- Mengikuti `docs/PRD.md`.
- Mengikuti aturan `AGENTS.md`.
- Menggunakan task ID dalam `docs/TASKS.md`.
- Dicatat dalam AI-log sesuai aturan.
- Diperiksa dan dipahami oleh anggota yang mengerjakan.
- Diuji sebelum dinyatakan selesai.

Perubahan arsitektur harus dicatat melalui perubahan dokumen dan SQL migration yang sesuai, serta dikoordinasikan dengan anggota kelompok.
