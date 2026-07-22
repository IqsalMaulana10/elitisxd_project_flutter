# Elitisxd Backend REST API

REST API Backend Native PHP 8.x untuk aplikasi mobile Flutter **Elitisxd**. Backend ini bertindak sebagai perantara aman (proxy) antara aplikasi Flutter, database MySQL, dan TMDB (The Movie Database) API. Dengan desain ini, API Key TMDB disimpan dengan aman di server dan tidak pernah diekspos ke klien.

## Arsitektur Sistem

```
Flutter (Client)
      │
      ▼  (HTTP REST Request / JSON / JWT)
REST API PHP (elitis_backend)
      │
      ├── (MySQL Connection PDO) ──> MySQL Database
      └── (HTTP cURL / JSON) ──────> TMDB API
```

---

## Fitur Utama

- **PHP 8.x Native & MVC-Service Pattern**: Struktur kode terorganisir rapi tanpa framework tambahan (seperti Laravel/Lumen), membuatnya sangat ringan dan kompatibel penuh dengan shared hosting gratis seperti InfinityFree.
- **JWT (JSON Web Token) Authentication**: Mengamankan endpoint privat menggunakan autentikasi Bearer Token (Access Token & Refresh Token).
- **TMDB Proxy & Caching System**: Meneruskan permintaan film (popular, trending, detail, dsb.) ke TMDB secara aman, dengan sistem cache lokal berbasis file untuk menghemat kuota request API.
- **SQL Injection Protection**: Menggunakan objek `PDO` dengan prepared statements untuk setiap query database.
- **CORS & Preflight Handling**: Terintegrasi penuh dengan penanganan CORS (`OPTIONS` requests) agar Flutter Web maupun Android Emulator dapat mengakses backend tanpa kendala.

---

## Struktur Folder

```
elitis_backend/
├── .htaccess                     # Konfigurasi rewrite rule & proteksi direktori
├── index.php                     # Default route / API health check
├── README.md                     # File dokumentasi utama ini
│
├── api/                          # HTTP Endpoint Entry Points (Endpoints)
│   ├── health.php                # Status online backend
│   ├── auth/                     # Register, Login, Logout, Refresh Token
│   ├── movie/                    # Popular, Trending, Top Rated, Detail, Search, dsb.
│   ├── favorite/                 # Add, Remove, List favorite movies
│   ├── watchlist/                # Add, Remove, List watchlists
│   ├── review/                   # CRUD reviews & likes
│   ├── profile/                  # Fetch & edit user profile
│   └── admin/                    # Dashboard stats, user management, banner management
│
├── cache/                        # Penyimpanan cache TMDB lokal (.json)
│   ├── movies/
│   ├── genres/
│   └── trending/
│
├── config/                       # Konfigurasi Database, TMDB, & JWT
│   ├── database.php
│   ├── tmdb.php
│   ├── app.php
│   ├── jwt.php
│   └── constants.php             # Konstanta global aplikasi
│
├── controllers/                  # Controller layer (Format HTTP request/response)
├── database/                     # SQL script (schema & dummy data seed)
├── helpers/                      # Fungsi utilitas (response, validator, upload, JWT)
├── logs/                         # Error, API, & Activity log files
├── middleware/                   # JWT, CORS, Role-based, & Rate Limit middleware
├── models/                       # Model layer (Interaksi database SQL PDO)
├── services/                     # Service layer (Logika bisnis & integrasi TMDB)
└── uploads/                      # Penyimpanan upload gambar profil & banner
```

---

## Cara Instalasi Lokal (XAMPP / Laragon)

1. **Clone/Download Project**:
   Letakkan folder `elitis_backend` di dalam direktori `htdocs/` (XAMPP) atau `www/` (Laragon).

2. **Setup Database**:
   - Buka `phpMyAdmin` lokal.
   - Buat database baru bernama `elitisxd_db`.
   - Import file `database/schema.sql` terlebih dahulu, lalu dilanjutkan dengan mengimpor `database/seed.sql`.

3. **Konfigurasi Aplikasi**:
   Salin atau edit file di folder `config/` berikut:
   - **`config/database.php`**: Ubah username, password, nama database, dan host sesuai setup MySQL lokal Anda.
   - **`config/tmdb.php`**: Masukkan API Key TMDB (Read Access Token v4 atau API Key v3) Anda.
   - **`config/jwt.php`**: Ubah secret key dengan string acak yang kuat.

4. **Uji Coba**:
   Akses `http://localhost/elitis_backend/api/health.php` di browser Anda. Output harus berupa:
   ```json
   {
     "success": true,
     "status": "online"
   }
   ```

---

## Konfigurasi Penting

### 1. Database (`config/database.php`)
```php
return [
    'host' => 'localhost',
    'db_name' => 'if0_42384267_elitisxd_iqsal',
    'username' => 'root',
    'password' => '',
    'charset' => 'utf8mb4'
];
```

