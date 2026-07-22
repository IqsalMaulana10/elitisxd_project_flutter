<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * TMDB Configuration
 * ----------------------------------------------------------
 * Konfigurasi API The Movie Database (TMDB)
 * Jangan melakukan request API di file ini.
 * ==========================================================
 */

require_once __DIR__ . '/app.php';

/*
|--------------------------------------------------------------------------
| API Credentials
|--------------------------------------------------------------------------
|
| API Key disimpan sebagai cadangan.
| Seluruh request menggunakan Bearer Token.
|
*/

defined('TMDB_API_KEY') || define(
    'TMDB_API_KEY',
    '6f93e112017d261da0e56eec0efec5be'
);

defined('TMDB_BEARER_TOKEN') || define(
    'TMDB_BEARER_TOKEN',
    'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI2ZjkzZTExMjAxN2QyNjFkYTBlNTZlZWMwZWZlYzViZSIsIm5iZiI6MTc4MzM1MjgzNi42MDgsInN1YiI6IjZhNGJjZTA0NThmMzAwMTBiOTgyMDNkZSIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.PfSol7vVaUtquDOu8hMNKFH1f6L9wnKc6Mbc1fR5ZMo'
);

/*
|--------------------------------------------------------------------------
| API URL
|--------------------------------------------------------------------------
*/

defined('TMDB_API_VERSION') || define(
    'TMDB_API_VERSION',
    '3'
);

defined('TMDB_BASE_URL') || define(
    'TMDB_BASE_URL',
    'https://api.themoviedb.org/' . TMDB_API_VERSION
);

defined('TMDB_IMAGE_BASE_URL') || define(
    'TMDB_IMAGE_BASE_URL',
    'https://image.tmdb.org/t/p/'
);

/*
|--------------------------------------------------------------------------
| Image Size
|--------------------------------------------------------------------------
*/

defined('TMDB_POSTER_SIZE') || define(
    'TMDB_POSTER_SIZE',
    'w500'
);

defined('TMDB_BACKDROP_SIZE') || define(
    'TMDB_BACKDROP_SIZE',
    'original'
);

defined('TMDB_PROFILE_SIZE') || define(
    'TMDB_PROFILE_SIZE',
    'w300'
);

defined('TMDB_LOGO_SIZE') || define(
    'TMDB_LOGO_SIZE',
    'w300'
);

defined('TMDB_STILL_SIZE') || define(
    'TMDB_STILL_SIZE',
    'w500'
);

/*
|--------------------------------------------------------------------------
| Default Locale
|--------------------------------------------------------------------------
*/

defined('TMDB_LANGUAGE') || define(
    'TMDB_LANGUAGE',
    'id-ID'
);

defined('TMDB_REGION') || define(
    'TMDB_REGION',
    'ID'
);

defined('TMDB_DEFAULT_PAGE') || define(
    'TMDB_DEFAULT_PAGE',
    1
);

defined('TMDB_INCLUDE_ADULT') || define(
    'TMDB_INCLUDE_ADULT',
    false
);

/*
|--------------------------------------------------------------------------
| Request Configuration
|--------------------------------------------------------------------------
*/

defined('TMDB_TIMEOUT') || define(
    'TMDB_TIMEOUT',
    15
);

defined('TMDB_CONNECT_TIMEOUT') || define(
    'TMDB_CONNECT_TIMEOUT',
    10
);

defined('TMDB_SSL_VERIFY') || define(
    'TMDB_SSL_VERIFY',
    true
);

defined('TMDB_USER_AGENT') || define(
    'TMDB_USER_AGENT',
    'Elitisxd Backend/1.0'
);

/*
|--------------------------------------------------------------------------
| Cache Configuration
|--------------------------------------------------------------------------
*/

defined('TMDB_CACHE_ENABLED') || define(
    'TMDB_CACHE_ENABLED',
    true
);

defined('TMDB_CACHE_DURATION') || define(
    'TMDB_CACHE_DURATION',
    3600
);

/*
|--------------------------------------------------------------------------
| Cache Directory
|--------------------------------------------------------------------------
*/

defined('TMDB_CACHE_PATH') || define(
    'TMDB_CACHE_PATH',
    __DIR__ . '/../cache/'
);