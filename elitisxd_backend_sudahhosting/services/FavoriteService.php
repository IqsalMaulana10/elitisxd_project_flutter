<?php

declare(strict_types=1);


require_once __DIR__ . '/../models/FavoriteModel.php';
require_once __DIR__ . '/TMDBService.php';


class FavoriteService
{

    private FavoriteModel $favoriteModel;

    private TMDBService $tmdbService;


    public function __construct(
        TMDBService $tmdbService
    )
    {
        $this->favoriteModel = new FavoriteModel();
        $this->tmdbService = $tmdbService;
    }



    public function add(
        int $userId,
        int $movieId
    ): array {


        if(
            $this->favoriteModel->exists(
                $userId,
                $movieId
            )
        ){

            throw new Exception(
                "Movie already in favorites"
            );

        }



        $this->favoriteModel->create(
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
    ): bool {


        return $this->favoriteModel->delete(
            $userId,
            $movieId
        );

    }




    public function list(
        int $userId
    ): array {

        $favorites = $this->favoriteModel->getByUser(
            $userId
        );


        $result = [];


        foreach($favorites as $favorite)
        {

            $movie = $this->tmdbService->getMovieDetailFormatted(
                (int) $favorite['tmdb_movie_id']
            );


            $result[] = [
                "id" => $favorite['id'],
                "movie" => $movie,
                "created_at" => $favorite['created_at']
            ];

        }


        return $result;

    }


}