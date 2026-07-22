<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';


class FavoriteModel
{

    private PDO $db;


    public function __construct()
    {
        $this->db = Database::getInstance();
    }


    /**
     * Add favorite
     */
    public function create(
        int $userId,
        int $movieId
    ): bool {

        $query = "
            INSERT INTO favorites
            (
                user_id,
                tmdb_movie_id
            )
            VALUES
            (
                :user_id,
                :movie_id
            )
        ";


        $stmt = $this->db->prepare($query);


        return $stmt->execute([
            "user_id" => $userId,
            "movie_id" => $movieId
        ]);

    }



    /**
     * Remove favorite
     */
    public function delete(
        int $userId,
        int $movieId
    ): bool {


        $query = "
            DELETE FROM favorites
            WHERE user_id = :user_id
            AND tmdb_movie_id = :movie_id
        ";


        $stmt = $this->db->prepare($query);


        return $stmt->execute([
            "user_id"=>$userId,
            "movie_id"=>$movieId
        ]);

    }



    /**
     * Get user favorites
     */
    public function getByUser(
        int $userId
    ): array {


        $query = "
            SELECT *
            FROM favorites
            WHERE user_id = :user_id
            ORDER BY created_at DESC
        ";


        $stmt = $this->db->prepare($query);


        $stmt->execute([
            "user_id"=>$userId
        ]);


        return $stmt->fetchAll(PDO::FETCH_ASSOC);

    }


    /**
     * Check favorite exists
     */
    public function exists(
        int $userId,
        int $movieId
    ): bool {


        $query = "
            SELECT id
            FROM favorites
            WHERE user_id=:user_id
            AND tmdb_movie_id=:movie_id
        ";


        $stmt = $this->db->prepare($query);


        $stmt->execute([
            "user_id"=>$userId,
            "movie_id"=>$movieId
        ]);


        return $stmt->fetch() !== false;

    }

}