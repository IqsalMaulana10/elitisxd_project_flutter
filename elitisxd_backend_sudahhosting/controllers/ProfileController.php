<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../helpers/upload.php';

class ProfileController
{
    private PDO $db;

    public function __construct()
    {
        $this->db = Database::getInstance();
    }

    public function show(): void
    {
        $userId = (int) ($_REQUEST['user_id'] ?? 0);

        if ($userId <= 0) {
            Response::error(
                "User authentication required",
                401
            );
            return;
        }

        $stmt = $this->db->prepare(
            "SELECT id, name, username, email, avatar, role, created_at, updated_at
             FROM users
             WHERE id = ?
             LIMIT 1"
        );

        $stmt->execute([$userId]);

        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$user) {
            Response::error(
                "User not found",
                404
            );
            return;
        }

        Response::success(
            "Profile retrieved successfully",
            [
                "user" => $user
            ]
        );
    }

    public function update(): void
    {
        $userId = (int) ($_REQUEST['user_id'] ?? 0);

        if ($userId <= 0) {
            Response::error(
                "User authentication required",
                401
            );
            return;
        }

        $body = json_decode(
            file_get_contents("php://input"),
            true
        );

        $name = trim((string) ($body['name'] ?? ''));
        $username = trim((string) ($body['username'] ?? ''));

        if ($name === '' || $username === '') {
            Response::error(
                "Name and username are required",
                422
            );
            return;
        }

        $check = $this->db->prepare(
            "SELECT id
             FROM users
             WHERE username = ?
             AND id != ?
             LIMIT 1"
        );

        $check->execute([
            $username,
            $userId
        ]);

        if ($check->fetch()) {
            Response::error(
                "Username already used",
                409
            );
            return;
        }

        $stmt = $this->db->prepare(
            "UPDATE users
             SET name = ?,
                 username = ?,
                 updated_at = NOW()
             WHERE id = ?"
        );

        $stmt->execute([
            $name,
            $username,
            $userId
        ]);

        $stmt = $this->db->prepare(
            "SELECT id, name, username, email, avatar, role, created_at, updated_at
             FROM users
             WHERE id = ?
             LIMIT 1"
        );

        $stmt->execute([$userId]);

        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        Response::success(
            "Profile updated successfully",
            [
                "user" => $user
            ]
        );
    }
    
        public function updateAvatar(): void
    {
        $userId = (int) ($_REQUEST['user_id'] ?? 0);
    
        if ($userId <= 0) {
            Response::error(
                "User authentication required",
                401
            );
            return;
        }
    
        $stmt = $this->db->prepare(
            "SELECT avatar
             FROM users
             WHERE id = ?
             LIMIT 1"
        );
    
        $stmt->execute([$userId]);
    
        $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
        if (!$user) {
            Response::error(
                "User not found",
                404
            );
            return;
        }
    
        $uploadDirectory =
            __DIR__ . '/../uploads/avatars';
    
        $filename = Upload::image(
            'avatar',
            $uploadDirectory
        );
    
        if (
            !empty($user['avatar']) &&
            basename((string) $user['avatar']) !== ''
        ) {
            $oldFilename = basename(
                (string) $user['avatar']
            );
    
            Upload::delete(
                $uploadDirectory . '/' . $oldFilename
            );
        }
    
        $avatarUrl = Upload::url(
            'avatars',
            $filename
        );
    
        $stmt = $this->db->prepare(
            "UPDATE users
             SET avatar = ?,
                 updated_at = NOW()
             WHERE id = ?"
        );
    
        $stmt->execute([
            $avatarUrl,
            $userId
        ]);
    
        $stmt = $this->db->prepare(
            "SELECT
                id,
                name,
                username,
                email,
                avatar,
                role,
                created_at,
                updated_at
             FROM users
             WHERE id = ?
             LIMIT 1"
        );
    
        $stmt->execute([$userId]);
    
        $updatedUser = $stmt->fetch(
            PDO::FETCH_ASSOC
        );
    
        Response::success(
            "Avatar updated successfully",
            [
                "user" => $updatedUser
            ]
        );
    }
}