# TASKS — LAPAKIN

**Status:** Rancangan awal pembagian tugas yang disusun oleh ketua kelompok. Pembagian tugas, ruang lingkup file, dependensi, dan kriteria pengujian perlu ditinjau serta disepakati oleh seluruh anggota kelompok sebelum implementasi dimulai.

## 1. Aturan Task

1. Setiap task memiliki satu penanggung jawab utama.
2. Pembagian anggota di bawah merupakan usulan awal dan belum menjadi keputusan final kelompok.
3. Task hanya dapat dimulai jika dependensi dan kontrak integrasi yang diperlukan sudah disepakati dan tersedia.
4. Setiap task dikerjakan secara bertahap dan tidak mengambil alih tanggung jawab modul anggota lain.
5. File yang tercantum merupakan rencana file yang akan dibuat atau diubah, bukan berarti file tersebut sudah tersedia.
6. Perubahan kontrak model, database, repository, atau status pesanan harus dikoordinasikan dengan anggota terkait.
7. Setiap task wajib memiliki bukti pengujian dan catatan AI Log.
8. Status awal seluruh task adalah `TODO`.

## 2. Anggota 1 — Auth, Role, Profil, dan Navigasi

### T01 — Supabase Auth
**Ruang lingkup file:**
- `lib/core/config/supabase_config.dart`
- `lib/repositories/auth_repository.dart`
- `lib/providers/auth_provider.dart`
- `lib/screens/auth/login_screen.dart`

**Hasil yang diharapkan:** Pengguna dapat login dan logout melalui Supabase Auth.

**Kriteria pengujian:**
- Login dengan akun valid berhasil.
- Login dengan kredensial salah menampilkan pesan kesalahan.
- Koneksi gagal ditangani tanpa aplikasi crash.
- Logout mengakhiri sesi pengguna.
- Status autentikasi dapat diketahui oleh aplikasi.

**Dependensi:** Konfigurasi Supabase dan kontrak autentikasi.

### T02 — Registrasi Buyer/Seller

**Ruang lingkup file:**
- `lib/screens/auth/register_screen.dart`
- `lib/repositories/auth_repository.dart`
- `lib/providers/auth_provider.dart`
- `lib/models/profile.dart`
- Backend Supabase: migration dan trigger pembuatan profil jika menjadi tanggung jawab task ini.

**Hasil yang diharapkan:** Pengguna dapat mendaftar sebagai Buyer atau Seller. Pilihan role saat registrasi disimpan pada profil yang dibuat melalui mekanisme backend tepercaya.

**Kriteria pengujian:**
- Registrasi Buyer menghasilkan profil dengan role `buyer`.
- Registrasi Seller menghasilkan profil dengan role `seller`.
- Seller dapat mendaftar tanpa persetujuan Admin.
- Satu akun Seller hanya dapat memiliki satu warung.
- Validasi input dan email yang sudah digunakan ditangani.
- Profil dibuat otomatis setelah akun Auth berhasil dibuat melalui trigger database.
- Jika pembuatan profil gagal, proses registrasi tidak menghasilkan akun tanpa profil.
- Pengguna tidak dapat mengubah role sendiri melalui UI maupun pembaruan data profil biasa.

**Dependensi:** T01, kontrak tabel `profiles`, migration dan trigger pembuatan profil, serta kebijakan RLS profil.

### T03 — Profil Pengguna
**Ruang lingkup file:**
- `lib/screens/buyer/profile_screen.dart`
- `lib/repositories/profile_repository.dart`
- `lib/providers/profile_provider.dart`
- `lib/models/profile.dart`

**Hasil yang diharapkan:** Buyer dapat melihat dan memperbarui informasi profil miliknya.

**Kriteria pengujian:**
- Profil pengguna yang login ditampilkan dengan benar.
- Perubahan profil tersimpan dan dapat dibaca kembali.
- Validasi data tidak valid ditampilkan.
- Pengguna tidak dapat membaca atau mengubah profil pengguna lain.

**Dependensi:** T01, T02, dan kontrak tabel profil.

### T04 — Role dan Navigasi
**Ruang lingkup file:**
- `lib/main.dart`
- `lib/core/`
- `lib/providers/auth_provider.dart`
- `lib/screens/`

**Hasil yang diharapkan:** Guest, Buyer, dan Seller diarahkan ke halaman sesuai hak aksesnya.

**Kriteria pengujian:**
- Guest dapat membuka katalog.
- Guest yang melakukan checkout diarahkan ke login/registrasi.
- Buyer diarahkan ke area Buyer.
- Seller diarahkan ke area Seller.
- Pengguna tidak dapat mengakses halaman role lain hanya dengan navigasi UI.
- Sesi yang berakhir ditangani dengan benar.

