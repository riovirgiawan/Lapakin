# PRODUCT REQUIREMENTS DOCUMENT (PRD) — LAPAKIN

**Status:** Disetujui kelompok
**Versi:** 0.1  
**Nama produk:** Lapakin  
**Platform:** Android (Flutter)

> PRD ini merupakan acuan resmi pengembangan Lapakin yang telah disetujui kelompok. Keputusan yang telah disepakati menjadi ketentuan proyek, sedangkan poin yang masih tercantum pada bagian Keputusan Terbuka harus dibahas sebelum implementasi terkait.

## 1. Ringkasan Produk
Lapakin adalah aplikasi pemesanan multi-warung dan manajemen stok UMKM kampus. Aplikasi menghubungkan pembeli dengan beberapa warung melalui satu katalog, serta membantu Seller mengelola produk, persediaan, pesanan, dan laporan penjualan.

## 2. Masalah
- Informasi produk, harga, dan ketersediaan dari beberapa warung belum terpusat.
- Pembeli perlu mencari atau menghubungi warung secara terpisah.
- Penjual membutuhkan pencatatan produk, stok, dan pesanan yang lebih terorganisasi.
- Penjual membutuhkan informasi stok minimum dan ringkasan penjualan.

## 3. Tujuan Produk
1. Menyediakan katalog digital multi-warung yang dapat dijelajahi tanpa login.
2. Memungkinkan Buyer memesan produk dari satu atau beberapa warung.
3. Menyediakan pengelolaan produk, harga, dan stok bagi Seller.
4. Menghubungkan pemrosesan pesanan dengan pencatatan perubahan stok.
5. Menyediakan ringkasan penjualan bagi Seller.

**Measurable Goals:** target angka untuk performa, jumlah data uji, dan keberhasilan skenario akan ditetapkan setelah kelompok menyepakati perangkat serta kondisi pengujian. Jangan mengarang hasil pengukuran.

## 4. User Personas
### Guest
Pengunjung yang ingin mencari produk dan warung dengan cepat tanpa membuat akun terlebih dahulu.

### Buyer
Mahasiswa atau masyarakat sekitar yang ingin memesan produk, memilih Pickup/Delivery, dan memantau pesanan.

### Seller
Pemilik warung/UMKM yang ingin mengelola katalog, stok, pesanan, dan penjualan melalui perangkat mobile.

## 5. Scope
### In-Scope
- Etalase multi-warung dan detail warung.
- Pencarian produk dan kategori.
- Detail produk dan informasi ketersediaan.
- Keranjang Guest lokal.
- Registrasi, login, dan role Buyer/Seller.
- Profil Buyer dan profil/pengaturan warung.
- Checkout multi-warung dengan pesanan terpisah per warung.
- Pilihan Pickup atau Delivery sesuai pengaturan warung.
- Informasi lokasi untuk kebutuhan Delivery.
- Pembayaran tunai/COD.
- Pengelolaan produk, foto, harga modal, harga jual, dan stok.
- Daftar pesanan masuk dan perubahan status.
- Pencatatan pergerakan stok.
- Peringatan stok minimum.
- Riwayat pesanan Buyer.
- Laporan penjualan Seller.

### Out-of-Scope untuk versi awal
- Payment gateway atau pembayaran digital.
- Pelacakan kurir secara real-time.
- Sistem manajemen kurir khusus.
- Pengelolaan bahan baku dan resep.
- Integrasi kasir atau akuntansi eksternal.
- Fitur lain yang belum disetujui kelompok.

## 6. Functional Requirements

Kebutuhan fungsional berikut menjadi acuan perilaku aplikasi Lapakin. Ketentuan yang berasal dari hasil klarifikasi lanjutan mengikuti status validasi pada Bagian 10.

