<?php

declare(strict_types=1);


require_once __DIR__ . '/../models/WatchlistModel.php';
require_once __DIR__ . '/TMDBService.php';


class WatchlistService
{

    private WatchlistModel $model;
    private TMDBService $tmdbService;

    public function __construct(
        TMDBService $tmdbService
    )
    {
        $this->model = new WatchlistModel();
        $this->tmdbService = $tmdbService;
    }



    public function add(
        int $userId,
        int $movieId
    ): array {
    
        if ($this->model->exists($userId, $movieId)) {
            throw new Exception(
                "Movie already in watchlist"
            );
        }
    
        $this->model->add(
            $userId,
            $movieId
        );
    
        return [
            "movie" => $this->tmdbService->getMovieDetailFormatted(
                $movieId
            )
        ];
    }



    public function remove(
        int $userId,
        int $movieId
    ){

        return $this->model->remove(
            $userId,
            $movieId
        );

    }



public function list(
    int $userId
): array {

    $watchlists = $this->model->getByUser(
        $userId
    );


    $result = [];


    foreach($watchlists as $watchlist)
    {

        $movie = $this->tmdbService->getMovieDetailFormatted(
            (int) $watchlist['tmdb_movie_id']
        );


        $result[] = [
            "id" => $watchlist['id'],
            "movie" => $movie,
            "created_at" => $watchlist['created_at']
        ];

    }


    return $result;

}

}