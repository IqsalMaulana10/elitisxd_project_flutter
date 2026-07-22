<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * TMDB Service (FINAL)
 * ==========================================================
 */

require_once __DIR__ . '/../config/tmdb.php';

class TMDBService
{
    /**
     * Bypasses the cache checks during requests (primarily used for health checks).
     *
     * @var bool
     */
    private bool $bypassCache = false;

    /*
    |--------------------------------------------------------------------------
    | Public Methods
    |--------------------------------------------------------------------------
    */

    /**
     * Check if the TMDB API is accessible.
     *
     * @return bool
     */
    public function health(): bool
    {
        try {
            $this->bypassCache = true;
            $this->genres();
            return true;
        } catch (\Throwable $e) {
            return false;
        } finally {
            $this->bypassCache = false;
        }
    }

    /**
     * Get popular movies.
     *
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    public function popular(int $page = TMDB_DEFAULT_PAGE): array
    {
        return $this->request('/movie/popular', [
            'page' => $page,
            'region' => TMDB_REGION,
        ]);
    }

    /**
     * Get trending movies.
     *
     * @param string $timeWindow
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    public function trending(string $timeWindow = 'week', int $page = TMDB_DEFAULT_PAGE): array
    {
        return $this->request("/trending/movie/{$timeWindow}", [
            'page' => $page,
        ]);
    }

    /**
     * Get upcoming movies.
     *
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    public function upcoming(int $page = TMDB_DEFAULT_PAGE): array
    {
        return $this->request('/movie/upcoming', [
            'page' => $page,
            'region' => TMDB_REGION,
        ]);
    }

    /**
     * Get now playing movies.
     *
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    public function nowPlaying(int $page = TMDB_DEFAULT_PAGE): array
    {
        return $this->request('/movie/now_playing', [
            'page' => $page,
            'region' => TMDB_REGION,
        ]);
    }

    /**
     * Get top rated movies.
     *
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    public function topRated(int $page = TMDB_DEFAULT_PAGE): array
    {
        return $this->request('/movie/top_rated', [
            'page' => $page,
            'region' => TMDB_REGION,
        ]);
    }

    /**
     * Discover movies with filters.
     *
     * @param array $filters
     * @return array
     * @throws RuntimeException
     */
    public function discover(array $filters = []): array
    {
        $params = array_merge([
            'page' => TMDB_DEFAULT_PAGE,
            'sort_by' => 'popularity.desc',
            'include_adult' => TMDB_INCLUDE_ADULT,
            'region' => TMDB_REGION,
        ], $filters);

        return $this->request('/discover/movie', $params);
    }

    /**
     * Get movie detail by ID.
     * Uses append_to_response to optimize the API call.
     *
     * @param int $movieId
     * @return array
     * @throws RuntimeException
     */
    public function detail(int $movieId): array
    {
        return $this->request("/movie/{$movieId}", [
            'append_to_response' => 'credits,videos,images',
        ]);
    }

    public function getMovieDetailFormatted(int $movieId): array
    {
        $movie = $this->detail($movieId);

        return [

            "id" => $movie['id'],

            "title" => $movie['title'],


            "poster_url" =>
                isset($movie['poster_path'])
                ? "https://image.tmdb.org/t/p/w500".$movie['poster_path']
                : null,


            "backdrop_url" =>
                isset($movie['backdrop_path'])
                ? "https://image.tmdb.org/t/p/original".$movie['backdrop_path']
                : null,


            "rating" =>
                round($movie['vote_average'],1),


            "release_date" =>
                $movie['release_date'] ?? null,


            "overview" =>
                $movie['overview'] ?? null,


            "genres" =>
                array_map(
                    fn($genre)=>$genre['name'],
                    $movie['genres'] ?? []
                ),


            "runtime" =>
                $movie['runtime'] ?? null,


            "cast" =>
                array_map(
                    function($cast){

                        return [

                            "name"=>$cast['name'],

                            "character"=>$cast['character'],

                            "profile_url" =>
                                $cast['profile_path']
                                ?
                                "https://image.tmdb.org/t/p/w500".$cast['profile_path']
                                :
                                null
                        ];

                    },
                    array_slice(
                        $movie['credits']['cast'] ?? [],
                        0,
                        10
                    )
                ),


            "trailer_url" =>
                $this->getTrailer($movie['videos']['results'] ?? [])

        ];

    }
    
    private function getTrailer(
        array $videos
    ): ?string
    {

        foreach($videos as $video)
        {

            if(
                $video['type']=="Trailer"
                &&
                $video['site']=="YouTube"
            ){

                return "https://youtube.com/watch?v=".$video['key'];

            }

        }


        return null;

    }
    
