<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Database Configuration (PDO Singleton)
 * ==========================================================
 */

require_once __DIR__ . '/app.php';

class Database
{
    /**
     * Database Credentials
     * Ganti sesuai database InfinityFree
     */
    private const DB_HOST = 'localhost';
    private const DB_NAME = 'salticob_bckend_elitisxd';
    private const DB_USER = 'salticob_elitisxd';
    private const DB_PASS = 'qwerty0987654321';
    private const DB_CHARSET = 'utf8mb4';
    /**
     * Singleton Instance
     */
    private static ?PDO $connection = null;

    /**
     * Constructor
     */
    private function __construct() {}
    private function __clone() {}

    /**
     * Get PDO Connection
     */
    public static function getConnection(): PDO
    {
        if (self::$connection === null) {

            $dsn = sprintf(
                'mysql:host=%s;dbname=%s;charset=%s',
                self::DB_HOST,
                self::DB_NAME,
                self::DB_CHARSET
            );

            try {

                self::$connection = new PDO(
                    $dsn,
                    self::DB_USER,
                    self::DB_PASS,
                    [
                        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                        PDO::ATTR_EMULATE_PREPARES => false,
                        PDO::ATTR_PERSISTENT => false,
                    ]
                );

            } catch (PDOException $e) {

                if (APP_DEBUG) {
                    die('Database Connection Failed : ' . $e->getMessage());
                }

                http_response_code(500);

                die('Internal Server Error');
            }
        }

        return self::$connection;
    }

        /**
     * Get PDO Database Connection
     */
    public static function getInstance(): PDO
    {
        if (self::$connection === null) {

            try {

                $dsn = sprintf(
                    "mysql:host=%s;dbname=%s;charset=%s",
                    self::DB_HOST,
                    self::DB_NAME,
                    self::DB_CHARSET
                );

                self::$connection = new PDO(
                    $dsn,
                    self::DB_USER,
                    self::DB_PASS,
                    [
                        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                        PDO::ATTR_EMULATE_PREPARES => false
                    ]
                );

            } catch (PDOException $e) {

                throw new Exception(
                    "Database connection failed: " . $e->getMessage()
                );

            }

        }

        return self::$connection;
    }
}