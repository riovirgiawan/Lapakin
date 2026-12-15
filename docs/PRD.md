# PRODUCT REQUIREMENTS DOCUMENT (PRD) — LAPAKIN

**Status:** Draft untuk review kelompok  
**Versi:** 0.1  
**Nama produk:** Lapakin  
**Platform:** Android (Flutter)

> PRD ini merupakan rancangan awal berdasarkan dokumen ide kelompok. Bagian berstatus *Perlu keputusan kelompok* tidak boleh dianggap sebagai keputusan final sebelum disepakati.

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
| ID | Kebutuhan |
|---|---|
| FR-01 | Sistem menampilkan katalog warung dan produk kepada Guest tanpa login. |
| FR-02 | Guest dapat mencari warung/produk dan melihat detailnya. |
| FR-03 | Guest dapat mengelola keranjang yang disimpan secara lokal. |
| FR-04 | Sistem menyediakan registrasi dan login Buyer serta Seller. |
| FR-05 | Sistem membatasi fitur berdasarkan role pengguna. |
| FR-06 | Buyer dapat checkout produk yang dipilih dari keranjang. |
| FR-07 | Sistem memisahkan pesanan berdasarkan warung asal produk. |
| FR-08 | Buyer dapat memilih Pickup atau Delivery sesuai ketersediaan layanan warung. |
| FR-09 | Buyer dapat melihat riwayat, detail, dan status pesanan. |
| FR-10 | Seller dapat mengelola profil dan pengaturan warung. |
| FR-11 | Seller dapat menambah, mengubah, dan menghapus produk. |
| FR-12 | Seller dapat mengelola harga modal, harga jual, stok, dan batas minimum stok. |
| FR-13 | Seller dapat melihat dan memproses pesanan warungnya. |
| FR-14 | Sistem mencatat perubahan stok yang berkaitan dengan transaksi. |
| FR-15 | Sistem memberi peringatan ketika stok mencapai batas minimum. |
| FR-16 | Seller dapat melihat ringkasan penjualan berdasarkan transaksi yang memenuhi aturan laporan. |

## 7. User Stories dan Acceptance Criteria
### US-01 — Menjelajahi katalog sebagai Guest
**Sebagai** Guest, **saya ingin** melihat warung dan produk tanpa login, **agar** dapat menemukan barang sebelum membuat akun.

- Given aplikasi dibuka dan pengguna belum login, When halaman utama tampil, Then katalog publik dapat dilihat.
- Given Guest memilih produk, When detail produk dibuka, Then informasi produk yang tersedia ditampilkan.

### US-02 — Menggunakan keranjang sebagai Guest
**Sebagai** Guest, **saya ingin** memasukkan produk ke keranjang, **agar** dapat mengumpulkan barang sebelum checkout.

- Given produk tersedia, When Guest menambahkannya ke keranjang, Then item tercatat di keranjang.
- Given aplikasi ditutup lalu dibuka kembali pada perangkat yang sama, When keranjang dibuka, Then isi keranjang lokal tetap tersedia.
- Given Guest menekan checkout, When belum login, Then sistem meminta login atau registrasi sebagai Buyer.

### US-03 — Melakukan checkout multi-warung
**Sebagai** Buyer, **saya ingin** checkout produk dari beberapa warung, **agar** dapat memesan melalui satu proses.

- Given keranjang berisi produk dari lebih dari satu warung, When Buyer checkout, Then sistem membuat kelompok pesanan terpisah berdasarkan warung.
- Given stok atau harga berubah sebelum checkout dikonfirmasi, When sistem memvalidasi pesanan, Then Buyer diberi informasi perubahan dan tidak dibuatkan pesanan dengan jumlah yang tidak tersedia.

### US-04 — Mengelola produk sebagai Seller
**Sebagai** Seller, **saya ingin** mengelola produk dan stok, **agar** katalog warung tetap akurat.

- Given Seller terautentikasi, When Seller menyimpan produk yang valid, Then produk tersimpan pada warung miliknya.
- Given Seller mencoba mengelola data warung lain, When akses dilakukan, Then sistem menolak akses tersebut.

### US-05 — Memproses pesanan dan stok
**Sebagai** Seller, **saya ingin** memproses pesanan dengan pembaruan stok yang konsisten, **agar** persediaan tidak salah catat.

