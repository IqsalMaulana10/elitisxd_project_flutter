<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';

class UserModel
{
    private PDO $db;


    public function __construct()
    {
        $this->db = Database::getInstance();
    }


    /**
     * Create new user
     */
    public function create(
        string $name,
        string $username,
        string $email,
        string $password
    ): int {
    
        $query = "
            INSERT INTO users
            (
                name,
                username,
                email,
                password
            )
            VALUES
            (
                :name,
                :username,
                :email,
                :password
            )
        ";
    
        $stmt = $this->db->prepare($query);
    
        $stmt->execute([
            ':name' => $name,
            ':username' => $username,
            ':email' => $email,
            ':password' => $password
        ]);
    
        return (int) $this->db->lastInsertId();
    }



    /**
     * Find user by email
     */
    public function findByEmail(
        string $email
    ): ?array {

        $query = "
            SELECT
                id,
                name,
                username,
                email,
                password,
                avatar,
                role,
                created_at
            FROM users
            WHERE email = :email
            LIMIT 1
        ";


        $stmt = $this->db->prepare($query);


        $stmt->execute([
            ':email' => $email
        ]);


        $user = $stmt->fetch();


        return $user ?: null;
    }



    /**
     * Find user by ID
     */
    public function findById(
        int $id
    ): ?array {


        $query = "
            SELECT
                id,
                name,
                username,
                email,
                avatar,
                role,
                created_at,
                updated_at
            FROM users
            WHERE id = :id
            LIMIT 1
        ";


        $stmt = $this->db->prepare($query);


        $stmt->execute([
            ':id' => $id
        ]);


        $user = $stmt->fetch();


        return $user ?: null;
    }




    /**
     * Check email exists
     */
    public function existsEmail(
        string $email
    ): bool {


        $query = "
            SELECT id
            FROM users
            WHERE email = :email
            LIMIT 1
        ";


        $stmt = $this->db->prepare($query);


        $stmt->execute([
            ':email' => $email
        ]);


        return (bool) $stmt->fetch();
    }




    /**
     * Update profile
     */
    public function updateProfile(
        int $id,
        string $name,
        ?string $avatar = null
    ): bool {


        $query = "
            UPDATE users
            SET
                name = :name,
                avatar = :avatar
            WHERE id = :id
        ";


        $stmt = $this->db->prepare($query);


        return $stmt->execute([
            ':name' => $name,
            ':avatar' => $avatar,
            ':id' => $id
        ]);
    }




    /**
     * Update password
     */
    public function updatePassword(
        int $id,
        string $password
    ): bool {


        $query = "
            UPDATE users
            SET password = :password
            WHERE id = :id
        ";


        $stmt = $this->db->prepare($query);


        return $stmt->execute([
            ':password' => $password,
            ':id' => $id
        ]);
    }
}