    /**
     * Search movies by query.
     * Returns empty array directly if the query is empty or whitespace.
     *
     * @param string $query
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    public function search(string $query, int $page = TMDB_DEFAULT_PAGE): array
    {
        if (trim($query) === '') {
            return [];
        }

        return $this->request('/search/movie', [
            'query' => $query,
            'page' => $page,
            'include_adult' => TMDB_INCLUDE_ADULT,
        ]);
    }

    /**
     * Get movie genres.
     *
     * @return array
     * @throws RuntimeException
     */
    public function genres(): array
    {
        return $this->request('/genre/movie/list');
    }

    /**
     * Get movie credits by movie ID.
     *
     * @param int $movieId
     * @return array
     * @throws RuntimeException
     */
    public function credits(int $movieId): array
    {
        return $this->request("/movie/{$movieId}/credits");
    }

    /**
     * Get movie videos by movie ID.
     *
     * @param int $movieId
     * @return array
     * @throws RuntimeException
     */
    public function videos(int $movieId): array
    {
        return $this->request("/movie/{$movieId}/videos");
    }

    /**
     * Get movie recommendations by movie ID.
     *
     * @param int $movieId
     * @return array
     * @throws RuntimeException
     */
    public function recommendations(int $movieId): array
    {
        return $this->request("/movie/{$movieId}/recommendations");
    }

    /**
     * Get movie reviews by movie ID.
     *
     * @param int $movieId
     * @return array
     * @throws RuntimeException
     */
    public function reviews(int $movieId): array
    {
        return $this->request("/movie/{$movieId}/reviews");
    }

    /**
     * Get movie images by movie ID.
     *
     * @param int $movieId
     * @return array
     * @throws RuntimeException
     */
    public function images(int $movieId): array
    {
        return $this->request("/movie/{$movieId}/images");
    }

    /*
    |--------------------------------------------------------------------------
    | Image Helper
    |--------------------------------------------------------------------------
    */

    /**
     * Get poster image URL.
     *
     * @param string|null $path
     * @return string
     */
    public function poster(?string $path): string
    {
        return $this->buildImageUrl($path, TMDB_POSTER_SIZE);
    }

    /**
     * Get backdrop image URL.
     *
     * @param string|null $path
     * @return string
     */
    public function backdrop(?string $path): string
    {
        return $this->buildImageUrl($path, TMDB_BACKDROP_SIZE);
    }

    /**
     * Get profile image URL.
     *
     * @param string|null $path
     * @return string
     */
    public function profile(?string $path): string
    {
        return $this->buildImageUrl($path, TMDB_PROFILE_SIZE);
    }

    /**
     * Get logo image URL.
     *
     * @param string|null $path
     * @return string
     */
    public function logo(?string $path): string
    {
        return $this->buildImageUrl($path, TMDB_LOGO_SIZE);
    }

    /*
    |--------------------------------------------------------------------------
    | Private Method
    |--------------------------------------------------------------------------
    */

    /**
     * Perform HTTP request to TMDB API.
     *
     * @param string $endpoint
     * @param array $params
     * @return array
     * @throws RuntimeException
     */
    private function request(string $endpoint, array $params = []): array
    {
        $params = array_merge([
            'language' => TMDB_LANGUAGE,
        ], $params);

        $cacheKey = $this->buildCacheKey($endpoint, $params);
        $cachedData = null;

        if (!$this->bypassCache) {
            $cachedData = $this->readCache($cacheKey);
        }

        if ($cachedData !== null) {
            return $this->transformImages($cachedData);
        }

        $url = TMDB_BASE_URL . $endpoint;
        if (!empty($params)) {
            $url .= '?' . http_build_query($params);
        }

        $ch = curl_init();
        curl_setopt_array($ch, [
            CURLOPT_URL => $url,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => TMDB_TIMEOUT,
            CURLOPT_CONNECTTIMEOUT => TMDB_CONNECT_TIMEOUT,
            CURLOPT_SSL_VERIFYPEER => TMDB_SSL_VERIFY,
            CURLOPT_SSL_VERIFYHOST => TMDB_SSL_VERIFY ? 2 : 0,
            CURLOPT_HTTPHEADER => $this->buildHeaders(),
            CURLOPT_ENCODING => '',
            CURLOPT_FOLLOWLOCATION => true,
        ]);

        $response = curl_exec($ch);

        if (curl_errno($ch)) {
            $errorMsg = curl_error($ch);
            $errorCode = curl_errno($ch);
            curl_close($ch);
            throw new RuntimeException("TMDB Request Failed (cURL Error {$errorCode}): {$errorMsg}", $errorCode);
        }

        $httpStatusCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($response === false) {
            throw new RuntimeException('TMDB Request Failed: Empty response', 500);
        }

        $data = json_decode($response, true);

        if (json_last_error() !== JSON_ERROR_NONE) {
            throw new RuntimeException('TMDB JSON Decode Error: ' . json_last_error_msg(), json_last_error());
        }

        if ($httpStatusCode < 200 || $httpStatusCode >= 300) {
            $message = $data['status_message'] ?? 'Unknown TMDB HTTP error';
            $code = $data['status_code'] ?? $httpStatusCode;
            throw new RuntimeException("TMDB HTTP Error: {$message}", $code);
        }

        if (!$this->bypassCache) {
            $this->writeCache($cacheKey, $data);
        }

        return $this->transformImages($data);
    }

