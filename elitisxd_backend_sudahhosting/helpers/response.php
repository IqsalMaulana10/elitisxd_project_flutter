<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * JSON Response Helper
 * ==========================================================
 */

class Response
{
    /**
     * Success Response
     */
    public static function success(
        string $message = 'Success',
        mixed $data = null,
        int $statusCode = 200
    ): never {

        http_response_code($statusCode);

        header('Content-Type: application/json; charset=UTF-8');

        echo json_encode([
            'success' => true,
            'message' => $message,
            'data'    => $data
        ], JSON_UNESCAPED_UNICODE);

        exit;
    }

    /**
     * Error Response
     */
    public static function error(
        string $message = 'Error',
        int $statusCode = 400,
        mixed $errors = null
    ): never {

        http_response_code($statusCode);

        header('Content-Type: application/json; charset=UTF-8');

        echo json_encode([
            'success' => false,
            'message' => $message,
            'errors'  => $errors
        ], JSON_UNESCAPED_UNICODE);

        exit;
    }
}