### 2. TMDB API (`config/tmdb.php`)
```php
return [
    'api_key' => 'YOUR_TMDB_API_KEY_HERE',
    'bearer_token' => 'YOUR_TMDB_BEARER_TOKEN_HERE',
    'base_url' => 'https://api.themoviedb.org/3'
];
```

---

## Cara Deploy ke InfinityFree

1. **Login & Buka File Manager**:
   Masuk ke Client Area InfinityFree dan buka **Online File Manager** (atau gunakan FTP Client seperti FileZilla).

2. **Upload File ke htdocs**:
   Upload seluruh isi folder `elitis_backend` (termasuk file `.htaccess` yang tersembunyi) langsung ke dalam folder **`htdocs/`** di server hosting Anda.

3. **Setup Database di Panel**:
   - Buka menu **MySQL Databases** di control panel InfinityFree.
   - Buat database baru.
   - Klik **Admin** untuk membuka phpMyAdmin online.
   - Import `database/schema.sql` dan `database/seed.sql` sesuai instruksi di [database/README.md](file:///d:/kulyah/project/elitis_bckend/database/README.md).

4. **Update Konfigurasi Server**:
   Edit file `config/database.php` dan `config/tmdb.php` langsung di server manager/FTP menggunakan kredensial database hosting InfinityFree Anda.

5. **Hak Akses Folder (Permissions)**:
   Pastikan folder `uploads/` dan subfoldernya serta folder `cache/` dan `logs/` memiliki permission `755` atau `777` agar PHP dapat menulis file baru (cache JSON & gambar upload).

---

## Daftar Endpoint REST API

Semua endpoint mengembalikan respon JSON terstandardisasi dengan format:
`{"success": true/false, "message": "...", "data": {...}}`.

### 1. Public & Health Check
- `GET /api/health.php` - Cek status konektivitas & kesehatan API.

### 2. Autentikasi (`api/auth/`)
- `POST /api/auth/register.php` - Registrasi pengguna baru.
- `POST /api/auth/login.php` - Login pengguna, mengembalikan Access Token JWT & Refresh Token.
- `POST /api/auth/refresh_token.php` - Memperbarui Access Token yang kadaluarsa menggunakan Refresh Token.
- `POST /api/auth/logout.php` - Mengakhiri session dan menghapus token di database.

### 3. Film (`api/movie/`)
- `GET /api/movie/popular.php` - Mendapatkan daftar film populer.
- `GET /api/movie/trending.php` - Mendapatkan daftar film trending (harian/mingguan).
- `GET /api/movie/top_rated.php` - Mendapatkan daftar film rating tertinggi.
- `GET /api/movie/upcoming.php` - Mendapatkan daftar film yang akan datang.
- `GET /api/movie/search.php?query=...` - Mencari film berdasarkan kata kunci.
- `GET /api/movie/detail.php?id=...` - Mendapatkan detail film lengkap beserta cast, video, dsb.
- `GET /api/movie/featured_movies.php` - Mendapatkan daftar film rekomendasi admin lokal.

### 4. Favorit (`api/favorite/`) - *Memerlukan JWT*
- `POST /api/favorite/add.php` - Menambahkan film ke daftar favorit.
- `POST /api/favorite/remove.php` - Menghapus film dari daftar favorit.
- `GET /api/favorite/list.php` - Mengambil daftar film favorit user saat ini.

### 5. Watchlist (`api/watchlist/`) - *Memerlukan JWT*
- `POST /api/watchlist/add.php` - Menambahkan film ke watchlist.
- `POST /api/watchlist/remove.php` - Menghapus film dari watchlist.
- `GET /api/watchlist/list.php` - Mengambil daftar watchlist user saat ini.

### 6. Review & Rating (`api/review/`)
- `POST /api/review/create.php` (*JWT*) - Menulis ulasan & rating untuk film.
- `POST /api/review/update.php` (*JWT*) - Memperbarui ulasan yang pernah ditulis.
- `POST /api/review/delete.php` (*JWT*) - Menghapus ulasan.
- `GET /api/review/list.php?movie_id=...` - Mengambil daftar review film beserta status like.

### 7. Profil User (`api/profile/`) - *Memerlukan JWT*
- `GET /api/profile/profile.php` - Mengambil profil user aktif saat ini.
- `POST /api/profile/update_profile.php` - Mengubah nama, username, email, atau mengupload foto profil baru.
- `POST /api/profile/change_password.php` - Mengubah password pengguna.

### 8. Backoffice Admin (`api/admin/`) - *Memerlukan JWT (Role: Admin)*
- `GET /api/admin/dashboard.php` - Statistik jumlah user, total review, total film favorit, dsb.
- `GET /api/admin/users.php` - Mengelola (list, ban, unban) user.
- `POST /api/admin/featured_movies.php` - Mengelola list film rekomendasi utama.
- `POST /api/admin/banners.php` - Mengelola promosi banner (upload banner baru, ubah status).
- `GET /api/admin/reviews.php` - Memantau dan menghapus review melanggar aturan.