| ID | Kebutuhan |
|---|---|
| FR-01 | Sistem menampilkan katalog warung dan produk yang dapat diakses Guest tanpa login. |
| FR-02 | Guest dan Buyer dapat mencari warung atau produk serta melihat detail warung dan produk. |
| FR-03 | Guest dapat menambahkan, melihat, mengubah jumlah, dan menghapus produk dari keranjang lokal. |
| FR-04 | Sistem menyediakan registrasi dan login untuk Buyer dan Seller. Role diberikan sesuai pilihan pengguna saat registrasi. |
| FR-05 | Sistem membatasi akses fitur dan data berdasarkan role serta kepemilikan warung. |
| FR-06 | Setelah Guest berhasil login atau registrasi sebagai Buyer, sistem menggabungkan keranjang lokal dengan keranjang akun. Produk yang sama dijumlahkan dan keranjang tetap dikelompokkan berdasarkan warung. |
| FR-07 | Buyer dapat memilih sebagian atau seluruh produk dari keranjang untuk checkout. |
| FR-08 | Sistem memvalidasi ulang harga dan ketersediaan stok sebelum checkout dikonfirmasi. Jika terdapat perubahan, Buyer harus menyesuaikan keranjang terlebih dahulu. |
| FR-09 | Sistem membuat satu kelompok checkout untuk satu proses pemesanan multi-warung dan memisahkan pesanan berdasarkan warung asal produk. |
| FR-10 | Sistem menjaga konsistensi pembuatan kelompok checkout dan seluruh pesanan turunannya agar tidak menghasilkan pesanan parsial yang tidak diketahui Buyer. |
| FR-11 | Buyer dapat memilih Pickup atau Delivery sesuai layanan yang diaktifkan oleh masing-masing Seller. |
| FR-12 | Untuk Delivery, Buyer dapat menentukan lokasi tujuan menggunakan GPS atau pemilihan lokasi pada peta. |
| FR-13 | Sistem menghitung estimasi ongkos Delivery berdasarkan jarak garis lurus dan tarif per kilometer yang ditetapkan Seller. |
| FR-14 | Metode pembayaran dibatasi pada pembayaran tunai, termasuk pembayaran saat pengambilan atau pengantaran (COD). |
| FR-15 | Sistem hanya mengubah status pembayaran menjadi terkonfirmasi setelah Seller mengonfirmasi penerimaan uang dari Buyer. |
| FR-16 | Buyer dapat melihat riwayat pesanan, detail pesanan, dan perkembangan status pesanan. |
| FR-17 | Buyer dapat membatalkan satu pesanan warung secara mandiri selama masih menunggu konfirmasi Seller. Pembatalan tidak memengaruhi pesanan lain dalam kelompok checkout yang sama. Pembatalan langsung oleh Buyer tidak tersedia setelah pesanan mulai diproses. |
| FR-18 | Seller dapat mengelola profil dan pengaturan warung miliknya, termasuk layanan Pickup/Delivery dan tarif Delivery. |
| FR-19 | Satu akun Seller hanya dapat memiliki satu warung dan setiap warung hanya dapat memiliki satu pemilik Seller. |
| FR-20 | Seller dapat menambah, mengubah, menghapus, dan mengelola foto produk pada warung miliknya. |
| FR-21 | Seller dapat mengelola harga modal, harga jual, jumlah stok, dan batas minimum stok produk. Harga modal hanya dapat diakses oleh Seller pemilik warung. |
| FR-22 | Seller dapat melihat pesanan masuk dan memperbarui status pesanan sesuai alur status yang diizinkan. |
| FR-23 | Sistem mengurangi stok secara atomik ketika Seller menerima pesanan dan memulai proses pengolahan. Sistem menolak pemrosesan apabila stok tidak mencukupi. |
| FR-24 | Sistem mencatat setiap pergerakan stok yang berkaitan dengan transaksi. Jika pesanan dibatalkan setelah stok dikurangi, stok dikembalikan paling banyak satu kali. |
| FR-25 | Sistem memberikan peringatan ketika stok produk mencapai atau berada di bawah batas minimum yang ditentukan Seller. |
| FR-26 | Seller dapat melihat laporan penjualan yang mencakup omzet, harga modal barang terjual, laba kotor, jumlah pesanan, jumlah produk terjual, dan grafik berdasarkan periode. Perhitungan hanya mencakup pesanan selesai dengan pembayaran terkonfirmasi. |
| FR-27 | Sistem menyimpan snapshot harga modal dan harga jual pada item pesanan agar laporan transaksi historis tidak berubah ketika harga produk diperbarui. |

## 7. User Stories dan Acceptance Criteria

### US-01 — Menjelajahi katalog sebagai Guest

**Sebagai** Guest, **saya ingin** melihat warung dan produk tanpa login, **agar** dapat menemukan barang sebelum membuat akun.

