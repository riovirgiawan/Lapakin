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

## 8. AI Log
Setiap anggota mencatat penggunaan AI di `docs/ai-log/` sesuai file masing-masing. Catat prompt asli, ringkasan tindakan, file yang berubah, dan verifikasi mahasiswa. Jangan merekayasa catatan atau memasukkan secret.
