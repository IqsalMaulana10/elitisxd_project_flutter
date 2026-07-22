# Database Setup Instructions

Dokumen ini memandu Anda dalam menyiapkan database MySQL untuk backend REST API Elitisxd.

## Prasyarat
- MySQL Server 8.x atau versi MariaDB yang kompatibel (biasanya sudah disediakan di panel InfinityFree / phpMyAdmin).
- Kredensial database (Host, Username, Password, Database Name).

## Langkah Setup di InfinityFree

1. **Buat Database**:
   - Masuk ke **Control Panel InfinityFree**.
   - Cari menu **MySQL Databases**.
   - Buat database baru (misalnya dengan nama akhir `_elitisxd_iqsal`).
   - Catat detail koneksi MySQL (MySQL Hostname, Username, Password).

2. **Masuk ke phpMyAdmin**:
   - Di halaman MySQL Databases InfinityFree, klik tombol **Admin** di sebelah database yang baru saja dibuat. Ini akan membuka phpMyAdmin.

3. **Import Schema (DDL)**:
   - Di phpMyAdmin, klik tab **Import** pada menu navigasi atas.
   - Klik **Choose File** (Pilih File) dan pilih file `database/schema.sql` dari komputer Anda.
   - Gulir ke bawah dan klik tombol **Go** atau **Import** untuk mengeksekusi pembuatan tabel.

4. **Import Data Awal (Seeds)**:
   - Setelah schema berhasil di-import, klik kembali tab **Import**.
   - Pilih file `database/seed.sql` untuk mengimpor data awal (seperti data admin, sample review, dsb.).
   - Klik **Go** atau **Import**.

## Detail Tabel Database

Database ini menggunakan engine **InnoDB** untuk mendukung relasi relasional penuh dengan foreign key:

1. `users`: Menyimpan informasi user dan admin (password disimpan menggunakan hash `password_hash()`).
2. `user_sessions`: Menyimpan session token untuk refresh token JWT.
3. `favorites`: Menyimpan relasi film favorit user berdasarkan `movie_id` TMDB.
4. `watchlists`: Menyimpan relasi film watchlist user.
5. `reviews`: Menyimpan rating (1-5) dan komentar teks dari pengguna untuk film tertentu.
6. `review_likes`: Menyimpan data user yang menyukai (like) review dari user lain.
7. `featured_movies`: Daftar film yang dipilih oleh admin untuk ditampilkan sebagai rekomendasi utama.
8. `banners`: Daftar banner promosi yang diupload admin beserta status aktifnya.
