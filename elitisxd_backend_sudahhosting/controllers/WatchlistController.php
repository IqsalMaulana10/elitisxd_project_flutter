<?php

declare(strict_types=1);


require_once __DIR__ . '/../services/WatchlistService.php';
require_once __DIR__ . '/../helpers/response.php';



class WatchlistController
{

    private WatchlistService $service;



    private TMDBService $tmdbService;


    public function __construct(
        WatchlistService $service
    )
    {
        $this->service = $service;
    }



    public function add()
    {

        $userId=$_REQUEST['user_id'] ?? null;


        if(!$userId)
        {
            Response::error(
                "User authentication required",
                401
            );
        }


        $body=json_decode(
            file_get_contents("php://input"),
            true
        );


        $movieId=$body['movie_id'] ?? null;



        if(!$movieId)
        {
            Response::error(
                "Movie id required",
                400
            );
        }



        $result = $this->service->add(
            (int)$userId,
            (int)$movieId
        );

        Response::success(
            "Movie added to watchlist",
            $result,
            201
        );

    }



    public function remove()
    {

        $userId=$_REQUEST['user_id'] ?? null;


        $body=json_decode(
            file_get_contents("php://input"),
            true
        );


        $movieId=$body['movie_id'] ?? null;



        $this->service->remove(
            (int)$userId,
            (int)$movieId
        );

Response::success(
    "Movie removed from watchlist",
    []
);

    }




    public function list()
    {

        $userId = (int) $_REQUEST['user_id'];
        
        $data = $this->service->list(
            $userId
        );


        Response::success(
            "Watchlist retrieved successfully",
            $data
        );

    }

}