- Given pengguna belum login, When halaman etalase dibuka, Then katalog publik dapat dilihat.
- Given Guest mencari nama warung atau produk, When pencarian dilakukan, Then sistem menampilkan hasil yang sesuai.
- Given Guest memilih produk atau warung, When halaman detail dibuka, Then informasi publik yang relevan ditampilkan.
- Given Guest melihat produk, When informasi harga ditampilkan, Then harga modal tidak ditampilkan.

### US-02 — Menggunakan keranjang sebagai Guest

**Sebagai** Guest, **saya ingin** menggunakan keranjang tanpa login, **agar** dapat mengumpulkan produk sebelum checkout.

- Given Guest menambahkan produk yang tersedia, When produk dimasukkan ke keranjang, Then item dan jumlahnya tersimpan secara lokal.
- Given jumlah produk diubah atau item dihapus, When perubahan disimpan, Then isi keranjang diperbarui.
- Given aplikasi ditutup dan dibuka kembali pada perangkat yang sama, When keranjang dibuka, Then isi keranjang lokal tetap tersedia.
- Given Guest menekan checkout, When pengguna belum login, Then sistem meminta login atau registrasi sebagai Buyer.

### US-03 — Menggabungkan keranjang setelah login

**Sebagai** Buyer, **saya ingin** keranjang Guest digabungkan dengan keranjang akun, **agar** produk yang telah dipilih tidak hilang setelah login.

- Given Guest memiliki keranjang lokal, When berhasil login atau registrasi sebagai Buyer, Then isi keranjang lokal digabungkan dengan keranjang akun.
- Given produk yang sama terdapat pada kedua keranjang, When penggabungan dilakukan, Then jumlah produk dijumlahkan.
- Given produk berasal dari beberapa warung, When keranjang digabungkan, Then setiap produk tetap terhubung dengan warung asalnya.
- Given penggabungan selesai, When Buyer membuka keranjang, Then isi keranjang hasil penggabungan ditampilkan.
- Given checkout belum berhasil dibuat, When proses checkout gagal, Then keranjang tidak dibersihkan.

### US-04 — Melakukan checkout multi-warung

**Sebagai** Buyer, **saya ingin** memilih produk dari satu atau beberapa warung dalam satu proses checkout, **agar** dapat melakukan pemesanan dengan lebih praktis.

- Given keranjang berisi produk dari beberapa warung, When Buyer memilih sebagian produk, Then hanya produk terpilih yang diproses.
- Given Buyer mengonfirmasi checkout multi-warung, When transaksi berhasil dibuat, Then sistem membuat satu kelompok checkout dengan pesanan terpisah untuk setiap warung yang terlibat.
- Given harga atau stok berubah sebelum konfirmasi, When validasi dilakukan, Then sistem menampilkan perubahan dan meminta Buyer menyesuaikan keranjang.
- Given stok tidak mencukupi, When Buyer mencoba mengonfirmasi checkout, Then pesanan tidak dibuat sebelum masalah stok diselesaikan.
- Given terjadi kegagalan pembuatan transaksi, When proses dibatalkan oleh sistem, Then tidak ada pesanan parsial yang tidak konsisten.
- Given checkout berhasil dibuat, When keranjang diperbarui, Then hanya item yang berhasil dipesan yang dihapus dari keranjang.

### US-05 — Memilih metode pemenuhan pesanan

**Sebagai** Buyer, **saya ingin** memilih Pickup atau Delivery, **agar** pesanan dapat dipenuhi sesuai layanan warung.

- Given Seller mengaktifkan Pickup, When Buyer checkout, Then pilihan Pickup tersedia.
- Given Seller mengaktifkan Delivery, When Buyer checkout, Then pilihan Delivery tersedia.
- Given Seller tidak mengaktifkan suatu layanan, When Buyer checkout, Then pilihan tersebut tidak tersedia.
- Given Buyer memilih Delivery, When lokasi tujuan ditentukan, Then sistem menyimpan informasi lokasi yang diperlukan untuk pesanan.
- Given Buyer memilih Delivery, When ongkos dihitung, Then sistem menggunakan estimasi jarak garis lurus dan tarif per kilometer warung terkait.

### US-06 — Mengelola pesanan sebagai Buyer