**Dependensi:** T01–T03 dan kontrak role serta navigasi.

## 3. Anggota 2 — Marketplace dan Keranjang

### T05 — Etalase Multi-Warung

**Ruang lingkup file:**
- `lib/screens/buyer/storefront/storefront_screen.dart`
- `lib/repositories/store_repository.dart`
- `lib/providers/store_provider.dart`
- `lib/models/store.dart`
- Backend Supabase: migration tabel `stores` dan kebijakan akses katalog publik sesuai pembagian tanggung jawab database.

**Hasil yang diharapkan:** Guest dan Buyer dapat melihat daftar warung yang tersedia untuk transaksi tanpa harus login.

**Kriteria pengujian:**
- Daftar warung tersedia ditampilkan dari backend.
- Hanya warung dengan `is_active = true` yang ditawarkan untuk transaksi baru.
- Warung yang dinonaktifkan tidak dapat menerima pesanan baru.
- Penonaktifan warung tidak menghapus riwayat transaksi.
- Loading, data kosong, dan kesalahan jaringan ditangani.
- Katalog dapat diakses tanpa login sesuai kebijakan akses publik.

**Dependensi:** Kontrak model `stores`, relasi `stores.owner_id` dengan `profiles.id`, migration tabel `stores`, RLS katalog publik, dan aturan kepemilikan warung.

### T06 — Detail Warung dan Produk
**Ruang lingkup file:**
- `lib/screens/buyer/storefront/store_detail_screen.dart`
- `lib/screens/buyer/storefront/product_detail_screen.dart`
- `lib/repositories/store_repository.dart`
- `lib/repositories/product_repository.dart`
- `lib/providers/store_provider.dart`
- `lib/providers/product_provider.dart`
- `lib/models/store.dart`
- `lib/models/product.dart`

**Hasil yang diharapkan:** Pengguna dapat melihat detail warung dan produk beserta harga jual dan ketersediaannya.

**Kriteria pengujian:**
- Detail warung dan produk sesuai data backend.
- Harga jual dan stok ditampilkan dengan benar.
- Harga modal tidak terlihat oleh Guest atau Buyer.
- Produk tidak tersedia ditandai dengan benar.
- Produk atau warung yang tidak ditemukan ditangani.

**Dependensi:** T05 dan kontrak model product/store.

### T07 — Pencarian dan Filter
**Ruang lingkup file:**
- `lib/screens/buyer/storefront/`
- `lib/providers/product_provider.dart`
- `lib/repositories/product_repository.dart`

**Hasil yang diharapkan:** Pengguna dapat mencari dan menyaring produk.

**Kriteria pengujian:**
- Pencarian berdasarkan nama produk menghasilkan hasil yang sesuai.
- Filter yang tersedia bekerja sesuai kriteria.
- Hasil kosong ditampilkan dengan jelas.
- Perubahan pencarian tidak menyebabkan aplikasi crash.
- Data hasil pencarian tetap mengikuti aturan akses katalog.

**Dependensi:** T05, T06, dan kontrak pencarian/filter.

### T08 — Keranjang Lokal Multi-Warung

**Ruang lingkup file:**
- `lib/screens/buyer/cart/cart_screen.dart`
- `lib/models/cart_item.dart`
- `lib/repositories/cart_repository.dart`
- `lib/providers/cart_provider.dart`
- `lib/core/services/local_cart_service.dart` (jika diperlukan)

**Hasil yang diharapkan:** Guest dan Buyer dapat mengelola keranjang multi-warung. Keranjang Guest disimpan secara lokal menggunakan SharedPreferences, sedangkan keranjang Buyer disimpan di Supabase.

**Kriteria pengujian:**
- Guest dapat menambahkan, mengubah jumlah, dan menghapus produk.
- Item dari beberapa warung dapat berada dalam satu keranjang dan dikelompokkan berdasarkan warung.
- Guest dapat memilih sebagian item untuk checkout.
- Keranjang Guest tetap tersedia setelah aplikasi ditutup dan dibuka kembali.
- Setelah login atau registrasi berhasil, keranjang lokal digabungkan dengan keranjang Buyer.
- Kuantitas produk yang sama dari kedua keranjang dijumlahkan.
- Keranjang lokal hanya dibersihkan setelah seluruh proses sinkronisasi berhasil.
- Jika sinkronisasi gagal, keranjang lokal tetap dipertahankan.
- Produk tidak aktif atau stok tidak mencukupi tetap dapat ditampilkan sebagai item bermasalah, tetapi tidak boleh lolos checkout.
- Stok dan harga terbaru divalidasi kembali saat checkout.

