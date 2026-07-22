# Elitisxd Backend - TMDB Integration

This document details the configuration, connection flow, query caching, and image resolution methods for The Movie Database (TMDB) API integration.

---

## Configuration & Credentials

All settings are configured in [config/tmdb.php](file:///d:/kulyah/project/elitis_bckend/config/tmdb.php):
*   **Bearer Token Authorization:** TMDB requests authorize using an HTTP Bearer header to keep parameters secure in transit.
*   **Timeouts:** Configured connection timeouts (10 seconds) and total request timeouts (15 seconds) protect API threads from locking.
*   **SSL Verification:** Enabled (`CURLOPT_SSL_VERIFYPEER => true`) to verify SSL certificates in production.

---

## Endpoint Mapping in TMDBService

`TMDBService` acts as the single gateway for all TMDB queries:

| Service Method | TMDB Endpoint | Purpose |
| :--- | :--- | :--- |
| `popular` | `/movie/popular` | Fetches popular movies |
| `trending` | `/trending/movie/{timeWindow}` | Fetches trending movies |
| `upcoming` | `/movie/upcoming` | Fetches upcoming releases |
| `nowPlaying` | `/movie/now_playing` | Fetches currently playing movies |
| `topRated` | `/movie/top_rated` | Fetches highly rated movies |
| `discover` | `/discover/movie` | Searches movies with criteria filters |
| `detail` | `/movie/{movieId}` | Fetches movie details (optimizes payload with `append_to_response`) |
| `search` | `/search/movie` | Searches movies by text query |
| `genres` | `/genre/movie/list` | Lists movie genres |
| `credits` | `/movie/{movieId}/credits` | Fetches movie cast and crew details |
| `videos` | `/movie/{movieId}/videos` | Fetches movie video references (YouTube/Vimeo) |
| `recommendations` | `/movie/{movieId}/recommendations` | Fetches recommended movies |
| `reviews` | `/movie/{movieId}/reviews` | Fetches reviews from TMDB |
| `images` | `/movie/{movieId}/images` | Fetches movie backdrops, posters, and logos |

---

## Caching Strategy

To avoid hitting rate limits and minimize latency, requests are cached locally on disk.

```mermaid
graph TD
    Request[1. Request Endpoint & Params] --> Key[2. Generate md5 Hash Cache Key]
    Key --> Check{3. Is Caching Enabled?}
    Check -- No --> Fetch[6. Execute cURL Request]
    Check -- Yes --> Exist{4. Does Cache File Exist?}
    Exist -- No --> Fetch
    Exist -- Yes --> Expired{5. Is Cache Expired?}
    Expired -- Yes --> Fetch
    Expired -- No --> Read[Read cache and return array]
    Fetch --> Save[Save fresh data to cache]
    Save --> GC[Probabilistic garbage collection scan]
    Save --> Return[Return payload array]
```

*   **Cache Filename Format:** `tmdb_<md5(endpoint_and_params_query)>.json`.
*   **Cache Lifetime:** Configured in `TMDB_CACHE_DURATION` (defaults to 3600 seconds / 1 hour).
*   **Cache Directory:** `cache/` (must be writable by the web server).
*   **Probabilistic Garbage Collection:** To keep the file count manageable without heavy listing operations on every request, `writeCache` triggers an expired cache check with a 2% chance (`mt_rand(1, 50) === 1`).

---

## Image URL Resolution

TMDB payloads return relative file paths (e.g. `/5K6VdF4Z7829283.jpg`). We resolve these paths to absolute URLs:
*   `poster(?string $path)` -> Uses `TMDB_POSTER_SIZE` (`w500`)
*   `backdrop(?string $path)` -> Uses `TMDB_BACKDROP_SIZE` (`original`)
*   `profile(?string $path)` -> Uses `TMDB_PROFILE_SIZE` (`w300`)
*   `logo(?string $path)` -> Uses `TMDB_LOGO_SIZE` (`w300`)

### Safe Resolution Rules
The image helper logic checks for edge cases:
1.  **Empty/Null Paths:** Returns an empty string `""` to prevent syntax errors.
2.  **Absolute URLs:** Returns the path directly if it already starts with `http://` or `https://`.
3.  **Path Trimming:** Safely strips leading slashes from paths before appending them to base URLs to avoid double slashes.

---

## Error Handling Flow

Any failures during API requests are handled systematically:
1.  **cURL Connection Errors:** If the host is unreachable, the request times out, or SSL validation fails, the service throws a `RuntimeException` with the cURL error message.
2.  **HTTP Status Check:** Any non-2xx response from TMDB throws a `RuntimeException` containing TMDB's `status_message`.
3.  **JSON Decodes:** Invalid JSON responses throw a `RuntimeException` containing the JSON decode error details.