**Sebagai** Buyer, **saya ingin** melihat dan memantau pesanan, **agar** mengetahui perkembangan pemesanan saya.

- Given Buyer memiliki beberapa pesanan warung dalam satu kelompok checkout dan salah satu pesanan masih berstatus Menunggu Konfirmasi, When Buyer membatalkan pesanan tersebut, Then hanya pesanan warung yang dipilih yang dibatalkan dan pesanan warung lainnya tetap berjalan.
- Given Buyer membuka detail pesanan, When data ditampilkan, Then informasi warung, item, jumlah, harga, metode pemenuhan, dan status dapat dilihat.
- Given pesanan telah berstatus Diproses atau status setelahnya, When Buyer mencoba membatalkan secara langsung, Then sistem menolak pembatalan tersebut.
- Given Seller memperbarui status pesanan, When Buyer membuka detail pesanan, Then status terbaru ditampilkan.

### US-07 — Mendaftar dan mengelola warung sebagai Seller

**Sebagai** Seller, **saya ingin** memiliki dan mengelola satu warung, **agar** dapat menjalankan kegiatan penjualan melalui Lapakin.

- Given pengguna memilih Daftar sebagai Seller, When registrasi berhasil, Then akun memperoleh role `seller` tanpa persetujuan Admin.
- Given Seller belum memiliki warung, When profil warung disimpan, Then sistem membuat warung yang terhubung dengan akun Seller tersebut.
- Given Seller telah memiliki warung, When mencoba membuat warung kedua, Then sistem menolak pembuatan tersebut.
- Given Buyer mencoba membuat warung, When permintaan dilakukan, Then sistem menolak tindakan tersebut.
- Given Seller mencoba mengakses atau mengubah warung milik Seller lain, When permintaan dilakukan, Then sistem menolak akses tersebut.
- Given pengguna telah memiliki role, When mencoba mengubah role melalui profil, Then sistem menolak perubahan tersebut.

### US-08 — Mengelola produk dan stok sebagai Seller

**Sebagai** Seller, **saya ingin** mengelola katalog dan persediaan produk, **agar** informasi produk dan stok warung tetap akurat.

- Given Seller terautentikasi dan memiliki warung, When produk valid disimpan, Then produk terhubung dengan warung miliknya.
- Given Seller menambah atau mengubah produk, When foto dipilih dari kamera atau galeri, Then sistem menyimpan foto produk sesuai ketentuan aplikasi.
- Given Seller mengubah harga atau stok, When perubahan disimpan, Then data produk diperbarui.
- Given Seller melihat produk, When harga modal ditampilkan, Then informasi tersebut hanya dapat diakses oleh Seller pemilik warung.
- Given stok mencapai atau berada di bawah batas minimum, When kondisi diperiksa, Then sistem memberikan peringatan stok minimum.
- Given Seller mencoba mengelola produk warung lain, When akses dilakukan, Then sistem menolak permintaan tersebut.

### US-09 — Memproses pesanan dan menjaga konsistensi stok

**Sebagai** Seller, **saya ingin** memproses pesanan dengan perubahan stok yang konsisten, **agar** tidak terjadi kesalahan pencatatan persediaan.

- Given pesanan menunggu konfirmasi, When Seller menerima dan memulai pemrosesan, Then sistem memvalidasi stok dan menguranginya secara atomik.
- Given stok tidak mencukupi, When Seller mencoba memulai pemrosesan, Then sistem menolak perubahan status dan stok tidak menjadi negatif.
- Given stok telah dikurangi, When pergerakan stok dicatat, Then catatan transaksi menyimpan informasi perubahan stok.
- Given pesanan dibatalkan setelah stok dikurangi, When pengembalian stok dilakukan, Then stok dikembalikan tepat satu kali.
- Given Seller menerima pembayaran tunai dari Buyer, When Seller mengonfirmasi pembayaran, Then status pembayaran menjadi terkonfirmasi.
- Given Buyer mencoba menandai pembayaran sebagai terkonfirmasi sendiri, When permintaan dilakukan, Then sistem menolak tindakan tersebut.
- Given pesanan selesai tetapi pembayaran belum dikonfirmasi, When laporan dihitung, Then pesanan tersebut belum dihitung sebagai penjualan terealisasi.

### US-10 — Melihat laporan penjualan sebagai Seller