**Dependensi:** T05, T06, T09, kontrak model cart/product/store, serta mekanisme SharedPreferences dan sinkronisasi keranjang.

## 4. Anggota 3 — Checkout dan Buyer Orders

### T09 — Checkout Multi-Warung
**Ruang lingkup file:**
- `lib/screens/buyer/checkout/checkout_screen.dart`
- `lib/models/checkout_group.dart`
- `lib/repositories/checkout_repository.dart`
- `lib/providers/checkout_provider.dart`

**Hasil yang diharapkan:** Buyer dapat checkout item terpilih dari beberapa warung dalam satu kelompok checkout yang menghasilkan pesanan terpisah untuk setiap warung.

**Kriteria pengujian:**
- Buyer dapat memilih sebagian item keranjang.
- Harga dan stok diperiksa ulang sebelum pesanan dibuat.
- Perubahan harga atau stok tidak sesuai diberitahukan kepada Buyer.
- Satu checkout menghasilkan kelompok checkout dan pesanan per warung.
- Kegagalan transaksi tidak menghasilkan pesanan parsial atau data tidak konsisten.
- Item keranjang hanya dihapus setelah checkout berhasil; item yang tidak dipilih tetap ada.

**Dependensi:** T08, kontrak checkout group/order, serta mekanisme transaksi atomik backend.

### T10 — Pickup, Delivery, dan Pembayaran

**Ruang lingkup file:**
- `lib/screens/buyer/checkout/`
- `lib/models/order.dart`
- `lib/providers/checkout_provider.dart`
- `lib/repositories/checkout_repository.dart`

**Hasil yang diharapkan:** Buyer dapat memilih Pickup atau Delivery sesuai ketersediaan layanan warung. Pembayaran menggunakan tunai, dengan konfirmasi penerimaan pembayaran dilakukan oleh Seller.

**Kriteria pengujian:**
- Pickup tersedia sebagai pilihan pemenuhan pesanan.
- Delivery hanya tersedia jika Seller mengaktifkan layanan Delivery.
- Delivery tidak dapat dipilih jika koordinat warung atau tarif per kilometer belum valid.
- Buyer dapat memilih metode pemenuhan untuk masing-masing pesanan warung dalam satu checkout multi-warung.
- Ongkir dihitung menggunakan jarak garis lurus Haversine dikalikan tarif per kilometer milik Seller, kemudian dibulatkan ke atas hingga rupiah penuh.
- Jarak dan ongkir disimpan sebagai snapshot pada pesanan.
- Pembayaran hanya menggunakan tunai, termasuk pembayaran saat pengambilan atau COD.
- Buyer tidak dapat menandai pesanan sebagai sudah dibayar.
- Seller hanya dapat mengonfirmasi pembayaran untuk pesanan warung miliknya.
- Pesanan tidak dapat berstatus `Selesai` sebelum pembayaran dikonfirmasi Seller.
- Perubahan metode, ongkir, dan total pesanan ditampilkan dengan benar sebelum Buyer mengonfirmasi checkout.

**Dependensi:** T09, T11, T14, kontrak order, pengaturan Delivery Seller, mekanisme perhitungan ongkir, dan RPC pembayaran.

### T11 — Lokasi dan Peta
**Ruang lingkup file:**
- `lib/screens/buyer/checkout/delivery_location_screen.dart`
- `lib/core/services/location_service.dart`
- `lib/providers/checkout_provider.dart`

**Hasil yang diharapkan:** Buyer dapat menentukan lokasi tujuan Delivery melalui GPS atau pemilihan lokasi pada peta.

**Kriteria pengujian:**
- Lokasi dapat diperoleh jika izin GPS diberikan.
- Penolakan izin dan GPS tidak aktif ditangani.
- Buyer dapat memilih lokasi melalui peta.
- Lokasi terpilih dapat diteruskan ke proses checkout.
- Kegagalan mendapatkan lokasi tidak menyebabkan aplikasi crash.

**Dependensi:** T10, kontrak koordinat, serta keputusan teknologi peta.

### T12 — Riwayat dan Detail Pesanan Buyer
**Ruang lingkup file:**
- `lib/screens/buyer/orders/order_history_screen.dart`
- `lib/screens/buyer/orders/order_detail_screen.dart`
- `lib/models/order.dart`
- `lib/repositories/order_repository.dart`
- `lib/providers/order_provider.dart`

**Hasil yang diharapkan:** Buyer dapat melihat riwayat, detail, dan status setiap pesanan.

