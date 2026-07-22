<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';


class WatchlistModel
{

    private PDO $db;


    public function __construct()
    {
        $this->db = Database::getInstance();
    }


    public function exists(
        int $userId,
        int $movieId
    ): bool {

        $query = "
            SELECT id 
            FROM watchlists
            WHERE user_id = :user_id
            AND tmdb_movie_id = :movie_id
            LIMIT 1
        ";


        $stmt = $this->db->prepare($query);

        $stmt->execute([
            "user_id" => $userId,
            "movie_id" => $movieId
        ]);


        return $stmt->fetch() !== false;
    }



    public function add(
        int $userId,
        int $movieId
    ): bool {


        $query = "
            INSERT INTO watchlists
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
            "user_id"=>$userId,
            "movie_id"=>$movieId
        ]);
    }



    public function remove(
        int $userId,
        int $movieId
    ): bool {


        $query = "
            DELETE FROM watchlists
            WHERE user_id=:user_id
            AND tmdb_movie_id=:movie_id
        ";


        $stmt=$this->db->prepare($query);


        return $stmt->execute([
            "user_id"=>$userId,
            "movie_id"=>$movieId
        ]);
    }



    public function getByUser(
        int $userId
    ): array {


        $query="
            SELECT *
            FROM watchlists
            WHERE user_id=:user_id
            ORDER BY created_at DESC
        ";


        $stmt=$this->db->prepare($query);


        $stmt->execute([
            "user_id"=>$userId
        ]);


        return $stmt->fetchAll(PDO::FETCH_ASSOC);

    }


    public function create(
        int $userId,
        int $movieId
    ): bool {


        $query = "
            INSERT INTO watchlists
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
}