# AI-LOG ANGGOTA 1 — MD. PRADIPTHA PRADNYASWARI

## 17 Desember 2026 | T01 — Supabase Authentication

**Prompt Asli Pengguna:**

Saya sedang mengerjakan proyek UAS Flutter Lapakin. Saya bertanggung jawab sebagai Anggota 1 dengan tugas T01 yaitu Supabase Authentication. Bantu saya menyiapkan dan mengimplementasikan autentikasi menggunakan Supabase Auth, termasuk konfigurasi koneksi Supabase, login, logout, serta pengelolaan sesi pengguna. Implementasi harus mengikuti arsitektur Screen–Provider–Repository dan ketentuan pada AGENTS.md serta ARCHITECTURE.md. Bimbing saya secara bertahap dan jelaskan kode yang dibuat agar saya memahaminya.

**Tindakan AI:**
- Membantu menyiapkan konfigurasi koneksi Supabase menggunakan URL dan Publishable Key melalui `--dart-define`.
- Membantu mengimplementasikan proses autentikasi login dan logout.
- Menghubungkan aplikasi Flutter dengan Supabase Auth melalui Repository dan Provider.
- Membantu memeriksa konfigurasi dan menjalankan analisis kode.

**Verifikasi Mahasiswa:**
- [x] Konfigurasi Supabase berhasil dijalankan.
- [x] Login menggunakan akun terdaftar berhasil diuji.
- [x] Logout berhasil diuji.
- [x] `flutter analyze` berhasil.
- [ ] Mahasiswa mampu menjelaskan alur UI → Provider → Repository → Supabase secara mandiri.

**Catatan:** Pengujian dilakukan menggunakan Supabase lokal. Kredensial tidak boleh dimasukkan ke repository.

---

## 17 Desember 2026 | T02 — Registrasi Buyer dan Seller

**Prompt Asli Pengguna:**

Lanjutkan pengerjaan proyek Lapakin untuk tugas T02, yaitu registrasi Buyer dan Seller. Buat fitur registrasi yang memungkinkan pengguna memilih jenis akun Buyer atau Seller. Hubungkan formulir registrasi dengan Supabase Auth dan pastikan data pengguna otomatis dibuat pada tabel profiles dengan role sesuai pilihan registrasi. Ikuti struktur Screen–Provider–Repository, aturan RLS, dan keputusan kelompok yang sudah tercatat dalam dokumen proyek. Bimbing saya langkah demi langkah dan jangan mengubah keputusan yang sudah disepakati kelompok.

**Tindakan AI:**
- Membantu membuat fitur registrasi menggunakan Supabase Auth.
- Menghubungkan formulir registrasi dengan AuthRepository dan AuthProvider.
- Menambahkan pilihan role Buyer dan Seller saat registrasi.
- Membantu menghubungkan trigger database agar data pengguna baru otomatis dibuat pada tabel `profiles`.

**Verifikasi Mahasiswa:**
- [x] Registrasi akun Buyer berhasil diuji pada HP Android.
- [x] Registrasi akun Seller berhasil diuji pada HP Android.
- [x] Login menggunakan akun Buyer berhasil.
- [x] Login menggunakan akun Seller berhasil.
- [x] Data profil berhasil dibuat pada tabel `profiles`.
- [x] Relasi `profiles.id` dengan `auth.users.id` berhasil diverifikasi.
- [x] Role Buyer dan Seller sesuai dengan pilihan saat registrasi.
- [ ] Mahasiswa mampu menjelaskan alur registrasi, penyimpanan profil, dan trigger database secara mandiri.

**Catatan:** Pengujian menggunakan Supabase lokal. Registrasi Buyer dan Seller menghasilkan profil dengan ID yang sesuai dengan pengguna Supabase Auth.

---

## 17 Desember 2026 | T03 — Profil Buyer dan Seller

**Prompt Asli Pengguna:**

