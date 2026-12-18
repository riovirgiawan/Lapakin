# UI Guidelines — Lapakin

## 1. Tujuan

Dokumen ini menjadi pedoman identitas visual dan standar antarmuka pengguna (UI) aplikasi Lapakin. Seluruh anggota kelompok wajib menjadikannya acuan ketika mengembangkan halaman, komponen, dan fitur aplikasi.

Tujuan utama:
- Menjaga konsistensi tampilan seluruh halaman.
- Membentuk identitas visual khas marketplace kuliner dan warung lokal.
- Membuat aplikasi mudah digunakan oleh Buyer dan Seller.
- Menghindari perbedaan desain antarmodul yang dikerjakan anggota berbeda.

## 2. Status Rancangan

- Nama aplikasi: Lapakin.
- Kandidat identitas visual: Konsep A — Merah Cabai, Oranye, dan Krem.
- Konsep A telah dipilih kelompok sebagai kandidat identitas visual.
- Rancangan pedoman ini telah disetujui untuk dijadikan dasar pembahasan dan implementasi.
- Penguncian standar final mengikuti konfirmasi seluruh anggota kelompok.
- Tanggal penyusunan: 17 Desember 2026.

## 3. Identitas Merek

### 3.1 Karakter Merek

Lapakin merupakan aplikasi pemesanan multi-warung dan pengelolaan stok UMKM kampus.

Karakter visual yang ingin dibangun:
- Hangat dan bersahabat.
- Modern dan minimalis.
- Praktis dan mudah digunakan.
- Dekat dengan kehidupan warung dan kuliner lokal.
- Profesional untuk kebutuhan pengelolaan usaha.

### 3.2 Slogan Kandidat

"Dari warung lokal, untuk semua."

Slogan ini merupakan kandidat tagline dan dapat disesuaikan berdasarkan pembahasan kelompok.

### 3.3 Logo

Arah desain logo:
- Menggunakan ikon warung sederhana atau kombinasi ikon warung dan unsur kuliner.
- Nama Lapakin harus mudah dibaca.
- Bentuk sederhana agar tetap jelas pada ukuran kecil.
- Tidak menggunakan terlalu banyak detail.
- Logo harus konsisten pada halaman Buyer dan Seller.

Logo final dibuat dan disepakati secara terpisah sebelum digunakan sebagai aset resmi aplikasi.

## 4. Sistem Warna

Palet utama menggunakan nuansa merah cabai, oranye, kuning rempah, dan krem.

| Nama | Kode HEX | Penggunaan |
|---|---|---|
| Primary / Merah Cabai | #B93824 | Tombol utama, identitas merek, navigasi aktif |
| Secondary / Oranye | #E87932 | Aksen, kategori, elemen pendukung |
| Accent / Kuning Rempah | #F5B942 | Sorotan, promo, informasi khusus |
| Background / Krem | #FFF3E5 | Latar belakang halaman |
| Surface / Putih | #FFFFFF | Card, formulir, dialog |
| Text / Cokelat | #4B3025 | Teks utama dan judul |

### 4.1 Aturan Penggunaan Warna

1. Merah cabai merupakan warna identitas utama Lapakin.
2. Gunakan merah cabai secara terarah, terutama pada tindakan utama dan elemen identitas.
3. Oranye digunakan sebagai aksen, bukan pengganti warna utama.
4. Kuning rempah digunakan untuk menonjolkan informasi tertentu.
5. Krem menjadi warna latar utama agar tampilan terasa hangat.
6. Putih digunakan untuk menjaga keterbacaan card dan formulir.
7. Cokelat digunakan sebagai warna teks utama.
8. Hindari penggunaan seluruh warna aksen secara berlebihan dalam satu halaman.
9. Pastikan kontras teks dan latar belakang tetap nyaman dibaca.

## 5. Tipografi

Font utama: Roboto.

Standar ukuran awal:

