<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * JWT Helper
 * ==========================================================
 */

require_once __DIR__ . '/../config/jwt.php';
require_once __DIR__ . '/response.php';

require_once __DIR__ . '/../vendor/autoload.php';

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;

class JWTHelper
{
    /**
     * Generate JWT
     */
    public static function generate(array $user): string
    {
        $issuedAt = time();

        $payload = [

            'iss' => JWT_ISSUER,
            'aud' => JWT_AUDIENCE,

            'iat' => $issuedAt,
            'nbf' => $issuedAt,
            'exp' => $issuedAt + JWT_EXPIRE_TIME,

            'data' => [

                'id' => $user['id'],
                'name' => $user['name'],
                'email' => $user['email'],
                'role' => $user['role']

            ]

        ];

        return JWT::encode(
            $payload,
            JWT_SECRET_KEY,
            JWT_ALGORITHM
        );
    }

    /**
     * Verify JWT
     */
    public static function verify(string $token): object
    {
        try {

            JWT::$leeway = JWT_LEEWAY;

            return JWT::decode(
                $token,
                new Key(
                    JWT_SECRET_KEY,
                    JWT_ALGORITHM
                )
            );

        } catch (ExpiredException $e) {

            Response::error(
                'Token expired.',
                401
            );

        } catch (Exception $e) {

            Response::error(
                'Invalid token.',
                401
            );

        }
    }

    /**
     * Get Bearer Token
     */
    public static function getBearerToken(): ?string
    {
        $headers = getallheaders();

        if (!isset($headers['Authorization'])) {
            return null;
        }

        if (
            preg_match(
                '/Bearer\s(\S+)/',
                $headers['Authorization'],
                $matches
            )
        ) {

            return $matches[1];

        }

        return null;
    }

    /**
     * Decode Current User
     */
    public static function currentUser(): object
    {
        $token = self::getBearerToken();

        if (!$token) {

            Response::error(
                'Authorization token not found.',
                401
            );

        }

        return self::verify($token);
    }

    /**
     * Get Current User ID
     */
    public static function userId(): int
    {
        $payload = self::currentUser();

        return (int)$payload->data->id;
    }

    /**
     * Get Current User Role
     */
    public static function role(): string
    {
        $payload = self::currentUser();

        return $payload->data->role;
    }

    /**
     * Check Admin
     */
    public static function isAdmin(): bool
    {
        return self::role() === ROLE_ADMIN;
    }

    /**
     * Check User
     */
    public static function isUser(): bool
    {
        return self::role() === ROLE_USER;
    }
}