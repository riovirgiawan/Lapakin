# AGENTS.md — LAPAKIN

## 1. Konteks
Lapakin adalah aplikasi Flutter Android untuk pemesanan multi-warung dan manajemen stok UMKM kampus. Dokumen acuan:
- `docs/input/ide.md`
- `docs/PRD.md`
- `docs/ARCHITECTURE.md`
- `docs/TASKS.md`

Jika dokumen bertentangan, jangan menebak atau mengubah keputusan sepihak. Jelaskan konflik dan minta keputusan tim.

## 2. Aturan Utama
1. Baca dokumen dan kode yang relevan sebelum mengubah file.
2. Kerjakan hanya task yang diberikan.
3. Jangan membuat ulang proyek atau mengganti teknologi tanpa persetujuan.
4. Ikuti arsitektur Screen–Provider–Repository.
5. Jangan melakukan refactor besar di luar ruang lingkup task.
6. Jangan mengubah kontrak database, model, atau modul anggota lain tanpa koordinasi.
7. Jangan mengarang bahwa file, test, commit, atau integrasi sudah dilakukan.
8. Jelaskan file yang dibuat/diubah dan alasan perubahan.
9. Mahasiswa harus memahami kode yang dihasilkan dan memverifikasinya sendiri.

## 3. Aturan Keamanan
- Jangan menaruh password, access token, service-role key, atau secret di source code maupun Git.
- Gunakan konfigurasi lokal yang tidak dilacak Git dan sediakan `.env.example` tanpa nilai rahasia.
- Terapkan Supabase Row Level Security sesuai kepemilikan data.
- Jangan mengekspos harga modal kepada Guest atau Buyer.
- Validasi input dan otorisasi harus dilakukan pada sisi yang tepat; jangan mengandalkan penyembunyian tombol di UI.

## 4. Aturan Implementasi
- Screen hanya menangani tampilan dan interaksi.
- Provider mengelola state, loading, dan error.
- Repository menjadi jalur akses data.
- Jangan melakukan query Supabase langsung dari Screen.
- Tangani loading, error, data kosong, dan kondisi jaringan.
- Gunakan nama tabel, kolom, model, dan status sesuai `docs/ARCHITECTURE.md`.
- Tambahkan atau perbarui pengujian untuk logika penting sesuai ruang lingkup task.

## 5. Alur Sebelum Coding
Sebelum mengubah kode, sampaikan:
1. ID dan tujuan task.
2. File yang akan dibuat/diubah.
3. Alur data Screen → Provider → Repository.
4. Ketergantungan terhadap modul anggota lain.
5. Risiko dan kriteria penerimaan.

Jika task atau kontrak integrasi belum jelas, tanyakan dahulu.

## 6. Alur Setelah Coding
Laporkan:
- Ringkasan implementasi.
- Daftar file yang berubah.
- Cara menjalankan dan menguji.
- Hasil pemeriksaan yang benar-benar dilakukan.
- Hal yang belum selesai atau perlu keputusan.
- Catatan AI Log yang siap disalin.

Jangan mengklaim pengujian berhasil jika belum dijalankan.

## 7. Kolaborasi Git
- Gunakan branch fitur sesuai kesepakatan tim.
- Jangan commit langsung ke branch utama kecuali diizinkan ketua.
- Jangan menghapus atau menimpa perubahan anggota lain.
- Periksa perubahan sebelum commit.
- Gunakan Pull Request untuk integrasi jika workflow tim menerapkannya.

## 8. AI Log (WAJIB)

Setiap kali task, fitur, atau bugfix selesai, AI Agent WAJIB menambahkan catatan baru ke `docs/ai-log/<NIM_atau_Nama>.md` milik anggota yang mengerjakan task tersebut.

