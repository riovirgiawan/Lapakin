# TASKS — LAPAKIN

**Status:** Pembagian tugas telah disepakati oleh ketua dan seluruh anggota kelompok. Setiap anggota bertanggung jawab menyelesaikan tugas sesuai modul yang telah ditentukan.

## Aturan Task
- Satu task memiliki satu penanggung jawab utama.
- Task tidak dimulai jika dependensi/kontrak penting belum tersedia.
- Setiap task memiliki bukti pengujian dan catatan AI Log.
- Perubahan lintas modul harus dikoordinasikan.
- Status awal seluruh task: `TODO`.

## Anggota 1 — Auth, Role, Profil, Navigasi
| ID | Task | Hasil yang diharapkan | Dependensi |
|---|---|---|---|
| T01 | Supabase Auth | Login/logout berjalan | Konfigurasi Supabase |
| T02 | Registrasi Buyer/Seller | Akun dan profil dibuat sesuai alur yang disepakati | Keputusan registrasi Seller |
| T03 | Profil pengguna | Buyer dapat melihat/memperbarui profil | Model profile |
| T04 | Role dan navigasi | Guest/Buyer/Seller diarahkan ke area yang tepat | T01–T03 |

## Anggota 2 — Marketplace dan Keranjang
| ID | Task | Hasil yang diharapkan | Dependensi |
|---|---|---|---|
| T05 | Etalase multi-warung | Data warung tampil dari backend | Model store |
| T06 | Detail warung/produk | Detail dan ketersediaan produk tampil | Model product |
| T07 | Pencarian/filter | Produk dapat dicari dan disaring | T05–T06 |
| T08 | Keranjang lokal multi-warung | Tambah, ubah, hapus, pilih item; tersimpan lokal | Kontrak cart |

## Anggota 3 — Checkout dan Buyer Orders
| ID | Task | Hasil yang diharapkan | Dependensi |
|---|---|---|---|
| T09 | Checkout multi-warung | Checkout menghasilkan pesanan per warung | T08, kontrak order |
| T10 | Pickup/Delivery dan pembayaran | Pilihan sesuai pengaturan warung | Keputusan ongkir/pembayaran |
| T11 | Lokasi dan peta | Buyer dapat memilih lokasi Delivery | T10 |
| T12 | Riwayat/detail pesanan Buyer | Buyer dapat memantau pesanan | T09, status order |

## Anggota 4 — Dashboard dan Manajemen Warung
| ID | Task | Hasil yang diharapkan | Dependensi |
|---|---|---|---|
| T13 | Dashboard dan profil warung | Seller mengelola informasi warung | T01, model store |
| T14 | Pengaturan Delivery/lokasi warung | Layanan dan lokasi warung tersimpan | T13 |
| T15 | Katalog dan foto produk | CRUD produk dan unggah foto | Storage policy, model product |
| T16 | Manajemen stok/notifikasi | Stok dan batas minimum dapat dikelola | Model product, notification |

## Anggota 5 — Pesanan Seller dan Laporan
| ID | Task | Hasil yang diharapkan | Dependensi |
|---|---|---|---|
| T17 | Daftar pesanan masuk | Seller melihat pesanan warungnya | Model order, RLS |
| T18 | Detail dan status pesanan | Detail, lokasi, dan status dapat dikelola | T17, status order |
| T19 | Integrasi stok-transaksi | Pengurangan/pengembalian stok aman dan tercatat | Database function/RPC, T16 |
| T20 | Laporan penjualan | Omzet/laba kotor sesuai definisi yang disepakati | T18, snapshot transaksi |

## Integrasi Lintas Anggota
- T01/T04 ↔ T05: Guest tetap dapat mengakses katalog.
- T04 ↔ T09: checkout memerlukan Buyer.
- T08 ↔ T09: kontrak cart ke checkout harus sama.
- T09 ↔ T17: pesanan checkout tampil pada Seller yang benar.
- T14 ↔ T11: lokasi warung dipakai untuk kebutuhan Delivery.
- T15/T16 ↔ T05/T06: katalog membaca produk dan stok yang benar.
- T16 ↔ T19: pemrosesan transaksi mengubah stok melalui mekanisme aman.
- T18 ↔ T20: data pesanan menjadi sumber laporan.

## Definisi Selesai (Definition of Done)
Task dianggap selesai jika:
1. Kriteria penerimaan task terpenuhi.
2. Tidak ada perubahan di luar ruang lingkup tanpa persetujuan.
3. Loading, error, dan kondisi kosong ditangani sesuai kebutuhan.
4. Pengujian relevan telah dijalankan dan hasilnya dicatat.
5. Kode telah ditinjau dan diintegrasikan melalui workflow Git tim.
6. AI Log diperbarui dan anggota memahami implementasinya.

## Status
Gunakan `TODO`, `IN_PROGRESS`, `REVIEW`, `BLOCKED`, atau `DONE`. Perbarui status dan catatan dependensi ketika pekerjaan berubah.
