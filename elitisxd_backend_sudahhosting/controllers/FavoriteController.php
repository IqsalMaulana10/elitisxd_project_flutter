<?php

declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Favorite Controller
 * ==========================================================
 */

require_once __DIR__ . '/../services/FavoriteService.php';
require_once __DIR__ . '/../helpers/response.php';


class FavoriteController
{

    private FavoriteService $favoriteService;


    public function __construct(
        FavoriteService $favoriteService
    ) {
        $this->favoriteService = $favoriteService;
    }



    /**
     * Add movie to favorite
     *
     * POST /favorite/add
     */
    public function add(): void
    {
        try {

            $body = json_decode(
                file_get_contents("php://input"),
                true
            );


            /**
             * sementara ambil user_id dari request
             * nanti diganti dari AuthMiddleware JWT
             */
            $userId = $_REQUEST['user_id'] ?? null;


            if (!$userId) {

                Response::error(
                    "User authentication required",
                    401
                );

                return;
            }


            if (!isset($body['movie_id'])) {

                Response::error(
                    "movie_id is required",
                    422
                );

                return;
            }


            $result = $this->favoriteService->add(
                (int)$userId,
                (int)$body['movie_id']
            );


            Response::success(
                "Movie added to favorites",
                $result,
                201
            );


        } catch (Throwable $e) {

            Response::error(
                $e->getMessage(),
                400
            );

        }
    }




    /**
     * Remove movie from favorite
     *
     * DELETE /favorite/remove
     */
    public function remove(): void
    {
        try {


            $body = json_decode(
                file_get_contents("php://input"),
                true
            );


            $userId = $_REQUEST['user_id'] ?? null;


            if (!$userId) {

                Response::error(
                    "User authentication required",
                    401
                );

                return;
            }


            if (!isset($body['movie_id'])) {

                Response::error(
                    "movie_id is required",
                    422
                );

                return;
            }


            $result = $this->favoriteService->remove(
                (int)$userId,
                (int)$body['movie_id']
            );


            Response::success(
                "Movie removed from favorites",
                [
                    "deleted" => $result
                ]
            );


        } catch (Throwable $e) {

            Response::error(
                $e->getMessage(),
                400
            );

        }
    }




    /**
     * Get user favorite movies
     *
     * GET /favorite/list
     */
    public function index(): void
    {
        try {


            $userId = $_REQUEST['user_id'] ?? null;


            if (!$userId) {

                Response::error(
                    "User authentication required",
                    401
                );

                return;
            }



            $favorites = $this->favoriteService->list(
                (int)$userId
            );



            Response::success(
                "Favorites retrieved successfully",
                $favorites
            );


        } catch (Throwable $e) {

            Response::error(
                $e->getMessage(),
                400
            );

        }
    }

}