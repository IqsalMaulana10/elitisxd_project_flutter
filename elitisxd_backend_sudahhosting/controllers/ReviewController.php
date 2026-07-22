<?php

declare(strict_types=1);


require_once __DIR__ . '/../services/ReviewService.php';


class ReviewController
{

    private ReviewService $service;


    public function __construct(
        ReviewService $service
    )
    {
        $this->service = $service;
    }



    public function add()
    {

        $userId = $_REQUEST['user_id'];


        $body = json_decode(
            file_get_contents("php://input"),
            true
        );


        $result = $this->service->add(
            (int) $userId,
            (int) $body['movie_id'],
            (float) $body['rating'],
            (string) $body['comment']
        );


        Response::success(
            "Review added successfully",
            $result,
            201
        );

    }




    public function list(): void
    {
        $movieId = isset($_GET['movie_id'])
            ? (int) $_GET['movie_id']
            : null;
    
        $userId = isset($_GET['user_id'])
            ? (int) $_GET['user_id']
            : null;
    
        if ($movieId === null && $userId === null) {
            Response::error(
                "movie_id or user_id is required",
                422
            );
    
            return;
        }
    
        $result = $this->service->list(
            $movieId,
            $userId
        );
    
        Response::success(
            "Reviews retrieved successfully",
            $result
        );
    }

    public function update(): void
    {
        $userId = (int) ($_REQUEST['user_id'] ?? 0);
    
        $body = json_decode(
            file_get_contents("php://input"),
            true
        );
    
        $result = $this->service->update(
            (int) $body['id'],
            $userId,
            (float) $body['rating'],
            (string) $body['comment']
        );
    
        Response::success(
            "Review updated successfully",
            [
                "updated" => $result
            ]
        );
    }

    public function delete(): void
    {
        $userId = (int) ($_REQUEST['user_id'] ?? 0);
    
        $body = json_decode(
            file_get_contents("php://input"),
            true
        );
    
        $reviewId = $body['id'] ?? ($_GET['id'] ?? null);
    
        if ($reviewId === null) {
            Response::error(
                "Review id is required",
                422
            );
            return;
        }
    
        $result = $this->service->delete(
            (int) $reviewId,
            $userId
        );
    
        Response::success(
            "Review deleted successfully",
            [
                "deleted" => $result
            ]
        );
    }

}