- Given pesanan akan diproses, When Seller menerima pesanan, Then ketersediaan stok divalidasi dan perubahan stok dicatat secara aman.
- Given stok tidak mencukupi, When pesanan diproses, Then sistem menolak pemrosesan yang menyebabkan stok negatif.
- Given stok telah dikurangi dan pesanan kemudian dibatalkan sesuai aturan, When pembatalan diproses, Then pengembalian stok dilakukan paling banyak satu kali.

### US-06 — Melihat laporan penjualan
**Sebagai** Seller, **saya ingin** melihat ringkasan transaksi, **agar** dapat memantau penjualan warung.

- Given terdapat transaksi yang memenuhi kriteria laporan, When Seller membuka laporan, Then sistem menampilkan ringkasan berdasarkan data transaksi.
- Given transaksi belum memenuhi kriteria selesai dan pembayaran, When laporan dihitung, Then transaksi tersebut tidak dihitung sebagai penjualan terealisasi.

## 8. Non-Functional Requirements
| ID | Kebutuhan | Kriteria verifikasi |
|---|---|---|
| NFR-01 | Keamanan akses | Uji RLS untuk Guest, Buyer, dan Seller; Seller tidak dapat mengakses data warung lain. |
| NFR-02 | Kerahasiaan data | Harga modal tidak tersedia pada akses katalog publik atau Buyer. |
| NFR-03 | Konsistensi stok | Uji pesanan bersamaan dan pastikan stok tidak menjadi negatif. |
| NFR-04 | Penanganan kesalahan | Form dan proses jaringan menampilkan status loading, error, dan data kosong yang sesuai. |
| NFR-05 | Kemudahan penggunaan | Alur utama dapat diuji pada perangkat Android dan setiap aksi utama memiliki umpan balik. |
| NFR-06 | Pemeliharaan kode | Kode mengikuti arsitektur Screen–Provider–Repository yang disepakati. |
| NFR-07 | Konfigurasi aman | Secret tidak dimasukkan ke repository Git. |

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
Hal berikut harus diputuskan kelompok sebelum implementasi terkait:
1. Apakah Seller dapat mendaftar langsung atau harus melalui persetujuan?
2. Apakah satu checkout menghasilkan satu grup transaksi dengan beberapa pesanan warung?
3. Bagaimana aturan pembatalan sebelum dan sesudah stok dikurangi?
4. Kapan pembayaran tunai/COD dianggap terkonfirmasi?
5. Bagaimana rumus ongkos kirim dan apakah tarif ditentukan per warung?
6. Apakah Delivery dapat dipilih per warung dalam satu checkout?
7. Bagaimana penanganan jika hanya sebagian pesanan multi-warung gagal dibuat?
8. Kapan tepatnya laporan omzet dan laba kotor dihitung?
9. Bagaimana status pesanan dan transisi status yang diizinkan?
10. Bagaimana keranjang Guest diperlakukan setelah login?

## 11. Product Acceptance
Produk dapat dinyatakan memenuhi tujuan awal apabila:
- Guest dapat menjelajahi katalog dan menggunakan keranjang.
- Buyer dapat login, checkout, dan memantau pesanan.
- Checkout multi-warung menghasilkan pesanan sesuai warung.
- Seller dapat mengelola warung, produk, dan stok.
- Pemrosesan pesanan terhubung dengan perubahan stok yang aman.
- Akses data dibatasi sesuai role dan kepemilikan.
- Laporan menampilkan transaksi sesuai aturan yang disepakati.
- Seluruh alur utama diuji pada perangkat Android.

## 12. Persetujuan
PRD ini telah ditinjau dan disetujui oleh seluruh anggota kelompok. Dengan demikian, dokumen ini ditetapkan sebagai acuan resmi dalam pengembangan aplikasi Lapakin. Setiap perubahan terhadap kebutuhan dan ruang lingkup aplikasi selanjutnya harus dibahas dan disepakati bersama oleh seluruh anggota kelompok.

| Peran | Nama | Status |
|---|---|---|
| Ketua | [Md. Pradiptha Pradnyaswari] | Disetujui |
| Anggota 2 | Kadek Ayu Aulia | Disetujui |
| Anggota 3 | I Gusti Ayu Putu Jelantik | Disetujui |
| Anggota 4 | Kadek Martini Aristianti | Disetujui |
| Anggota 5 | Gede Rio Virgiawan Saputra | Disetujui |