**Kriteria pengujian:**
- Buyer hanya melihat pesanan miliknya.
- Detail pesanan menampilkan warung dan item yang benar.
- Status pesanan diperbarui sesuai backend.
- Buyer dapat membatalkan satu pesanan warung secara mandiri ketika status masih Menunggu Konfirmasi.
- Pembatalan satu pesanan tidak membatalkan pesanan warung lain dalam kelompok checkout.
- Pembatalan langsung ditolak setelah pesanan berstatus Diproses atau lebih lanjut.

**Dependensi:** T09, kontrak order/status, dan aturan pembatalan yang disepakati.

## 5. Anggota 4 — Dashboard dan Manajemen Warung

### T13 — Dashboard dan Profil Warung
**Ruang lingkup file:**
- `lib/screens/seller/dashboard/seller_dashboard_screen.dart`
- `lib/screens/seller/store/store_profile_screen.dart`
- `lib/repositories/store_repository.dart`
- `lib/providers/store_provider.dart`

**Hasil yang diharapkan:** Seller dapat melihat dashboard dan mengelola informasi warung miliknya.

**Kriteria pengujian:**
- Dashboard hanya menampilkan data warung milik Seller yang login.
- Seller dapat membuat warung jika belum memiliki warung.
- Seller dapat memperbarui informasi warung.
- Satu Seller tidak dapat membuat atau memiliki warung kedua.
- Seller tidak dapat mengelola warung milik pengguna lain.

**Dependensi:** T01, T02, model store, dan aturan kepemilikan warung.

### T14 — Pengaturan Delivery dan Lokasi Warung

**Ruang lingkup file:**
- `lib/screens/seller/store/store_settings_screen.dart`
- `lib/core/services/location_service.dart`
- `lib/repositories/store_repository.dart`
- `lib/providers/store_provider.dart`

**Hasil yang diharapkan:** Seller dapat mengatur layanan Delivery, menentukan koordinat warung, dan menetapkan tarif per kilometer. Pickup tetap tersedia sebagai pilihan pemenuhan pesanan.

**Kriteria pengujian:**
- Seller dapat mengaktifkan atau menonaktifkan Delivery.
- Delivery secara default dalam keadaan nonaktif.
- Seller dapat menentukan lokasi warung menggunakan GPS atau pemilihan lokasi pada peta.
- Koordinat warung dapat disimpan dan ditampilkan kembali.
- Seller dapat mengatur tarif Delivery per kilometer dengan validasi nilai yang sesuai.
- Delivery hanya dapat diaktifkan jika koordinat warung dan tarif per kilometer sudah valid.
- Jika Delivery dinonaktifkan, Buyer tidak dapat memilih Delivery untuk pesanan warung tersebut.
- Pickup tetap dapat digunakan meskipun koordinat warung belum tersedia.
- Pengaturan hanya dapat diubah oleh pemilik warung.
- Penolakan izin lokasi, GPS tidak aktif, dan kegagalan penyimpanan ditangani tanpa menyebabkan aplikasi crash.

**Dependensi:** T13, T11, kontrak model store, kolom `latitude`, `longitude`, `delivery_enabled`, `delivery_fee_per_km`, serta RLS kepemilikan warung.

### T15 — Katalog dan Foto Produk

**Ruang lingkup file:**
- `lib/screens/seller/products/product_list_screen.dart`
- `lib/screens/seller/products/product_form_screen.dart`
- `lib/repositories/product_repository.dart`
- `lib/providers/product_provider.dart`
- `lib/models/product.dart`
- Backend Supabase: migration tabel `products`, konfigurasi Storage, dan Storage policy sesuai pembagian tanggung jawab database.

**Hasil yang diharapkan:** Seller dapat menambah, mengubah, melihat, dan menghapus atau menonaktifkan produk sesuai aturan retensi transaksi, termasuk mengelola foto produk.

**Kriteria pengujian:**
- Seller dapat menambahkan produk dengan nama, deskripsi, harga modal, harga jual, stok, dan stok minimum.
- Seller dapat memperbarui informasi produk miliknya.
- Harga jual harus lebih besar dari nol dan harga modal tidak boleh negatif.
- Harga modal hanya dapat dibaca oleh Seller pemilik warung.
- Guest dan Buyer hanya dapat melihat informasi publik produk, termasuk harga jual.
- Seller dapat menghapus produk yang belum pernah digunakan dalam transaksi.
- Produk yang sudah digunakan dalam transaksi tidak boleh dihapus permanen dan hanya dapat dinonaktifkan.
- Foto dapat dipilih melalui kamera atau galeri.
- Foto diunggah ke Supabase Storage sesuai aturan bucket dan Storage policy.
- Kegagalan pemilihan atau pengunggahan foto ditangani tanpa menyebabkan aplikasi crash.
- Seller tidak dapat mengubah produk milik warung lain.

