<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Cross-Origin Resource Sharing (CORS)
 * ==========================================================
 */

require_once __DIR__ . '/app.php';

/*
|--------------------------------------------------------------------------
| Allowed Origins
|--------------------------------------------------------------------------
|
| Tambahkan domain lain jika diperlukan.
|
*/

$allowedOrigins = [

    // Flutter Web (localhost)
    'http://localhost',
    'http://localhost:3000',
    'http://localhost:5000',
    'http://localhost:8080',

    // Flutter Web
    'http://127.0.0.1',
    'http://127.0.0.1:5500',

    // Production
    'https://elitisxd.ct.ws',

];

/*
|--------------------------------------------------------------------------
| Current Origin
|--------------------------------------------------------------------------
*/

$origin = $_SERVER['HTTP_ORIGIN'] ?? '';

if (in_array($origin, $allowedOrigins, true)) {

    header("Access-Control-Allow-Origin: {$origin}");

} else {

    // Untuk aplikasi Flutter Android/iOS biasanya tidak mengirim Origin.
    header("Access-Control-Allow-Origin: *");
}

/*
|--------------------------------------------------------------------------
| Allowed Headers
|--------------------------------------------------------------------------
*/

header('Access-Control-Allow-Headers: Origin, Content-Type, Accept, Authorization, X-Requested-With');

/*
|--------------------------------------------------------------------------
| Allowed Methods
|--------------------------------------------------------------------------
*/

header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');

/*
|--------------------------------------------------------------------------
| Allow Credentials
|--------------------------------------------------------------------------
*/

header('Access-Control-Allow-Credentials: true');

/*
|--------------------------------------------------------------------------
| Cache Preflight
|--------------------------------------------------------------------------
*/

header('Access-Control-Max-Age: 86400');

/*
|--------------------------------------------------------------------------
| Handle OPTIONS Request
|--------------------------------------------------------------------------
*/

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {

    http_response_code(200);
    exit;
}