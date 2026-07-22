<?php

declare(strict_types=1);


require_once __DIR__ . '/../models/ReviewModel.php';


class ReviewService
{

    private ReviewModel $model;


    public function __construct()
    {
        $this->model = new ReviewModel();
    }



    public function add(
        int $userId,
        int $movieId,
        float $rating,
        string $comment
    ): array {


        $this->model->create(
            $userId,
            $movieId,
            $rating,
            $comment
        );


        return [
            "movie_id"=>$movieId,
            "rating"=>$rating,
            "comment"=>$comment
        ];

    }



    public function list(
        ?int $movieId = null,
        ?int $userId = null
    ): array {
    
        if ($userId !== null && $userId > 0) {
            return $this->model->getByUser(
                $userId
            );
        }
    
        if ($movieId !== null && $movieId > 0) {
            return $this->model->getByMovie(
                $movieId
            );
        }
    
        return [];
    }

    public function update(
        int $id,
        int $userId,
        float $rating,
        string $comment
    ): bool {
    
        return $this->model->update(
            $id,
            $userId,
            $rating,
            $comment
        );
    }

    public function delete(
        int $id,
        int $userId
    ): bool {


        return $this->model->delete(
            $id,
            $userId
        );

    }

}