Ketentuan:
1. Catatan baru harus ditambahkan di bagian akhir file (append), tidak boleh menghapus, menimpa, atau mengubah catatan lama.
2. Prompt asli dari pengguna harus disalin persis, tanpa diringkas atau diubah.
3. Ringkasan tindakan AI maksimal 4 baris dan mencakup solusi serta file yang dibuat atau diubah.
4. Kolom verifikasi mahasiswa harus disediakan dan dibiarkan untuk diisi mahasiswa setelah menguji aplikasi pada HP serta memahami kode.
5. Jangan memasukkan password, access token, service-role key, atau secret lainnya ke AI Log.
6. Jika menggunakan ChatGPT Web atau AI berbasis browser yang tidak dapat mengubah file proyek secara langsung, mahasiswa WAJIB menyalin catatan AI Log secara manual ke file miliknya sebelum commit.

Format catatan:

### YYYY-MM-DD | TXX - Nama Task

**Prompt Asli Pengguna:**
> Salin prompt asli pengguna secara persis.

**Tindakan AI:**
- Ringkasan solusi.
- File yang dibuat atau diubah.

**Verifikasi Mahasiswa:**
- [ ] Sudah menguji fitur pada HP.
- [ ] Sudah memahami alur dan kode yang dihasilkan.
- Catatan hasil verifikasi: ...

AI tidak boleh mengisi atau mengarang hasil verifikasi mahasiswa.

## 9. Kepatuhan terhadap AIDLC Lembar Kerja

Urutan kerja proyek WAJIB mengikuti tahapan berikut:

1. Seluruh anggota mendiskusikan masalah, pengguna sasaran, solusi, dan batasan proyek. Hasil diskusi dicatat dalam `docs/input/ide.md`.
2. Ketua memimpin tahap perencanaan bersama seluruh anggota. AI harus mengajukan pertanyaan klarifikasi terlebih dahulu. Kelompok menjawab pertanyaan tersebut sebelum AI menyusun PRD.
3. PRD disusun dalam `docs/PRD.md` dan harus disepakati seluruh anggota sebelum implementasi fitur dimulai.
4. Kelompok menyepakati `AGENTS.md` dan `docs/ARCHITECTURE.md`, termasuk rancangan layar, arsitektur, serta skema tabel database sebelum pembagian implementasi.
5. Ketua dan anggota memecah pekerjaan menjadi task kecil dengan ID, penanggung jawab, ruang lingkup file/modul, ketergantungan, dan kriteria pengujian dalam `docs/TASKS.md`. Pembagian task harus ditinjau dan disepakati seluruh anggota sebelum task mulai dikerjakan.
6. Setiap anggota mengerjakan task secara bertahap: satu task, pemeriksaan kode, pengujian pada HP, pemahaman kode, pencatatan AI Log, kemudian commit.
7. Jangan mengerjakan task yang kontrak atau ketergantungannya belum disepakati. Jika terdapat konflik atau keputusan yang belum jelas, tanyakan kepada kelompok terlebih dahulu.
8. Jangan mengarang urutan kegiatan, persetujuan anggota, hasil pengujian, atau kontribusi GitHub. Catat proses yang benar-benar terjadi.
9. Setiap anggota harus mampu menjelaskan dan melakukan perubahan sederhana pada kode hasil pekerjaannya tanpa bantuan AI saat presentasi.

## 10. Kelengkapan Pengumpulan dan Penilaian UAS

AI Agent WAJIB membantu menjaga agar seluruh persyaratan pengumpulan UAS terpenuhi tanpa mengarang atau mengklaim hasil yang belum dilakukan.

1. Pastikan Form 1 sampai Form 6 terisi sesuai kondisi dan kesepakatan kelompok, kemudian disimpan dalam dokumentasi proyek.
2. Pastikan dokumen AIDLC tersedia dan konsisten, meliputi `docs/input/ide.md`, `docs/PRD.md`, `AGENTS.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`, dan direktori `docs/ai-log/`.
3. Pastikan aplikasi memiliki minimal 15 layar aktif dan fungsional sesuai ketentuan worksheet.
4. Pastikan setiap anggota mempunyai task, kontribusi GitHub dari akun masing-masing, AI Log, serta pemahaman terhadap kode yang dikerjakan.
5. Siapkan dan dokumentasikan minimal 3 skenario pengujian negatif. Jangan menyatakan skenario telah berhasil diuji sebelum benar-benar dilakukan.
6. Pastikan alur utama aplikasi diuji pada HP Android dan hasil pengujian dicatat.
7. Pastikan APK release tersedia melalui GitHub Releases dan informasi seluruh anggota kelompok (nama dan NIM) tercantum pada halaman About aplikasi.
8. Siapkan video demo aplikasi berdurasi 5–6 menit sesuai ketentuan UAS.
9. Setiap anggota harus siap menjelaskan alur UI, Provider, Repository, dan database serta melakukan perubahan sederhana pada kode tanpa bantuan AI saat presentasi.
10. Sebelum menyatakan proyek siap dikumpulkan, periksa kembali seluruh persyaratan worksheet. Laporkan kekurangan yang masih ada secara jujur.