Lanjutkan pengerjaan Lapakin untuk tugas T03, yaitu Profil Buyer. Buat halaman profil yang mengambil dan menampilkan nama lengkap, email, dan role dari pengguna yang sedang login. Hubungkan halaman dengan ProfileProvider dan ProfileRepository. Tambahkan fitur Edit Profil agar pengguna dapat mengubah nama lengkapnya, tetapi email dan role tidak boleh diubah melalui fitur tersebut. Tambahkan validasi nama wajib diisi dan minimal 3 karakter dengan pesan yang muncul tepat di bawah kolom input. Pastikan perubahan tersimpan di Supabase dan tetap ada setelah pengguna logout lalu login kembali. Ikuti UI Guidelines dan arsitektur proyek Lapakin. Bimbing saya bertahap serta bantu pengujian di HP Android.

**Tindakan AI:**
- Membantu mengimplementasikan pengambilan data profil pengguna yang sedang login melalui ProfileRepository.
- Membantu mengelola data profil, loading, error, dan pembaruan nama melalui ProfileProvider.
- Menambahkan fitur Edit Profil untuk mengubah nama lengkap tanpa mengubah email dan role.
- Menambahkan validasi nama langsung di bawah kolom input agar pesan tampil utuh pada layar HP.

**Verifikasi Mahasiswa:**
- [x] Nama lengkap, email, dan role berhasil ditampilkan.
- [x] Edit nama berhasil diuji pada HP Android.
- [x] Nama baru tersimpan pada Supabase.
- [x] Nama pada halaman Buyer/Seller ikut diperbarui.
- [x] Nama kosong ditolak dengan pesan "Nama wajib diisi."
- [x] Nama kurang dari 3 karakter ditolak dengan pesan "Nama minimal 3 karakter."
- [x] Nama tetap tersimpan setelah logout dan login kembali.
- [x] Email tetap tidak berubah setelah edit nama.
- [x] Role tetap tidak berubah setelah edit nama.
- [x] `flutter analyze` berhasil tanpa masalah.
- [x] Mahasiswa memahami konsep utama implementasi melalui pemeriksaan pemahaman kode.
- [ ] Mahasiswa mampu menjelaskan dan memodifikasi kode secara mandiri tanpa bantuan AI.

**Verifikasi Pemahaman Konsep oleh Mahasiswa:**
- [x] Memahami alur Screen–Provider–Repository pada fitur profil.
- [x] Memahami fungsi filter `.eq('id', user.id)` dan pengambilan data profil.
- [x] Memahami fungsi `notifyListeners()` dalam pembaruan UI.
- [x] Memahami pembatasan perubahan nama, email, dan role.
- [x] Memahami proses pengambilan ulang profil setelah pembaruan.
- [x] Memahami penanganan error menggunakan `try-catch-finally`.
- [x] Memahami fungsi RLS dalam membatasi akses data profil.

**Catatan hasil pemeriksaan:**
Pemahaman diperiksa melalui tujuh pertanyaan konseptual. Mahasiswa dapat menjawab seluruh pertanyaan dengan benar setelah mendapatkan penjelasan mengenai pembagian tanggung jawab ProfileProvider dan ProfileRepository.

**Pengujian Tambahan RLS Profil:**
- Buyer A mencoba membaca profil Buyer B: 0 baris dikembalikan.
- Buyer A mencoba memperbarui profil Buyer B: 0 baris diperbarui.
- Pengujian menggunakan role `authenticated` dengan identitas Buyer A melalui simulasi di SQL Editor.
- Pengujian diakhiri dengan `ROLLBACK` sehingga data Buyer B tidak berubah.
- Hasil: LULUS. Akses terhadap profil pengguna lain berhasil dibatasi oleh RLS.

---

## 17 Desember 2026 | T04 — Navigasi Berdasarkan Role dan Halaman Awal

**Prompt Asli Pengguna:**

aku udah coba login pake akun seller dan buyer, sudah sesuai dengan rolenya, muncul halaman, selamat datang, role, saya maunya sih namanya ya nantik, dan ada buttom profil, di pencet sudah sesuai dengan yang diloginkan, ada tanda padan di halaman, menuju ke selamat di lapakin ada buttom jelajahi warung dan masuk atau daftar ada double, di atas juga ada, yang mana bagusan di tetepin ya, pas aku pencet buttom jelajahi warung, muncul pesan katalog warung akan tersedia pada tahap berikutnya

