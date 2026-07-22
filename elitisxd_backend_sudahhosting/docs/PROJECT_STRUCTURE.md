# Elitisxd Backend - Project Structure

This document describes the directory structure, file organization, and layout conventions of the Elitisxd backend.

---

## Directory Tree

```text
elitis_bckend/
├── api/                     # Front Controller (Entry Point)
│   ├── .htaccess            # Apache rewrites for /api subpaths
│   └── index.php            # Boots config, registers container & API endpoints
├── cache/                   # Writable directory for TMDB query file caches
├── config/                  # Settings and global constant definitions
│   ├── app.php              # Timezones, locales, error modes
│   ├── constants.php        # Upload limits, page boundaries, paths
│   ├── cors.php             # Access headers configuration
│   ├── database.php         # PDO database configuration (Singleton)
│   ├── jwt.php              # Auth keys, algorithm, session durations
│   └── tmdb.php             # TMDB API keys, base URLs, timeouts, cache paths
├── controllers/             # Controllers handling request variables and outputs
│   ├── AdminController.php  # (Placeholder)
│   ├── AuthController.php   # (Placeholder class for compilation safety)
│   ├── FavoriteController.php# (Placeholder class for compilation safety)
│   └── MovieController.php  # Handles all movie-specific inputs and validations
├── core/                    # Core modules
│   └── Router.php           # Maps URLs and handles request dispatching
├── database/                # SQL definitions
│   ├── schema.sql           # Database schema template
│   └── seed.sql             # SQL mock insert queries
├── helpers/                 # Utility files
│   ├── auth.php             # Password encryption and parsing
│   ├── jwt_helper.php       # Encodes/decodes JWT authorization headers
│   ├── response.php         # standardizes JSON outputs success/error formats
│   ├── upload.php           # Image upload validators
│   └── validator.php        # Input formats validator
├── logs/                    # System logs
├── middleware/              # Router path filter classes (Auth, Role check)
├── models/                  # SQL entity data models
├── services/                # Business logic layer
│   ├── MovieService.php     # Aggregates results and prepares response sets
│   └── TMDBService.php      # Connects directly to external TMDB API
└── uploads/                 # Uploaded files
    ├── banner/
    └── profile/
```

---

## Key Files & Responsibilities

### 1. [api/index.php](file:///d:/kulyah/project/elitis_bckend/api/index.php)
The Front Controller entry point. It imports configurations, initializes services, defines the dependency container, registers endpoints, and executes the router.

### 2. [core/Router.php](file:///d:/kulyah/project/elitis_bckend/core/Router.php)
The routing engine. It parses the request method and path, matches them against registered routes, verifies classes and methods, and executes controller actions.

### 3. [services/TMDBService.php](file:///d:/kulyah/project/elitis_bckend/services/TMDBService.php)
The single source of truth for TMDB integration. Resolves API queries, manages file caches, cleans expired cache items, and processes image helper URLs.

### 4. [services/MovieService.php](file:///d:/kulyah/project/elitis_bckend/services/MovieService.php)
Acts as the intermediate business layer. Merges home feeds and structures response payloads to merge user interaction flags (e.g. watchlist, favorites) in the future.

### 5. [controllers/MovieController.php](file:///d:/kulyah/project/elitis_bckend/controllers/MovieController.php)
Translates HTTP inputs (GET parameters) into validated service inputs. Uses a centralized execution wrapper to handle error boundaries.

### 6. [helpers/response.php](file:///d:/kulyah/project/elitis_bckend/helpers/response.php)
Unifies JSON outputs across the application. Provides `success()` and `error()` helpers.