    /**
     * Build headers for TMDB request.
     *
     * @return array
     */
    private function buildHeaders(): array
    {
        return [
            'Authorization: Bearer ' . TMDB_BEARER_TOKEN,
            'Accept: application/json',
            'User-Agent: ' . TMDB_USER_AGENT,
        ];
    }

    /**
     * Build cache key name.
     *
     * @param string $endpoint
     * @param array $params
     * @return string
     */
    private function buildCacheKey(string $endpoint, array $params): string
    {
        return 'tmdb_' . md5($endpoint . '?' . http_build_query($params)) . '.json';
    }

    /**
     * Read from local cache file.
     *
     * @param string $key
     * @return array|null
     */
    private function readCache(string $key): ?array
    {
        if (!TMDB_CACHE_ENABLED) {
            return null;
        }

        $filePath = rtrim(TMDB_CACHE_PATH, '/\\') . DIRECTORY_SEPARATOR . $key;

        if (!file_exists($filePath)) {
            return null;
        }

        if (filemtime($filePath) + TMDB_CACHE_DURATION < time()) {
            @unlink($filePath);
            return null;
        }

        $content = @file_get_contents($filePath);
        if ($content === false) {
            return null;
        }

        $data = json_decode($content, true);
        if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)) {
            return null;
        }

        return $data;
    }

    /**
     * Write data to local cache file.
     *
     * @param string $key
     * @param array $data
     * @return void
     */
    private function writeCache(string $key, array $data): void
    {
        if (!TMDB_CACHE_ENABLED) {
            return;
        }

        if (!is_dir(TMDB_CACHE_PATH)) {
            @mkdir(TMDB_CACHE_PATH, 0755, true);
        }

        $filePath = rtrim(TMDB_CACHE_PATH, '/\\') . DIRECTORY_SEPARATOR . $key;
        $json = json_encode($data, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);

        if ($json !== false) {
            @file_put_contents($filePath, $json, LOCK_EX);
        }

        // Run cache cleanup probabilistically (e.g., 2% chance on cache write)
        // to avoid expensive directory scans on every write.
        if (mt_rand(1, 50) === 1) {
            $this->clearExpiredCache();
        }
    }

    /**
     * Clear expired cache files.
     *
     * @return void
     */
    private function clearExpiredCache(): void
    {
        if (!is_dir(TMDB_CACHE_PATH)) {
            return;
        }

        $pattern = rtrim(TMDB_CACHE_PATH, '/\\') . DIRECTORY_SEPARATOR . 'tmdb_*.json';
        $files = glob($pattern);

        if ($files === false) {
            return;
        }

        $now = time();
        foreach ($files as $file) {
            if (file_exists($file) && (filemtime($file) + TMDB_CACHE_DURATION < $now)) {
                @unlink($file);
            }
        }
    }

    /**
     * Build URL for image assets.
     * Safe against empty, null, or full URL paths.
     *
     * @param string|null $path
     * @param string $size
     * @return string
     */
    private function buildImageUrl(?string $path, string $size): string
    {
        if ($path === null || trim($path) === '') {
            return '';
        }

        if (str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            return $path;
        }

        $path = ltrim($path, '/');
        return TMDB_IMAGE_BASE_URL . $size . '/' . $path;
    }

    /**
     * Build URL for image assets or return null if not available.
     * Safe against empty, null, or full URL paths.
     *
     * @param string|null $path
     * @param string $size
     * @return string|null
     */
    private function buildFullImageUrl(?string $path, string $size): ?string
    {
        if ($path === null || trim($path) === '') {
            return null;
        }

        if (str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            return $path;
        }

        $path = ltrim($path, '/');
        return TMDB_IMAGE_BASE_URL . $size . '/' . $path;
    }

    /**
     * Recursively transforms TMDB response data by adding poster_url and backdrop_url.
     *
     * @param array $data
     * @return array
     */
    private function transformImages(array $data): array
    {
        if (array_key_exists('poster_path', $data) || array_key_exists('backdrop_path', $data)) {
            if (array_key_exists('poster_path', $data)) {
                $data['poster_url'] = $this->buildFullImageUrl($data['poster_path'], TMDB_POSTER_SIZE);
            }
            if (array_key_exists('backdrop_path', $data)) {
                $data['backdrop_url'] = $this->buildFullImageUrl($data['backdrop_path'], TMDB_BACKDROP_SIZE);
            }
        }

        foreach ($data as $key => $value) {
            if (is_array($value)) {
                $data[$key] = $this->transformImages($value);
            }
        }

        return $data;
    }
}