**Dependensi:** T13, kontrak model `products`, migration tabel produk, Storage policy, RLS produk, serta konfigurasi bucket yang ditetapkan pada arsitektur.

### T16 — Manajemen Stok dan Notifikasi

**Ruang lingkup file:**
- `lib/screens/seller/inventory/inventory_screen.dart`
- `lib/repositories/inventory_repository.dart`
- `lib/providers/inventory_provider.dart`
- `lib/models/stock_movement.dart`
- `lib/core/services/notification_service.dart`
- Backend Supabase: migration `stock_movements`, `device_tokens`, `notification_events`, RLS, dan integrasi notifikasi sesuai pembagian tanggung jawab database.

**Hasil yang diharapkan:** Seller dapat melihat stok, mengatur stok minimum, menelusuri perubahan stok, dan menerima notifikasi ketika stok produk rendah.

**Kriteria pengujian:**
- Seller hanya dapat melihat dan mengelola stok produk warung miliknya.
- Stok tidak boleh bernilai negatif.
- Seller dapat mengatur batas minimum stok.
- Perubahan stok manual tercatat pada `stock_movements`.
- Pergerakan stok akibat pesanan dikelola melalui mekanisme transaksi backend, bukan pembaruan stok langsung dari aplikasi.
- Riwayat stok mencatat jenis pergerakan, kuantitas, stok sebelum, stok sesudah, waktu, dan pengguna yang melakukan perubahan.
- Setiap pergerakan stok memiliki idempotency key agar operasi yang sama tidak tercatat atau diterapkan berulang.
- Kondisi stok rendah menghasilkan event notifikasi melalui mekanisme server tepercaya.
- Token FCM perangkat dikelola melalui `device_tokens`.
- `notification_events` hanya dapat dibuat dan diperbarui oleh proses server tepercaya; pengguna hanya dapat membaca event miliknya.
- Kegagalan pengiriman notifikasi tidak membatalkan transaksi stok.
- Notifikasi tidak boleh mengubah status pesanan atau stok secara langsung.

**Dependensi:** T13, T15, T19, kontrak tabel stok dan notifikasi, RLS, RPC pengelolaan stok, serta integrasi Supabase Edge Functions dan FCM.

## 6. Anggota 5 — Pesanan Seller dan Laporan

### T17 — Daftar Pesanan Masuk
**Ruang lingkup file:**
- `lib/screens/seller/orders/incoming_orders_screen.dart`
- `lib/repositories/order_repository.dart`
- `lib/providers/order_provider.dart`
- `lib/models/order.dart`

**Hasil yang diharapkan:** Seller dapat melihat pesanan masuk untuk warung miliknya.

**Kriteria pengujian:**
- Pesanan yang ditampilkan sesuai warung Seller.
- Pesanan dari warung lain tidak dapat diakses.
- Daftar pesanan dapat diperbarui.
- Kondisi kosong dan kesalahan jaringan ditangani.
- Status pesanan ditampilkan sesuai backend.

**Dependensi:** T09, T13, kontrak order, dan RLS.

### T18 — Detail dan Status Pesanan Seller

**Ruang lingkup file:**
- `lib/screens/seller/orders/seller_order_detail_screen.dart`
- `lib/repositories/order_repository.dart`
- `lib/providers/order_provider.dart`
- `lib/models/order.dart`
- Backend Supabase: RPC perubahan status pesanan dan konfirmasi pembayaran sesuai pembagian tanggung jawab database.

**Hasil yang diharapkan:** Seller dapat melihat detail pesanan warung miliknya, memproses pesanan, membatalkan pesanan dengan alasan, serta mengonfirmasi pembayaran tunai sesuai aturan status.

**Kriteria pengujian:**
- Detail item, kuantitas, harga snapshot, dan total sesuai transaksi.
- Seller hanya dapat mengakses pesanan warung miliknya.
- Seller dapat memproses pesanan melalui transisi status yang valid.
- Alur status mengikuti `Menunggu Konfirmasi → Diproses → Siap Diambil` untuk Pickup atau `Dalam Pengantaran` untuk Delivery, kemudian `Selesai`.
- Seller dapat membatalkan pesanan pada status `Menunggu Konfirmasi` atau `Diproses` dengan alasan pembatalan wajib.
- Pembatalan setelah stok dikurangi harus memicu pengembalian stok tepat satu kali melalui transaksi backend.
- Seller tidak dapat mengubah status ke transisi yang tidak valid.
- Seller dapat mengonfirmasi pembayaran tunai hanya untuk pesanan warung miliknya.
- Pesanan tidak dapat ditandai `Selesai` sebelum pembayaran dikonfirmasi.
- Konfirmasi pembayaran tidak dapat dilakukan berulang kali.
- Status yang berubah dapat dilihat Buyer.
- Kegagalan RPC ditampilkan dengan pesan yang sesuai tanpa membuat UI menganggap transaksi berhasil.

