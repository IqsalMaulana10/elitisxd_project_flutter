# Elitisxd Backend - Deployment Guide

This document describes how to set up the Elitisxd backend in local development environments and deploy it to production servers (InfinityFree).

---

## Local Development (XAMPP / local Apache)

### Prerequisites
*   PHP 8.2 (configured in XAMPP / local development environments).
*   MySQL Server (phpMyAdmin or native MySQL command line).
*   Apache Server with `mod_rewrite` enabled.

### 1. Database Setup
1.  Open phpMyAdmin (`http://localhost/phpmyadmin`).
2.  Create a database named `elitisxd`.
3.  Import the database schema using the schema template [database/schema.sql](file:///d:/kulyah/project/elitis_bckend/database/schema.sql).
4.  Optionally import local mock users and records using [database/seed.sql](file:///d:/kulyah/project/elitis_bckend/database/seed.sql).

### 2. Configure Database Constants
Modify [config/database.php](file:///d:/kulyah/project/elitis_bckend/config/database.php) or ensure configurations match your local database settings:
```php
private const DB_HOST = '127.0.0.1';
private const DB_NAME = 'elitisxd';
private const DB_USER = 'root';
private const DB_PASS = '';
```

### 3. Configure TMDB API Credentials
Ensure that your read-only TMDB credentials are set in [config/tmdb.php](file:///d:/kulyah/project/elitis_bckend/config/tmdb.php):
```php
defined('TMDB_BEARER_TOKEN') || define('TMDB_BEARER_TOKEN', 'YOUR_TMDB_BEARER_TOKEN');
```

---

## Production Deployment (InfinityFree)

InfinityFree hosting features a standard Apache/MySQL stack. To deploy the backend:

### 1. Database Setup in InfinityFree
1.  Log in to the InfinityFree Control Panel.
2.  Navigate to **MySQL Databases** and create a new database.
3.  Take note of the generated DB details: DB Hostname (e.g. `sql306.infinityfree.com`), DB Name, DB User, and DB Password.
4.  Open phpMyAdmin via the Control Panel, select your new database, and import the SQL schema from [database/schema.sql](file:///d:/kulyah/project/elitis_bckend/database/schema.sql).

### 2. Update Production Configurations
Ensure production constants are updated in [config/database.php](file:///d:/kulyah/project/elitis_bckend/config/database.php) and [config/constants.php](file:///d:/kulyah/project/elitis_bckend/config/constants.php):
*   **Database Credentials:** Update DB host, name, username, and password in `database.php` (already configured to target `sql306.infinityfree.com` host).
*   **Base URL:** In `config/constants.php`, ensure the production URL constant points to your domain:
    ```php
    defined('BASE_URL') || define('BASE_URL', 'https://elitisxd.ct.ws');
    ```

### 3. File Uploads (FTP)
1.  Connect to your InfinityFree hosting account using an FTP Client (such as FileZilla).
2.  Navigate to the public HTML directory (usually `htdocs/`).
3.  Upload all files and folders (excluding local caches and temporary development files) to `htdocs/`.
    *   *Folder structure on host:*
        *   `htdocs/api/`
        *   `htdocs/config/`
        *   `htdocs/controllers/`
        *   `htdocs/core/`
        *   `htdocs/helpers/`
        *   `htdocs/services/`
        *   `htdocs/cache/` (make sure this directory is writable - permission `755` or `777`)
        *   `htdocs/logs/` (make sure writable)

### 4. Verify API Endpoints
Test endpoints in your browser or utilizing API tools (such as Postman or curl):
*   Home feed request:
    `https://elitisxd.ct.ws/api/movie/home`
*   Movie detail request:
    `https://elitisxd.ct.ws/api/movie/detail?id=550`

---

## Troubleshooting

### 404 Route Not Found / 403 Forbidden
*   **Cause:** Apache Rewrite module is disabled, or `.htaccess` is missing.
*   **Fix:** Ensure [api/.htaccess](file:///d:/kulyah/project/elitis_bckend/api/.htaccess) was uploaded correctly. Check that directory indexes options are allowed.

### 500 Internal Server Error
*   **Cause:** PHP syntax error, DB connection failure, or cache directory permissions issues.
*   **Fix:**
    *   Verify database credentials in `config/database.php`.
    *   Ensure the `/cache` folder exists in your htdocs directory and is writable.
    *   Check server logs or temporarily enable debug logs by setting `ini_set('display_errors', '1');` inside `api/index.php`.