**Tindakan AI:**
- Membantu menyesuaikan navigasi login berdasarkan role dari tabel `profiles`.
- Menghubungkan sapaan Buyer dan Seller dengan `profiles.full_name`.
- Membantu merapikan halaman Guest dengan menghilangkan tombol masuk yang duplikat.
- Mempertahankan navigasi Profil dan Logout.

**Verifikasi Mahasiswa:**
- [x] Login Buyer diuji pada HP Android.
- [x] Login Seller diuji pada HP Android.
- [x] Nama dan role sesuai dengan akun yang login.
- [x] Profil menampilkan data akun yang benar.
- [ ] Mahasiswa mampu menjelaskan alur navigasi berdasarkan role secara mandiri.

**Catatan:**
- Katalog warung masih berupa placeholder dan belum diimplementasikan.
- Implementasi katalog merupakan bagian pekerjaan Anggota 2, yaitu T05–T07.
- Navigasi dari halaman awal menuju katalog perlu diuji kembali setelah integrasi dengan pekerjaan Anggota 2.

---

## Catatan Umum Anggota 1

1. Pengerjaan mencakup T01, T02, T03, dan T04 sesuai pembagian tugas.
2. Pengujian dilakukan pada HP Android menggunakan Supabase lokal.
3. Checklist pemahaman konsep tidak otomatis berarti mahasiswa sudah mampu menjelaskan dan memodifikasi seluruh kode secara mandiri tanpa AI.
4. Setiap perubahan, pengujian, dan hasil review harus dicatat secara jujur.
5. Prompt yang diberi label **Prompt Asli Pengguna** harus sesuai dengan pesan asli dalam percakapan.
6. Status task harus mengikuti kriteria penerimaan, hasil pengujian, review, dan integrasi Git kelompok.
7. T04 masih memiliki pekerjaan integrasi dengan katalog warung milik Anggota 2.

**Catatan Integrasi Lintas Anggota:**
- Anggota 2 dapat melanjutkan T05–T07 dengan mengikuti kontrak navigasi Guest, Buyer, dan Seller.
- Anggota 3 perlu memastikan checkout hanya dapat dilakukan oleh Buyer yang sudah login.
- Perubahan Auth, Profile, role, atau navigasi harus dikoordinasikan dengan Anggota 1 agar tidak merusak implementasi yang sudah ada.

**Status keseluruhan Anggota 1:**
- T01: REVIEW — menunggu pemeriksaan pemahaman kode dan review integrasi.
- T02: REVIEW — menunggu pemeriksaan pemahaman kode dan review integrasi.
- T03: REVIEW — implementasi dan pengujian utama telah dilakukan; masih perlu pemeriksaan kemampuan mandiri serta review integrasi.
- T04: IN_PROGRESS — navigasi dasar telah berjalan, tetapi integrasi katalog masih menunggu Anggota 2.

Tidak ada task yang dinyatakan DONE hanya berdasarkan keberhasilan menjalankan aplikasi. Penetapan DONE mengikuti Definition of Done pada dokumen proyek Lapakin.

**Catatan Pemahaman Mahasiswa:**

Checklist pemahaman kode yang belum dicentang bukan berarti mahasiswa tidak memahami implementasi yang telah dibuat. Mahasiswa sudah mengikuti proses pengerjaan, mempelajari penjelasan kode, dan melakukan pengujian bersama AI. Namun, pemahaman secara menyeluruh masih dalam proses karena pengerjaan task belum seluruhnya selesai dan belum mencapai status DONE sesuai Definition of Done proyek Lapakin.

Verifikasi pemahaman akan dilanjutkan setelah implementasi, pengujian, review, dan integrasi task selesai. Mahasiswa diharapkan mampu menjelaskan alur kode serta memahami dan melakukan perubahan secara mandiri tanpa selalu bergantung pada AI.