AI Agent tidak boleh menganggap suatu persyaratan selesai hanya karena sudah tercantum dalam dokumen. Penyelesaian harus didukung bukti implementasi, pengujian, atau hasil pengumpulan yang benar-benar tersedia.
## 11. Konsistensi Desain UI/UX

Seluruh implementasi antarmuka Lapakin WAJIB mengikuti `docs/UI_GUIDELINES.md`.

### 11.1 Identitas Visual

1. Gunakan palet warna Konsep A sebagai standar desain UI/UX Lapakin yang telah disetujui oleh seluruh lima anggota kelompok:
   - Merah cabai: `#B93824`
   - Oranye: `#E87932`
   - Kuning rempah: `#F5B942`
   - Background krem: `#FFF3E5`
   - Surface putih: `#FFFFFF`
   - Teks cokelat: `#4B3025`
2. Jangan menetapkan warna utama, font, atau gaya visual berbeda secara sepihak.
3. Gunakan Roboto dan Material Design 3 sebagai standar desain aplikasi.
4. Pertahankan karakter hangat, modern, minimalis, dan dekat dengan dunia kuliner serta warung lokal.
5. Seluruh anggota wajib mengikuti standar identitas visual yang telah disepakati dan didokumentasikan dalam `docs/UI_GUIDELINES.md`.

### 11.2 Konsistensi Antarhalaman

1. Seluruh screen Buyer dan Seller harus menggunakan identitas visual yang sama.
2. Gunakan komponen UI bersama jika tersedia.
3. Pertahankan konsistensi warna, tipografi, ukuran tombol, input, card, radius, ikon, dan spasi.
4. Foto produk harus ditampilkan dengan proporsi yang rapi dan tidak terdistorsi.
5. Navigasi, loading, error, empty state, dan status pesanan harus konsisten.
6. Jangan membuat ulang komponen yang sudah tersedia tanpa alasan teknis yang jelas.

### 11.3 Implementasi Tema

1. Tema global dikelola melalui `lib/core/theme/`.
2. Komponen UI bersama dikelola melalui `lib/shared/widgets/`.
3. Hindari hardcode warna dan ukuran yang seharusnya menggunakan konstanta atau tema bersama.
4. Jika membutuhkan variasi komponen, gunakan parameter agar konsistensi tetap terjaga.
5. Perubahan tema atau komponen global harus mempertimbangkan dampaknya terhadap seluruh screen.

### 11.4 Perubahan Desain

1. Perubahan identitas visual dan standar global harus dibahas bersama.
2. Perubahan yang telah disepakati wajib dicatat pada `docs/UI_GUIDELINES.md`.
3. Jangan mengubah desain modul anggota lain secara sepihak.
4. Implementasi harus tetap memperhatikan keterbacaan, aksesibilitas, responsivitas, dan fungsi aplikasi.
5. Desain tidak boleh mengorbankan keamanan atau validasi proses bisnis.

### 11.5 Pemeriksaan UI

Sebelum task UI dinyatakan selesai:
1. Periksa kesesuaian dengan `docs/UI_GUIDELINES.md`.
2. Periksa tampilan pada HP Android.
3. Periksa kondisi normal, loading, error, dan data kosong jika relevan.
4. Pastikan navigasi dan interaksi berfungsi.
5. Catat hasil pengujian sebenarnya dalam AI Log dan dokumentasi task.
