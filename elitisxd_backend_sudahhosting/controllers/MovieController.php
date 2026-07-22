<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Movie Controller (FINAL)
 * ==========================================================
 */

require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../services/MovieService.php';

class MovieController
{
    /**
     * MovieController constructor.
     *
     * @param MovieService $movieService
     */
    public function __construct(
        private readonly MovieService $movieService
    ) {}

    /*
    |--------------------------------------------------------------------------
    | Endpoint Methods
    |--------------------------------------------------------------------------
    */

    /**
     * Get home feed.
     *
     * @return void
     */
    public function home(): void
    {
        $this->execute(function () {
            $data = $this->movieService->home();
            Response::success('Home feed retrieved successfully', $data);
        });
    }

    /**
     * Get featured movie(s).
     *
     * @return void
     */
    public function featured(): void
    {
        $this->execute(function () {
            $data = $this->movieService->featured();
            Response::success('Featured movie(s) retrieved successfully', $data);
        });
    }

    /**
     * Get popular movies.
     *
     * @return void
     */
    public function popular(): void
    {
        $this->execute(function () {
            $page = $this->getPage();
            $data = $this->movieService->popular($page);
            Response::success('Popular movies retrieved successfully', $data);
        });
    }

    /**
     * Get trending movies.
     *
     * @return void
     */
    public function trending(): void
    {
        $this->execute(function () {
            $timeWindow = $_GET['time_window'] ?? 'week';
            if ($timeWindow !== 'day' && $timeWindow !== 'week') {
                $timeWindow = 'week';
            }
            $page = $this->getPage();
            $data = $this->movieService->trending($timeWindow, $page);
            Response::success('Trending movies retrieved successfully', $data);
        });
    }

    /**
     * Get now playing movies.
     *
     * @return void
     */
    public function nowPlaying(): void
    {
        $this->execute(function () {
            $page = $this->getPage();
            $data = $this->movieService->nowPlaying($page);
            Response::success('Now playing movies retrieved successfully', $data);
        });
    }

    /**
     * Get upcoming movies.
     *
     * @return void
     */
    public function upcoming(): void
    {
        $this->execute(function () {
            $page = $this->getPage();
            $data = $this->movieService->upcoming($page);
            Response::success('Upcoming movies retrieved successfully', $data);
        });
    }

    /**
     * Get top rated movies.
     *
     * @return void
     */
    public function topRated(): void
    {
        $this->execute(function () {
            $page = $this->getPage();
            $data = $this->movieService->topRated($page);
            Response::success('Top rated movies retrieved successfully', $data);
        });
    }

    /**
     * Discover movies with filters.
     *
     * @return void
     */
    public function discover(): void
    {
        $this->execute(function () {
            $filters = $_GET;
            $data = $this->movieService->discover($filters);
            Response::success('Movies discovered successfully', $data);
        });
    }



    /**
     * Get movie detail by ID.
     *
     * @return void
     */
    public function detail(): void
    {
        $this->execute(function () {
            $movieId = $this->getMovieId();
            $data = $this->movieService->detail($movieId);
            Response::success('Movie details retrieved successfully', $data);
        });
    }

    /**
     * Search movies by query.
     *
     * @return void
     */
    public function search(): void
    {
        $this->execute(function () {
            $query = $_GET['query'] ?? '';
            if (trim($query) === '') {
                throw new InvalidArgumentException('Search query cannot be empty.');
            }
            $page = $this->getPage();
            $data = $this->movieService->search($query, $page);
            Response::success('Movies search results retrieved successfully', $data);
        });
    }

    /**
     * Get list of movie genres.
     *
     * @return void
     */
    public function genres(): void
    {
        $this->execute(function () {
            $data = $this->movieService->genres();
            Response::success('Movie genres retrieved successfully', $data);
        });
    }

    /*
    |--------------------------------------------------------------------------
    | Helper Methods
    |--------------------------------------------------------------------------
    */

    /**
     * Get validated page number from query parameters.
     *
     * @return int
     */
    private function getPage(): int
    {
        $page = filter_input(INPUT_GET, 'page', FILTER_VALIDATE_INT);
        if ($page === false || $page === null || $page <= 0) {
            return 1;
        }
        return $page;
    }

    /**
     * Get validated movie ID from query parameters.
     *
     * @return int
     * @throws InvalidArgumentException
     */
    private function getMovieId(): int
    {
        $movieId = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);
        if ($movieId === false || $movieId === null || $movieId <= 0) {
            throw new InvalidArgumentException('Movie ID must be a positive integer.');
        }
        return $movieId;
    }

    /**
     * Centrally execute callbacks and catch errors to format response.
     *
     * @param callable $callback
     * @return void
     */
    private function execute(callable $callback): void
    {
        try {
            $callback();
        } catch (InvalidArgumentException $e) {
            Response::error($e->getMessage(), 400);
        } catch (RuntimeException $e) {
            Response::error($e->getMessage(), 500);
        } catch (Throwable $e) {
            Response::error($e->getMessage(), 500);
        }
    }




}
