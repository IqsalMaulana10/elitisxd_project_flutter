<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Authentication Helper
 * ==========================================================
 */

require_once __DIR__ . '/jwt_helper.php';
require_once __DIR__ . '/response.php';

class Auth
{
    /**
     * Current User
     */
    public static function user(): object
    {
        return JWTHelper::currentUser()->data;
    }

    /**
     * Current User ID
     */
    public static function id(): int
    {
        return (int) self::user()->id;
    }

    /**
     * Current User Role
     */
    public static function role(): string
    {
        return self::user()->role;
    }

    /**
     * Login Required
     */
    public static function check(): void
    {
        JWTHelper::currentUser();
    }

    /**
     * Require Admin
     */
    public static function requireAdmin(): void
    {
        if (self::role() !== ROLE_ADMIN) {

            Response::error(
                'Access denied.',
                403
            );

        }
    }

    /**
     * Require User
     */
    public static function requireUser(): void
    {
        if (self::role() !== ROLE_USER) {

            Response::error(
                'Access denied.',
                403
            );

        }
    }

    /**
     * Check Role
     */
    public static function hasRole(array $roles): bool
    {
        return in_array(
            self::role(),
            $roles,
            true
        );
    }
}