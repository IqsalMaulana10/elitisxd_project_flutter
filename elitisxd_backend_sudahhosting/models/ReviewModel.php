<?php

declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';


class ReviewModel
{

    private PDO $db;


    public function __construct()
    {
        $this->db = Database::getInstance();
    }



    public function create(
        int $userId,
        int $movieId,
        float $rating,
        string $comment
    ): bool {

        $stmt = $this->db->prepare(
            "INSERT INTO reviews
            (
                user_id,
                tmdb_movie_id,
                rating,
                comment
            )
            VALUES (?,?,?,?)"
        );


        return $stmt->execute([
            $userId,
            $movieId,
            $rating,
            $comment
        ]);
    }



    public function getByMovie(
        int $movieId
    ): array {


        $stmt = $this->db->prepare(
            "SELECT 
                reviews.*,
                users.name
            FROM reviews
            JOIN users 
            ON users.id = reviews.user_id
            WHERE tmdb_movie_id = ?
            ORDER BY created_at DESC"
        );


        $stmt->execute([
            $movieId
        ]);


        $reviews = $stmt->fetchAll(PDO::FETCH_ASSOC);


        $result = [];


        foreach($reviews as $review)
        {

            $result[] = [

                "id" => $review['id'],


                "user" => [
                    "id" => $review['user_id'],
                    "name" => $review['name']
                ],


                "movie_id" => $review['tmdb_movie_id'],


                "rating" => (float)$review['rating'],


                "comment" => $review['comment'],


                "created_at" => $review['created_at']

            ];

        }


        return $result;

    }
    
    public function getByUser(
        int $userId
    ): array {
    
        $stmt = $this->db->prepare(
            "SELECT 
                reviews.*,
                users.name
            FROM reviews
            JOIN users 
            ON users.id = reviews.user_id
            WHERE reviews.user_id = ?
            ORDER BY reviews.created_at DESC"
        );
    
        $stmt->execute([
            $userId
        ]);
    
        $reviews = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
        $result = [];
    
        foreach ($reviews as $review)
        {
            $result[] = [
    
                "id" => $review['id'],
    
                "user" => [
                    "id" => $review['user_id'],
                    "name" => $review['name']
                ],
    
                "movie_id" => $review['tmdb_movie_id'],
    
                "rating" => (float) $review['rating'],
    
                "comment" => $review['comment'],
    
                "created_at" => $review['created_at']
    
            ];
        }
    
        return $result;
    }

    public function update(
        int $id,
        int $userId,
        float $rating,
        string $comment
    ): bool {
    
        $stmt = $this->db->prepare(
            "UPDATE reviews
             SET rating = ?,
                 comment = ?,
                 updated_at = NOW()
             WHERE id = ?
             AND user_id = ?"
        );
    
        return $stmt->execute([
            $rating,
            $comment,
            $id,
            $userId
        ]);
    }

    public function delete(
        int $id,
        int $userId
    ): bool {


        $stmt = $this->db->prepare(
            "DELETE FROM reviews
             WHERE id=? 
             AND user_id=?"
        );


        return $stmt->execute([
            $id,
            $userId
        ]);

    }

}