**Sebagai** Seller, **saya ingin** melihat laporan penjualan warung, **agar** dapat memantau hasil penjualan dan laba kotor.

- Given terdapat pesanan selesai dengan pembayaran terkonfirmasi, When laporan dibuka, Then transaksi tersebut dimasukkan dalam perhitungan.
- Given pesanan belum selesai atau pembayaran belum dikonfirmasi, When laporan dihitung, Then transaksi tersebut tidak dimasukkan sebagai penjualan terealisasi.
- Given laporan ditampilkan, When Seller memilih periode, Then sistem menampilkan data sesuai periode yang dipilih.
- Given laporan ditampilkan, Then sistem menyajikan omzet, harga modal barang terjual, laba kotor, jumlah pesanan, dan jumlah produk terjual.
- Given harga produk berubah setelah transaksi, When laporan historis dihitung, Then perhitungan menggunakan snapshot harga pada saat transaksi.
- Given Seller membuka laporan, When data ditampilkan, Then Seller hanya dapat melihat laporan warung miliknya.


## 8. Non-Functional Requirements

| ID | Kebutuhan | Kriteria verifikasi |
|---|---|---|
| NFR-01 | Keamanan akses dan isolasi data | Uji RLS untuk Guest, Buyer, dan Seller. Seller hanya dapat mengakses data warung miliknya. Buyer hanya dapat mengakses data pribadi dan pesanan miliknya. Pengguna tidak dapat mengakses atau mengubah data pengguna lain tanpa izin. |
| NFR-02 | Kerahasiaan data | Harga modal, informasi laba, dan data internal Seller tidak tersedia pada katalog publik atau akses Buyer. Data tersebut hanya dapat diakses oleh Seller pemilik warung yang berwenang. |
| NFR-03 | Konsistensi stok | Uji pemesanan produk secara bersamaan. Stok tidak boleh menjadi negatif, pengurangan stok tidak boleh terjadi lebih dari sekali untuk satu proses penerimaan pesanan, dan pengembalian stok akibat pembatalan hanya boleh terjadi satu kali. |
| NFR-04 | Integritas transaksi | Proses checkout multi-warung harus menjaga konsistensi kelompok checkout dan seluruh pesanan turunannya. Jika transaksi gagal, sistem tidak boleh meninggalkan pesanan parsial atau perubahan stok yang tidak konsisten. |
| NFR-05 | Penanganan kesalahan | Form dan proses jaringan menampilkan status loading, error, dan data kosong yang sesuai. Kegagalan jaringan atau operasi tidak boleh menyebabkan aplikasi crash atau menampilkan transaksi seolah-olah berhasil. |
| NFR-06 | Kemudahan penggunaan | Alur utama dapat diuji pada perangkat Android. Setiap aksi utama memberikan umpan balik yang jelas dan pesan kesalahan dapat dipahami pengguna. |
| NFR-07 | Pemeliharaan kode | Kode mengikuti arsitektur Screen–Provider–Repository yang disepakati, dengan pemisahan tanggung jawab antarlapisan agar mudah diuji dan dikembangkan. |
| NFR-08 | Konfigurasi aman | Secret, password, dan service_role key tidak boleh dimasukkan ke repository Git atau aplikasi Flutter. Konfigurasi yang diperlukan harus dikelola dengan cara yang sesuai dan aman. |
| NFR-09 | Kompatibilitas perangkat | Fitur utama aplikasi dapat dijalankan pada perangkat Android yang menjadi target pengujian. Fitur kamera, galeri, GPS, penyimpanan lokal, dan notifikasi harus menangani penolakan izin atau ketidaktersediaan perangkat dengan baik. |

## 9. Gambaran Screen
Rancangan awal kelompok memuat 19 screen:
1. Login.
2. Registrasi.
3. Profil Pembeli.
4. Etalase Multi-Warung.
5. Detail Warung.
6. Detail Produk.
7. Keranjang.
8. Checkout.
9. Pilih Lokasi Delivery/Peta.
10. Riwayat Pesanan.
11. Detail dan Status Pesanan Pembeli.
12. Dashboard Penjual.
13. Profil dan Pengaturan Warung.
14. Daftar Produk.
15. Tambah/Edit Produk.
16. Manajemen Stok.
17. Daftar Pesanan Masuk.
18. Detail Pesanan Penjual.
19. Laporan Penjualan.

