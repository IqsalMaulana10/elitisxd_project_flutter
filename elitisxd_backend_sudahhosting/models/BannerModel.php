<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Banner Model (FINAL)
 * ==========================================================
 */

require_once __DIR__ . '/../config/database.php';

class BannerModel
{
    private readonly PDO $db;

    public function __construct()
    {
        $this->db = Database::getConnection();
    }

    /**
     * Get all banners.
     *
     * @return array
     */
    public function getAll(): array
    {
        $stmt = $this->db->query("SELECT * FROM banners ORDER BY id DESC");
        $results = $stmt->fetchAll();
        return $results ?: [];
    }

    /**
     * Get only active banners.
     *
     * @return array
     */
    public function getActive(): array
    {
        $stmt = $this->db->prepare("SELECT * FROM banners WHERE is_active = 1 ORDER BY id DESC");
        $stmt->execute();
        $results = $stmt->fetchAll();
        return $results ?: [];
    }

    /**
     * Create a new banner.
     *
     * @param string $title
     * @param string $imageUrl
     * @param string|null $redirectUrl
     * @param bool $isActive
     * @return bool
     */
    public function create(string $title, string $imageUrl, ?string $redirectUrl, bool $isActive): bool
    {
        $stmt = $this->db->prepare("
            INSERT INTO banners (title, image_url, redirect_url, is_active) 
            VALUES (:title, :image_url, :redirect_url, :is_active)
        ");
        return $stmt->execute([
            ':title' => $title,
            ':image_url' => $imageUrl,
            ':redirect_url' => $redirectUrl,
            ':is_active' => $isActive ? 1 : 0,
        ]);
    }

    /**
     * Delete a banner by ID.
     *
     * @param int $id
     * @return bool
     */
    public function delete(int $id): bool
    {
        $stmt = $this->db->prepare("DELETE FROM banners WHERE id = :id");
        return $stmt->execute([':id' => $id]) && $stmt->rowCount() > 0;
    }
}