**Dependensi:** T17, T19, kontrak `orders` dan `order_items`, aturan status, RPC perubahan status, RPC pembatalan, RPC konfirmasi pembayaran, serta integrasi Buyer Orders.

### T19 — Integrasi Stok dan Transaksi

**Ruang lingkup file:**
- `lib/repositories/inventory_repository.dart`
- `lib/repositories/order_repository.dart`
- `lib/models/stock_movement.dart`
- Backend Supabase:
  - Migration dan constraint terkait transaksi pesanan dan stok.
  - RPC checkout, penerimaan pesanan, pembatalan, konfirmasi pembayaran, dan perubahan status sesuai pembagian tanggung jawab.
  - RLS dan validasi kepemilikan yang diperlukan.
  - Pengujian transaksi bersamaan dan idempotensi.

**Hasil yang diharapkan:** Operasi checkout, penerimaan pesanan, perubahan stok, pembatalan, dan pembayaran berjalan secara atomik, aman, konsisten, dan dapat ditelusuri.

**Kriteria pengujian:**
- Checkout membuat satu `checkout_group` dan pesanan terpisah untuk setiap warung dalam satu transaksi atomik.
- Checkout memvalidasi ulang harga, stok, status produk, dan kepemilikan data.
- Jika satu bagian checkout gagal, seluruh transaksi dibatalkan tanpa menghasilkan pesanan parsial.
- Checkout tidak mengurangi stok.
- Stok dikurangi secara atomik ketika Seller menerima dan mulai memproses pesanan.
- Pengurangan stok menggunakan penguncian baris dan memeriksa stok terbaru agar pembelian bersamaan tidak menyebabkan stok negatif.
- Perubahan stok dan pencatatan `stock_movements` berlangsung dalam transaksi yang sama.
- Pembatalan sebelum stok dikurangi tidak memicu pengembalian stok.
- Pembatalan setelah stok dikurangi mengembalikan stok tepat satu kali.
- Pemrosesan ulang RPC tidak menyebabkan pengurangan atau pengembalian stok ganda.
- Konfirmasi pembayaran hanya dapat dilakukan Seller pemilik warung dan hanya untuk pesanan yang memenuhi syarat.
- Status `Selesai` hanya dapat diberikan setelah pembayaran dikonfirmasi.
- Semua operasi memvalidasi identitas, role, kepemilikan, status terkini, dan aturan transisi di backend.
- Kegagalan operasi menyebabkan rollback tanpa data pesanan, pembayaran, atau stok yang tidak konsisten.
- Pengujian mencakup stok tidak cukup, pembelian bersamaan, pembatalan berulang, dan akses tanpa hak.

**Dependensi:** T09, T16, T17, T18, kontrak database, seluruh RPC terkait, RLS, dan persetujuan integrasi lintas anggota.

### T20 — Laporan Penjualan
**Ruang lingkup file:**
- `lib/screens/seller/reports/sales_report_screen.dart`
- `lib/repositories/report_repository.dart`
- `lib/providers/report_provider.dart`

**Hasil yang diharapkan:** Seller dapat melihat laporan omzet, harga modal barang terjual, laba kotor, jumlah pesanan, jumlah produk terjual, dan grafik berdasarkan periode.

**Kriteria pengujian:**
- Laporan hanya menghitung pesanan selesai dan pembayaran yang telah dikonfirmasi Seller.
- Omzet dan harga modal dihitung dari snapshot transaksi.
- Laba kotor sesuai definisi omzet dikurangi harga modal barang terjual.
- Jumlah pesanan dan produk terjual sesuai data transaksi.
- Filter periode menghasilkan laporan yang sesuai.
- Seller hanya dapat melihat laporan warungnya.
- Data kosong ditampilkan dengan benar.

**Dependensi:** T18, T19, kontrak snapshot order item, dan kontrak laporan.

## 7. Integrasi Lintas Anggota

Setiap integrasi harus mengikuti kontrak pada `docs/ARCHITECTURE.md`. Perubahan model, skema database, repository, RPC, atau aturan akses harus dikoordinasikan dengan anggota yang terkait.

