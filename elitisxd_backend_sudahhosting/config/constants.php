<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Global Application Constants
 * ==========================================================
 */

/*
|--------------------------------------------------------------------------
| Application
|--------------------------------------------------------------------------
*/

defined('APP_AUTHOR')      || define('APP_AUTHOR', 'Iqsal Maulana');
defined('APP_COPYRIGHT')   || define('APP_COPYRIGHT', 'Â© 2026 Elitisxd');
defined('APP_DESCRIPTION') || define('APP_DESCRIPTION', 'Movie Review & Discovery Platform');

/*
|--------------------------------------------------------------------------
| Base URL
|--------------------------------------------------------------------------
|
| Development :
| http://localhost/elitis_backend
|
| Production :
| https://elitisxd.ct.ws
|
*/

defined('BASE_URL') || define(
    'BASE_URL',
    'https://api.saltico.biz.id'
);

defined('API_BASE_URL') || define(
    'API_BASE_URL',
    BASE_URL . '/api'
);
/*
|--------------------------------------------------------------------------
| Upload Directory
|--------------------------------------------------------------------------
*/

defined('UPLOAD_DIR') || define(
    'UPLOAD_DIR',
    dirname(__DIR__) . '/uploads/'
);

defined('PROFILE_UPLOAD_DIR') || define(
    'PROFILE_UPLOAD_DIR',
    UPLOAD_DIR . 'profile/'
);

defined('BANNER_UPLOAD_DIR') || define(
    'BANNER_UPLOAD_DIR',
    UPLOAD_DIR . 'banner/'
);

/*
|--------------------------------------------------------------------------
| Upload Settings
|--------------------------------------------------------------------------
*/

defined('MAX_UPLOAD_SIZE') || define(
    'MAX_UPLOAD_SIZE',
    5 * 1024 * 1024 // 5 MB
);

defined('ALLOWED_IMAGE_EXTENSIONS') || define(
    'ALLOWED_IMAGE_EXTENSIONS',
    ['jpg', 'jpeg', 'png', 'webp']
);

/*
|--------------------------------------------------------------------------
| Default Images
|--------------------------------------------------------------------------
*/

defined('DEFAULT_AVATAR') || define(
    'DEFAULT_AVATAR',
    'default-avatar.png'
);

defined('DEFAULT_POSTER') || define(
    'DEFAULT_POSTER',
    'default-poster.png'
);

defined('DEFAULT_BANNER') || define(
    'DEFAULT_BANNER',
    'default-banner.jpg'
);

/*
|--------------------------------------------------------------------------
| Pagination
|--------------------------------------------------------------------------
*/

defined('DEFAULT_LIMIT') || define('DEFAULT_LIMIT', 20);

defined('MAX_LIMIT') || define('MAX_LIMIT', 100);

/*
|--------------------------------------------------------------------------
| User Roles
|--------------------------------------------------------------------------
*/

defined('ROLE_ADMIN') || define('ROLE_ADMIN', 'admin');

defined('ROLE_USER') || define('ROLE_USER', 'user');

/*
|--------------------------------------------------------------------------
| User Status
|--------------------------------------------------------------------------
*/

defined('STATUS_ACTIVE') || define('STATUS_ACTIVE', 'active');

defined('STATUS_INACTIVE') || define('STATUS_INACTIVE', 'inactive');

defined('STATUS_BANNED') || define('STATUS_BANNED', 'banned');

/*
|--------------------------------------------------------------------------
| Review
|--------------------------------------------------------------------------
*/

defined('MIN_RATING') || define('MIN_RATING', 1);

defined('MAX_RATING') || define('MAX_RATING', 10);

/*
|--------------------------------------------------------------------------
| Date Format
|--------------------------------------------------------------------------
*/

defined('DATE_FORMAT') || define('DATE_FORMAT', 'Y-m-d');

defined('DATETIME_FORMAT') || define('DATETIME_FORMAT', 'Y-m-d H:i:s');

/*
|--------------------------------------------------------------------------
| TMDB Image Configuration
|--------------------------------------------------------------------------
*/

defined('TMDB_IMAGE_BASE_URL') || define(
    'TMDB_IMAGE_BASE_URL',
    'https://image.tmdb.org/t/p/'
);