| Elemen | Ukuran | Ketebalan |
|---|---:|---|
| Judul halaman | 22–24 px | Semibold |
| Subjudul | 16–18 px | Medium |
| Isi utama | 14–16 px | Regular |
| Label | 12–14 px | Medium |
| Informasi tambahan | 12–14 px | Regular |

Aturan:
- Gunakan hierarki teks yang konsisten.
- Hindari terlalu banyak variasi ukuran dan ketebalan.
- Informasi penting seperti harga dan status pesanan harus mudah ditemukan.
- Gunakan format Rupiah yang konsisten.

## 6. Tata Letak dan Spasi

Standar awal:
- Padding horizontal halaman: 16 px.
- Jarak antarbagian: 16–24 px.
- Jarak antar-komponen: 8–16 px.
- Tinggi tombol utama: 50–52 px.
- Tinggi input: sekitar 56 px.
- Radius card: 16 px.
- Radius tombol dan input: 12 px.

Gunakan kelipatan 4 atau 8 px untuk menjaga konsistensi jarak.

Tampilan harus responsif dan tetap nyaman pada berbagai ukuran layar Android.

## 7. Komponen UI Bersama

Komponen yang digunakan lintas halaman:

| Komponen | Tanggung Jawab |
|---|---|
| AppButton | Tombol utama, sekunder, dan tindakan lain |
| AppTextField | Input teks dan formulir |
| AppCard | Wadah informasi dan konten |
| AppAppBar | Header halaman |
| AppStatusBadge | Label status pesanan dan informasi |
| AppLoading | Indikator proses |
| AppEmptyState | Tampilan ketika data kosong |

Aturan:
1. Gunakan komponen bersama jika fungsinya sudah tersedia.
2. Hindari membuat komponen serupa dengan tampilan berbeda pada setiap modul.
3. Komponen bersama harus mendukung kebutuhan Buyer dan Seller.
4. Perubahan desain global sebaiknya dilakukan pada komponen atau tema bersama.
5. Komponen harus memiliki kondisi loading, error, disabled, atau empty jika relevan.

## 8. Gaya Tombol dan Formulir

### Tombol Utama
- Background merah cabai.
- Teks putih.
- Digunakan untuk tindakan utama, misalnya Login, Daftar, Checkout, dan Simpan.

### Tombol Sekunder
- Background putih atau transparan.
- Teks merah cabai.
- Border dapat digunakan jika diperlukan.

### Tombol Destruktif
- Gunakan warna merah dengan penekanan yang jelas.
- Tampilkan konfirmasi sebelum tindakan penting seperti pembatalan atau penghapusan.

### Input
- Gunakan latar putih.
- Label dan petunjuk harus jelas.
- Tampilkan validasi kesalahan di dekat input terkait.
- Password memiliki kontrol untuk menampilkan atau menyembunyikan teks.

## 9. Foto Produk dan Konten Kuliner

1. Foto produk menjadi fokus utama pada katalog dan detail produk.
2. Gunakan rasio gambar yang konsisten dalam satu jenis daftar.
3. Gambar harus memiliki ukuran dan pemotongan yang rapi.
4. Gunakan placeholder jika foto belum tersedia.
5. Hindari gambar yang terdistorsi.
6. Nama, harga, dan ketersediaan produk harus mudah dibaca.
7. Jangan menggunakan foto ilustrasi sebagai pengganti foto produk nyata tanpa penjelasan.

## 10. Navigasi

### Buyer

Navigasi utama:
- Beranda.
- Keranjang.
- Pesanan.
- Profil.

### Seller

Navigasi utama:
- Dashboard.
- Produk.
- Pesanan.
- Laporan.

Aturan:
- Navigasi harus konsisten pada seluruh halaman dalam peran yang sama.
- Indikator halaman aktif menggunakan warna primary.
- Ikon dan label harus mudah dikenali.
- Guest tetap dapat menjelajahi katalog tanpa harus login.

## 11. Warna Status Pesanan

Warna status merupakan warna semantik dan dapat berbeda dari palet merek utama.