| Integrasi | Anggota terkait | Kontrak yang harus diikuti |
|---|---|---|
| T01/T02/T03/T04 | 1 | Supabase Auth, profil, role, sesi, dan navigasi Guest/Buyer/Seller |
| T01/T04 ↔ T05/T06/T07 | 1 dan 2 | Katalog publik dapat diakses Guest tanpa login; data internal Seller tetap terlindungi |
| T04 ↔ T09 | 1 dan 3 | Checkout hanya dapat dilakukan Buyer yang sudah login |
| T08 ↔ T09 | 2 dan 3 | Format cart, item terpilih, penggabungan keranjang Guest dan Buyer, serta validasi ulang harga dan stok |
| T05/T06/T07 ↔ T15 | 2 dan 4 | Kontrak produk, warung, foto, harga jual, ketersediaan, dan status produk |
| T08 ↔ T01/T02 | 1 dan 2 | Sinkronisasi keranjang lokal Guest setelah login/registrasi berhasil |
| T09/T10 ↔ T17/T18 | 3 dan 5 | Checkout group, order per warung, item snapshot, metode pemenuhan, pembayaran, dan status |
| T11 ↔ T14 | 3 dan 4 | Format koordinat, pemilihan lokasi, dan lokasi warung |
| T13/T14 ↔ T05/T06 | 2 dan 4 | Informasi publik warung dan pengaturan Delivery |
| T15/T16 ↔ T19 | 4 dan 5 | Data produk, harga modal, stok, minimum stok, dan stock movement |
| T12 ↔ T17/T18 | 3 dan 5 | Riwayat Buyer dan status pesanan Seller menggunakan sumber data order yang sama |
| T16 ↔ T19 | 4 dan 5 | Perubahan stok, pengembalian stok, idempotensi, dan riwayat pergerakan stok |
| T18 ↔ T20 | 4 dan 5 | Status selesai, konfirmasi pembayaran, dan snapshot transaksi untuk laporan |
| T13/T15/T16/T17/T18/T20 ↔ Backend | 4 dan 5 | Kepemilikan warung, RLS, RPC, perlindungan harga modal, dan akses data Seller |

### 7.1 Aturan Pengelolaan Database

1. Seluruh skema database, constraint, index, trigger, RLS, dan RPC dicatat dalam `supabase/migrations/`.
2. Setiap migration baru dibuat sebagai file terpisah. Migration yang sudah diterapkan tidak boleh diedit ulang.
3. Anggota yang mengerjakan fitur bertanggung jawab berkoordinasi mengenai kebutuhan database fiturnya, sedangkan perubahan skema dan kontrak backend harus mengikuti arsitektur bersama.
4. RPC yang mengubah checkout, stok, status pesanan, pembatalan, dan pembayaran wajib memvalidasi identitas, role, kepemilikan, serta status terkini di backend.
5. Tidak boleh ada anggota yang membuat tabel, kolom, atau RPC dengan nama dan aturan berbeda dari kontrak arsitektur tanpa koordinasi.
6. Perubahan database harus diuji pada lingkungan pengembangan sebelum digunakan pada lingkungan produksi.
7. Kebijakan RLS wajib diuji untuk Guest, Buyer, Seller pemilik, dan Seller yang tidak memiliki data terkait.

### 7.2 Kontrak Integrasi Utama

- **Auth dan profil:** satu identitas Supabase Auth memiliki satu profil; role ditentukan saat registrasi dan tidak dapat diubah sendiri oleh pengguna.
- **Warung dan produk:** satu Seller memiliki paling banyak satu warung; produk dan data biaya hanya dapat dikelola oleh pemilik warung.
- **Keranjang:** Guest menggunakan penyimpanan lokal; Buyer menggunakan `cart_items` di Supabase; proses penggabungan tidak boleh menghilangkan data jika sinkronisasi gagal.
- **Checkout:** satu checkout menghasilkan satu `checkout_group` dan satu pesanan untuk setiap warung yang terlibat.
- **Stok:** stok dikurangi saat Seller memulai pemrosesan pesanan, bukan saat checkout.
- **Pembatalan:** pembatalan pesanan individual tidak membatalkan pesanan lain dalam kelompok checkout; pengembalian stok harus tepat satu kali.
- **Pembayaran:** hanya Seller pemilik warung yang dapat mengonfirmasi penerimaan pembayaran tunai.
- **Laporan:** hanya pesanan berstatus selesai dan pembayaran terkonfirmasi yang dihitung.
- **Notifikasi:** event dibuat dan diperbarui oleh proses server tepercaya; pengguna hanya dapat membaca notifikasi miliknya.

### 7.3 Pembagian Tanggung Jawab Migration dan Backend

Pembagian berikut merupakan rancangan tanggung jawab teknis berdasarkan kepemilikan fitur. Pembagian ini tetap perlu ditinjau bersama sebelum implementasi dimulai.

