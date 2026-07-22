<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Movie Service (FINAL)
 * ==========================================================
 */

require_once __DIR__ . '/TMDBService.php';

class MovieService
{
    /**
     * MovieService constructor.
     *
     * @param TMDBService $tmdbService
     */
    public function __construct(
        private readonly TMDBService $tmdbService
    ) {}

    /*
    |--------------------------------------------------------------------------
    | Public Methods
    |--------------------------------------------------------------------------
    */

    /**
     * Get merged home feed data.
     *
     * @return array
     */
    public function home(): array
    {
        return [
            'trending'    => $this->trending(),
            'popular'     => $this->popular(),
            'now_playing' => $this->nowPlaying(),
            'top_rated'   => $this->topRated(),
            'upcoming'    => $this->upcoming(),
        ];
    }

    /**
     * Get featured movie(s).
     *
     * @return array
     */
    public function featured(): array
    {
        return $this->popular();
    }

    /**
     * Get popular movies.
     *
     * @param int $page
     * @return array
     */

    public function popular(int $page = 1): array
    {
        $data = $this->tmdbService->popular($page);

        $data['results'] = $this->formatMovies(
            $data['results']
        );

        return $data;
    }

    
    /**
     * Get trending movies.
     *
     * @param string $timeWindow
     * @param int $page
     * @return array
     */
    public function trending(string $timeWindow = 'week', int $page = 1): array
    {
        $data = $this->tmdbService->trending(
            $timeWindow,
            $page
        );

        $data['results'] = $this->formatMovies(
            $data['results']
        );

        return $data;
    }

    /**
     * Get now playing movies.
     *
     * @param int $page
     * @return array
     */
    public function nowPlaying(int $page = 1): array
    {
       $data = $this->tmdbService->nowPlaying($page);

        $data['results'] = $this->formatMovies(
            $data['results']
        );

return $data;
    }

    /**
     * Get upcoming movies.
     *
     * @param int $page
     * @return array
     */
    public function upcoming(int $page = 1): array
    {
$data = $this->tmdbService->upcoming($page);

$data['results'] = $this->formatMovies(
    $data['results']
);

return $data;
    }

    /**
     * Get top rated movies.
     *
     * @param int $page
     * @return array
     */
    public function topRated(int $page = 1): array
    {
$data = $this->tmdbService->topRated($page);

$data['results'] = $this->formatMovies(
    $data['results']
);

return $data;
    }

    /**
     * Discover movies with filters.
     *
     * @param array $filters
     * @return array
     */


public function discover(array $filters = []): array
{
    $data = $this->tmdbService->discover($filters);

    $data['results'] = $this->formatMovies(
        $data['results']
    );

    return $data;
}

    /**
     * Get detailed movie info.
     * Prepared for integrating favorite, watchlist, rating, and review data.
     *
     * @param int $movieId
     * @return array
     */
    public function detail(int $movieId): array
    {
        return $this->tmdbService->getMovieDetailFormatted(
            $movieId
        );
    }

    /**
     * Search movies by query.
     *
     * @param string $query
     * @param int $page
     * @return array
     */
    public function search(string $query, int $page = 1): array
    {
        $data = $this->tmdbService->search(
            $query,
            $page
        );

        $data['results'] = $this->formatMovies(
            $data['results']
        );

        return $data;
    }

    /**
     * Get list of movie genres.
     *
     * @return array
     */
    public function genres(): array
    {
        return $this->tmdbService->genres();
    }

    private function formatMovies(array $movies): array
    {
        return array_map(function($movie){

            return [
                "id" => $movie['id'],

                "title" =>
                    $movie['title']
                    ??
                    $movie['name']
                    ??
                    null,

                "poster_url" =>
                    isset($movie['poster_path'])
                    ?
                    "https://image.tmdb.org/t/p/w500".$movie['poster_path']
                    :
                    null,


                "backdrop_url" =>
                    isset($movie['backdrop_path'])
                    ?
                    "https://image.tmdb.org/t/p/original".$movie['backdrop_path']
                    :
                    null,


                "rating" =>
                    round(
                        $movie['vote_average'] ?? 0,
                        1
                    ),


                "release_date" =>
                    $movie['release_date']
                    ??
                    $movie['first_air_date']
                    ??
                    null,


                "overview" =>
                    $movie['overview']
                    ??
                    null,


                "popularity" =>
                    round(
                        $movie['popularity'] ?? 0,
                        1
                    )

            ];

        }, $movies);
    }
}