| Status | Warna | Makna |
|---|---|---|
| Menunggu Konfirmasi | Amber | Menunggu tindakan Seller |
| Diproses | Biru | Pesanan sedang diproses |
| Siap Diambil | Teal | Pesanan siap diambil |
| Dalam Pengantaran | Ungu | Pesanan sedang diantar |
| Selesai | Hijau | Pesanan selesai |
| Dibatalkan | Merah | Pesanan dibatalkan |

Warna status harus digunakan konsisten pada riwayat, detail pesanan, dan dashboard Seller.

## 12. Pedoman Halaman Buyer dan Seller

### Buyer

Fokus visual:
- Menemukan warung dan produk dengan mudah.
- Foto produk terlihat jelas.
- Harga dan ketersediaan mudah ditemukan.
- Proses keranjang dan checkout sederhana.
- Status pesanan mudah dipahami.

### Seller

Fokus visual:
- Informasi operasional mudah dibaca.
- Ringkasan pesanan dan penjualan terlihat jelas.
- Pengelolaan produk dan stok praktis.
- Peringatan stok menipis mudah dikenali.
- Informasi biaya modal dan keuntungan hanya ditampilkan kepada Seller pemilik warung.

Kedua peran menggunakan palet, tipografi, radius, dan komponen dasar yang sama.

## 13. Penerapan pada Seluruh Screen

Pedoman ini berlaku untuk seluruh screen Lapakin:

1. Login.
2. Registrasi.
3. Profil Buyer.
4. Beranda dan daftar warung.
5. Detail Warung.
6. Detail Produk.
7. Keranjang.
8. Checkout.
9. Lokasi dan Peta.
10. Riwayat Pesanan Buyer.
11. Detail Pesanan Buyer.
12. Dashboard Seller.
13. Profil dan Pengaturan Warung.
14. Daftar Produk.
15. Tambah/Edit Produk.
16. Manajemen Stok.
17. Pesanan Masuk Seller.
18. Detail Pesanan Seller.
19. Laporan Penjualan.

## 14. Struktur Implementasi Flutter

Rencana struktur tema dan komponen bersama:

```text
lib/
├── core/
│   └── theme/
│       ├── app_colors.dart
│       ├── app_text_styles.dart
│       ├── app_spacing.dart
│       └── app_theme.dart
│
└── shared/
    └── widgets/
        ├── app_button.dart
        ├── app_text_field.dart
        ├── app_card.dart
        ├── app_app_bar.dart
        ├── app_status_badge.dart
        ├── app_loading.dart
        └── app_empty_state.dart
```

Implementasi menggunakan Material Design 3 dan tema global Flutter.

Struktur ini merupakan rancangan awal dan dapat disesuaikan tanpa mengubah prinsip konsistensi desain.

## 15. Aturan Kolaborasi Desain

1. Setiap anggota wajib membaca dokumen ini sebelum mengembangkan screen.
2. Jangan menetapkan palet warna atau tipografi berbeda secara sepihak.
3. Gunakan tema dan komponen bersama.
4. Jika membutuhkan komponen baru, periksa dahulu apakah komponen serupa sudah tersedia.
5. Perubahan standar desain global harus dibahas dan dicatat.
6. Perubahan desain tidak boleh mengganggu fungsi, aksesibilitas, atau keamanan aplikasi.
7. Setiap anggota bertanggung jawab memastikan hasil implementasinya sesuai pedoman.

## 16. Evaluasi dan Persetujuan

Dokumen ini menjadi acuan desain awal Lapakin.

Sebelum ditetapkan sebagai standar final:
- Seluruh anggota meninjau palet warna dan identitas merek.
- Seluruh anggota meninjau konsistensi Buyer dan Seller.
- Seluruh anggota menyetujui komponen UI bersama.
- Perubahan hasil pembahasan dicatat dalam dokumen ini.

Persetujuan final dicatat setelah benar-benar dilakukan oleh seluruh anggota kelompok.
