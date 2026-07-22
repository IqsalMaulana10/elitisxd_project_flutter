# Changelog

All notable changes to the Elitisxd Backend project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-07-11

This is the initial production-ready version of the Elitisxd Backend routing core and Movie module.

### Added
*   **Front Controller Entry Point (`api/index.php`)**: Established single entry point for API routing, service instantiation, and dependency injection container initialization.
*   **Apache Redirects (`api/.htaccess`)**: Added Apache rewrite rules to route all API subpaths through the Front Controller.
*   **Router Engine (`core/Router.php`)**: Developed a dynamic routing engine supporting explicit route registration mapping (`[Controller::class, 'method']`), grouping (`group()`), and chainable route middlewares. Includes automated HTTP 404, 405, and 500 error mapping.
*   **TMDB API Client (`services/TMDBService.php`)**: Implemented a final version of the TMDB service using PHP 8.2 and cURL, supporting Bearer Token authorization, custom timeouts, dynamic image path formatting, and `append_to_response` query parameter mapping.
*   **Movie Business Logic (`services/MovieService.php`)**: Developed service mapping to fetch and bundle homepage sections (`trending`, `popular`, `now_playing`, `top_rated`, `upcoming`) and resolve details while providing placeholders for database reviews and bookmark states.
*   **Movie Endpoint Controller (`controllers/MovieController.php`)**: Created controllers enforcing strict boundary validations for page offsets, text searches, and movie IDs. Features a centralized `execute()` handler to format all client outputs.
*   **Caching Engine**: Added disk caching (`cache/tmdb_*.json`) with validation checking and a 2% probabilistic directory scan cleanup routine.
*   **Database Schema & Seeds**: Added SQL schemas and data seeding templates inside `database/` directory.
*   **Service Health Check (`health()`)**: Added diagnostic connection tests to verify TMDB API availability.
*   **Placeholder Controllers**: Added minimal class files for `AuthController` and `FavoriteController` to ensure proper autoloader compilation of class references.

### Changed
*   **Entry Point Folder Structure**: Shifted the primary front controller from `public/index.php` to `api/index.php` to align with the hosting provider's directory layouts.
*   **API Path Parsing**: Refactored the route parser in `core/Router.php` to strip server subdirectories and `/api` prefixes dynamically relative to `SCRIPT_NAME`.
*   **Image URL Resolvers**: Enhanced image helpers to support nullable strings (`?string`) to prevent type errors on null assets.
*   **Cache GC Frequency**: Changed the cache garbage collection routine from running on every request to running probabilistically (2% chance) during write operations.
*   **Detail Endpoint Calls**: Optimized details fetching to pull casting lists, posters, backdrops, and videos in a single round-trip by utilizing TMDB's `append_to_response` parameter.

### Removed
*   **Obsolete Directory**: Removed the old `public/` directory, including `public/index.php` and `public/.htaccess`, to prevent project structure duplicates.