## 10. Asumsi dan Keputusan Terbuka

Bagian ini mencatat keputusan bisnis yang menjadi acuan pengembangan Lapakin. Keputusan pada PRD awal dan seluruh hasil klarifikasi lanjutan telah ditinjau serta disetujui oleh seluruh lima anggota kelompok pada 17 Desember 2026. Detail teknis yang belum ditentukan tetap dicatat pada bagian 10.3 dan harus disepakati sebelum implementasi terkait.

### 10.1 Keputusan yang Telah Disepakati dalam PRD

1. **Registrasi dan peran:** pengguna memilih Daftar sebagai Buyer atau Daftar sebagai Seller. Setelah registrasi berhasil, pengguna langsung memperoleh role sesuai pilihannya tanpa persetujuan Admin.
2. **Kepemilikan warung:** satu akun Seller hanya dapat memiliki satu warung dan satu warung hanya dimiliki satu Seller.

### 10.2 Hasil Klarifikasi Lanjutan — Disetujui Seluruh Anggota Kelompok (17 Desember 2026)

1. **Checkout multi-warung:** Buyer dapat memilih sebagian atau seluruh produk dari keranjang. Produk terpilih dari beberapa warung diproses dalam satu kelompok checkout dan dibuat menjadi pesanan terpisah untuk setiap warung.
2. **Validasi checkout:** sistem memeriksa kembali harga dan stok sebelum pesanan dibuat. Jika terdapat perubahan harga atau stok tidak mencukupi, Buyer diberi informasi dan harus menyesuaikan keranjang sebelum mengonfirmasi checkout.
3. **Konsistensi transaksi:** proses pembuatan kelompok checkout dan seluruh pesanan turunannya harus konsisten. Jika terjadi kegagalan, sistem tidak boleh meninggalkan pesanan parsial atau perubahan stok yang tidak sesuai.
4. **Pengurangan stok:** stok dikurangi secara atomik ketika Seller menerima pesanan dan memulai proses pengolahan, bukan ketika Buyer baru membuat checkout.
5. **Pembatalan pesanan:** Buyer dapat membatalkan satu pesanan warung secara mandiri selama pesanan tersebut masih berstatus Menunggu Konfirmasi. Pembatalan satu pesanan tidak membatalkan pesanan lain dalam kelompok checkout yang sama. Setelah pesanan mulai diproses, Buyer tidak dapat membatalkan secara langsung.
6. **Pengembalian stok:** apabila pesanan dibatalkan setelah stok dikurangi, sistem mengembalikan stok tepat satu kali dan mencatat pergerakannya.
7. **Pembayaran tunai/COD:** pembayaran dikonfirmasi oleh Seller setelah menerima uang dari Buyer. Buyer tidak dapat menandai pesanannya sendiri sebagai sudah dibayar.
8. **Pickup dan Delivery:** Buyer dapat memilih metode pemenuhan pesanan sesuai layanan yang diaktifkan masing-masing Seller.
9. **Ongkos Delivery:** ongkos pengantaran dihitung berdasarkan estimasi jarak garis lurus antara lokasi warung dan lokasi tujuan. Tarif per kilometer ditentukan masing-masing Seller melalui pengaturan warung.
10. **Laporan penjualan:** transaksi hanya dihitung sebagai penjualan terealisasi apabila pesanan selesai dan pembayaran telah dikonfirmasi Seller. Laporan mencakup omzet, harga modal barang terjual, laba kotor, jumlah pesanan, jumlah produk terjual, dan grafik penjualan.
11. **Snapshot transaksi:** harga modal dan harga jual produk disimpan pada detail item pesanan agar laporan historis tetap akurat meskipun harga produk berubah.
12. **Status pesanan:** alur status utama adalah Menunggu Konfirmasi → Diproses → Siap Diambil atau Dalam Pengantaran → Selesai. Pesanan juga dapat berakhir dengan status Dibatalkan sesuai aturan pembatalan.
13. **Penggabungan keranjang:** setelah Guest berhasil login atau registrasi sebagai Buyer, keranjang lokal digabungkan dengan keranjang akun. Jumlah produk yang sama dijumlahkan dan item tetap dikelompokkan berdasarkan warung. Harga dan stok divalidasi kembali sebelum checkout. Setelah checkout berhasil dibuat, hanya item yang dipilih dan berhasil dipesan yang dihapus dari keranjang. Item yang tidak dipilih tetap berada di keranjang.