| Tabel atau komponen | Task terkait | Penanggung Jawab Utama | Koordinasi |
|---|---|---|---|
| `profiles` dan trigger pembuatan profil | T01, T02 | Anggota 1 | — |
| `stores` dan RLS kepemilikan warung | T13, T14 | Anggota 4 | Anggota 2 |
| `products` dan RLS produk | T15 | Anggota 4 | Anggota 2 |
| Supabase Storage dan Storage policy | T15 | Anggota 4 | — |
| `cart_items` | T08 | Anggota 2 | — |
| `checkout_groups`, `orders`, `order_items` | T09, T10 | Anggota 3 | Anggota 5 |
| `stock_movements` | T16, T19 | Anggota 5 | Anggota 4 |
| `device_tokens`, `notification_events`, dan integrasi Supabase Edge Functions/FCM | T16 | Anggota 4 | Anggota 5 |
| Proses server notifikasi: validasi event, pengiriman FCM, dan retry | T16 | Anggota 4 | Anggota 5 |
| RPC checkout | T09, T19 | Anggota 5 | Anggota 3 |
| RPC penerimaan pesanan dan pengurangan stok | T18, T19 | Anggota 5 | Anggota 4 |
| RPC pembatalan dan pengembalian stok | T12, T18, T19 | Anggota 5 | Anggota 3 dan 4 |
| RPC konfirmasi pembayaran dan perubahan status | T18, T19 | Anggota 5 | Anggota 4 |
| Query dan perlindungan data laporan | T20 | Anggota 5 | — |

Ketentuan pelaksanaan:

1. Setiap migration harus memiliki satu penanggung jawab utama yang ditetapkan sebelum pengerjaan.
2. Penanggung jawab fitur menyusun kebutuhan skema dan berkoordinasi dengan anggota yang menggunakan data tersebut.
3. Anggota yang menangani integrasi transaksi memastikan RPC dan operasi lintas tabel sesuai kontrak arsitektur.
4. Setiap migration harus diperiksa anggota terkait sebelum diterapkan.
5. RLS, trigger, constraint, dan RPC harus diuji bersama alur aplikasi yang menggunakannya.
6. Pembagian ini tidak memberikan hak kepada satu anggota untuk mengubah kontrak data anggota lain secara sepihak.
7. Jika pembagian tanggung jawab berubah, perubahan dicatat pada dokumen ini dan disepakati oleh kelompok.

Kontrak yang belum ditetapkan secara eksplisit dalam arsitektur harus dikoordinasikan sebelum implementasi terkait dimulai. Tidak boleh ada anggota yang mengubah kontrak integrasi secara sepihak.

## 8. Definition of Done

Task dapat dinyatakan selesai jika:

1. Kriteria penerimaan task terpenuhi.
2. Implementasi sesuai PRD dan arsitektur yang telah disepakati.
3. Tidak ada perubahan di luar ruang lingkup tanpa koordinasi.
4. Loading, error, data kosong, dan kondisi negatif ditangani sesuai kebutuhan.
5. Pengujian relevan benar-benar dijalankan dan hasilnya dicatat.
6. Kode diperiksa dan dipahami oleh anggota yang mengerjakan.
7. AI Log diperbarui sesuai aturan `AGENTS.md`.
8. Perubahan telah ditinjau dan diintegrasikan melalui workflow Git kelompok.
9. Tidak ada klaim pengujian atau integrasi yang belum dibuktikan.

## 9. Status Task

Gunakan status berikut:

- `TODO`: belum dikerjakan.
- `IN_PROGRESS`: sedang dikerjakan.
- `REVIEW`: menunggu pemeriksaan.
- `BLOCKED`: terhambat dependensi atau keputusan.
- `DONE`: kriteria penerimaan terpenuhi dan hasil telah diverifikasi.

Perubahan status harus mencerminkan kondisi sebenarnya.

## 10. Catatan Validasi Kelompok

Sebelum implementasi dimulai, seluruh anggota perlu meninjau dan menyepakati:

1. Pembagian 20 task dan penanggung jawabnya.
2. Ruang lingkup file dan modul setiap task.
3. Kriteria penerimaan dan skenario pengujian.
4. Dependensi dan kontrak integrasi lintas anggota.
5. Urutan pengerjaan berdasarkan kesiapan arsitektur dan database.
6. Mekanisme review, integrasi, dan kontribusi GitHub masing-masing anggota.

Dokumen ini tidak membuktikan bahwa task telah dikerjakan atau diuji. Status penyelesaian harus diperbarui berdasarkan bukti nyata.