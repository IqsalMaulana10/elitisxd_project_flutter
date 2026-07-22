<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Global Application Configuration
 * ----------------------------------------------------------
 * Project  : Elitisxd
 * Version  : 1.0.0
 * Author   : Iqsal Maulana
 * ==========================================================
 */

/*
|--------------------------------------------------------------------------
| Application Environment
|--------------------------------------------------------------------------
|
| development : Digunakan saat proses pengembangan
| production  : Digunakan setelah di-upload ke server
|
*/

defined('APP_ENV') || define('APP_ENV', 'development');

/*
|--------------------------------------------------------------------------
| Debug Mode
|--------------------------------------------------------------------------
|
| true  : Menampilkan seluruh error PHP
| false : Menyembunyikan error (Production)
|
*/

defined('APP_DEBUG') || define('APP_DEBUG', true);

/*
|--------------------------------------------------------------------------
| Application Information
|--------------------------------------------------------------------------
*/

defined('APP_NAME')      || define('APP_NAME', 'Elitisxd');
defined('APP_VERSION')   || define('APP_VERSION', '1.0.0');
defined('API_VERSION')   || define('API_VERSION', 'v1');

/*
|--------------------------------------------------------------------------
| Timezone & Locale
|--------------------------------------------------------------------------
*/

date_default_timezone_set('Asia/Jakarta');

defined('APP_TIMEZONE') || define('APP_TIMEZONE', 'Asia/Jakarta');
defined('APP_LOCALE')   || define('APP_LOCALE', 'id_ID');

/*
|--------------------------------------------------------------------------
| Character Encoding
|--------------------------------------------------------------------------
*/

defined('APP_CHARSET') || define('APP_CHARSET', 'UTF-8');

if (function_exists('mb_internal_encoding')) {
    mb_internal_encoding(APP_CHARSET);
}

/*
|--------------------------------------------------------------------------
| Session Configuration
|--------------------------------------------------------------------------
|
| Digunakan untuk Website Admin.
| Flutter menggunakan JWT sehingga tidak memakai session PHP.
|
*/

defined('SESSION_NAME') || define('SESSION_NAME', 'ELITISXD_ADMIN_SESSION');

if (session_status() === PHP_SESSION_NONE) {
    session_name(SESSION_NAME);
    session_start();
}

/*
|--------------------------------------------------------------------------
| Error Reporting
|--------------------------------------------------------------------------
*/

if (APP_DEBUG) {

    ini_set('display_errors', '1');
    ini_set('display_startup_errors', '1');

    error_reporting(E_ALL);

} else {

    ini_set('display_errors', '0');
    ini_set('display_startup_errors', '0');
    ini_set('log_errors', '1');

    error_reporting(0);
}