### 10.3 Hal Teknis yang Masih Perlu Diputuskan

1. Strategi migrasi SQL dan urutan pembuatan tabel, constraint, index, trigger, serta fungsi database.
2. Mekanisme transaksi atomik untuk checkout multi-warung, penerimaan pesanan, pembatalan, dan pengembalian stok.
3. Detail transisi status pesanan, termasuk kondisi yang mengizinkan Seller mengubah status.
4. Detail format dan penyimpanan riwayat pergerakan stok.
5. Mekanisme notifikasi stok minimum dan status pesanan.
6. Penanganan konflik data ketika beberapa Buyer memesan stok produk yang sama secara bersamaan.
7. Detail kebijakan Row Level Security (RLS) untuk setiap tabel dan Storage.
8. Perilaku keranjang apabila produk dihapus, warung tidak aktif, atau stok berubah sebelum checkout.
9. Representasi status checkout group ketika sebagian pesanan warung selesai, dibatalkan, atau masih diproses, termasuk aturan pembaruan status kelompok berdasarkan status masing-masing pesanan anak.

Keputusan teknis pada bagian ini harus disepakati sebelum implementasi fitur yang bergantung padanya. Implementasi wajib mengikuti PRD, arsitektur, dan aturan keamanan yang telah disetujui kelompok.

## 11. Product Acceptance

Produk dapat dinyatakan memenuhi tujuan awal apabila:

- Guest dapat menjelajahi katalog, melihat detail warung dan produk, serta menggunakan keranjang lokal tanpa login.
- Buyer dapat melakukan registrasi, login, mengelola profil, checkout multi-warung, dan memantau pesanan.
- Checkout multi-warung menghasilkan pesanan terpisah sesuai warung dengan konsistensi transaksi yang terjaga.
- Seller dapat melakukan registrasi, mengelola warung, produk, foto produk, harga, dan stok miliknya.
- Pemrosesan pesanan terhubung dengan pengurangan dan pengembalian stok secara konsisten.
- Pembayaran tunai/COD hanya dapat dikonfirmasi oleh Seller.
- Laporan penjualan hanya menghitung pesanan selesai dengan pembayaran terkonfirmasi.
- Hak akses data dibatasi sesuai role dan kepemilikan melalui kebijakan keamanan backend.
- Integrasi kamera, galeri, GPS, pemilihan lokasi pada peta, penyimpanan lokal, dan notifikasi dapat diuji pada perangkat Android.
- Aplikasi menangani penolakan izin, koneksi jaringan gagal, stok tidak mencukupi, dan kondisi data kosong tanpa crash atau transaksi palsu.
- Pengujian mencakup skenario normal, skenario negatif, serta pengujian akses data antar pengguna dan antarwarung.
- Seluruh alur utama diuji langsung pada perangkat Android dan hasil pengujian didokumentasikan.
- Kode mengikuti arsitektur Screen–Provider–Repository dan konfigurasi rahasia tidak disimpan dalam repository.
- Kontribusi setiap anggota dapat ditelusuri melalui GitHub, AI-log, dan tugas yang menjadi tanggung jawab masing-masing.

## 12. Persetujuan
PRD awal telah ditinjau dan disetujui oleh seluruh anggota kelompok. Klarifikasi lanjutan terhadap aturan bisnis juga telah dibahas dan disetujui oleh seluruh lima anggota pada 17 Desember 2026. Dokumen ini menjadi acuan resmi pengembangan Lapakin. Setiap perubahan kebutuhan dan ruang lingkup selanjutnya harus dibahas dan disepakati bersama oleh seluruh anggota kelompok.

| Peran | Nama | Status |
|---|---|---|
| Ketua | Md. Pradiptha Pradnyaswari | Disetujui |
| Anggota 2 | Kadek Ayu Aulia | Disetujui |
| Anggota 3 | I Gusti Ayu Putu Jelantik | Disetujui |
| Anggota 4 | Kadek Martini Aristianti | Disetujui |
| Anggota 5 | Gede Rio Virgiawan Saputra | Disetujui |
