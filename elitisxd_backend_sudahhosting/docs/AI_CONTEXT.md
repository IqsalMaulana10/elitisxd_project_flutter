# Elitisxd Backend - AI Context

This document is the master architectural and contextual reference for the Elitisxd PHP backend. It serves as the primary context for developers and AI agents executing changes in the codebase.

---

## 1. Project Overview

*   **Project Name:** Elitisxd Backend
*   **Project Goal:** To serve as a high-performance, robust native PHP JSON API supporting the Elitisxd Flutter application.
*   **Application Scope:** Movie review, discovery, and rating aggregation platform. Enables users to access real-time TMDB data, write reviews, bookmark watchlists, and manage favorites.

---

## 2. Technology Stack

*   **Runtime Environment:** PHP 8.2 (Strict types enabled)
*   **Web Server Configuration:** Apache HTTP Server (with `mod_rewrite` enabled)
*   **Database Engine:** MySQL
*   **External Integration:** TMDB API v3

---

## 3. Architecture

Elitisxd Backend implements a decoupled **Clean MVC + Service Layer Architecture** mapping directly to standard clean software principles.

```mermaid
graph TD
    Client[Flutter Client] <-->|JSON Request/Response| Router[Front Controller & Router]
    Router <-->|Dispatch| Controller[Controller Layer]
    Controller <-->|Delegation| Service[Service Layer]
    Service <-->|Entity Mappings| Model[Model Layer]
    Service <-->|API Calls| TMDBService[TMDB Service]
    Model <-->|PDO Singleton Queries| MySQL[(MySQL DB)]
    TMDBService <-->|cURL & Cache| TMDB_API[TMDB API]
```

### Layer Responsibilities
*   **Front Controller (`api/index.php`)**: Bootstraps the application config, initializes global services, builds the DI container, defines explicit API routes, and invokes the router dispatcher.
*   **Router (`core/Router.php`)**: Sanitizes and resolves request URIs and methods relative to runtime subdirectories, maps matching routes, and triggers controller actions.
*   **Controller Layer (`controllers/`)**: Acts as the interface gatekeeper. Extracts queries, validates parameters, handles exceptions centrally, and delivers responses using the `Response` helper.
*   **Service Layer (`services/`)**: Orchestrates business rules, interfaces with DB models, coordinates external service integrations, and structures response payloads.
*   **Model Layer (`models/`)**: Manages physical entity mapping rules and raw SQL statements using the PDO singleton connection pool.
*   **TMDB Service Layer (`TMDBService.php`)**: Manages authentication tokens, executes external cURL requests, implements local caching, and returns native associative array responses.

---

## 4. Folder Structure

Refer to [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) for a complete visual directory tree and detailed structural breakdown.

---

## 5. Coding Rules

*   **Strict Types**: Always write `declare(strict_types=1);` as the first line of execution.
*   **PSR-12**: Enforce standard spacing, method groupings, formatting, and casing rules.
*   **Separation of Logic**:
    *   No raw SQL queries or DB transactions inside controllers.
    *   No direct HTTP cURL queries outside the `TMDBService` gateway class.
    *   Controllers must never execute exit routines or direct JSON outputs (must use `Response` helper methods).
*   **Error Cleanliness**: Catch and resolve errors immediately utilizing early exits to limit nested block indentations.
*   **Documentation Formatting**: Divide functional sections using standard layout comments:
    ```php
    /*
    |--------------------------------------------------------------------------
    | Section Name
    |--------------------------------------------------------------------------
    */
    ```

---

## 6. Backend Flow

For a full sequence description of request parsing, caching lifecycle, and database aggregation, see [ARCHITECTURE.md](ARCHITECTURE.md#api-flow).

---

## 7. Router

*   **Entry Point File:** [api/index.php](file:///d:/kulyah/project/elitis_bckend/api/index.php)
*   **Router Class:** [core/Router.php](file:///d:/kulyah/project/elitis_bckend/core/Router.php)
*   **Configurations:** `/api/.htaccess` redirects all dynamic paths to the Front Controller.
*   **Routing Execution Details:** Enforces explicit array mapping definitions `[Controller::class, 'method']`. Resolves path prefixes dynamically relative to local subfolders. Supports group structures and middleware chaining.

---

## 8. TMDB Integration

*   **Service File:** [TMDBService.php](file:///d:/kulyah/project/elitis_bckend/services/TMDBService.php)
*   **Image Urls:** Automatically formats asset subpaths into absolute URLs using configuration-based scales (e.g. `w300`, `w500`, `original`). Safe against nulls, blanks, or already absolute URLs.
*   **Caching Strategy:** Stores response arrays as JSON file caches under `cache/tmdb_*.json`. Validates cache times against file modification times. Employs a 2% probabilistic garbage sweep (`mt_rand(1, 50) === 1`) on cache writes to reduce disk list overhead.
*   *For API specifications, caching models, and configurations, refer to [TMDB.md](TMDB.md).*

---

## 9. Database

*   **Database Config:** [database.php](file:///d:/kulyah/project/elitis_bckend/config/database.php)
*   **Entities:** Conceptual schema maps to `users`, `favorites`, `watchlists`, `reviews`, and `admin` tables. Movie details are loaded on-the-fly from TMDB and merged dynamically inside service layers.
*   *For entity schemas, relational mappings, index rules, and ERD diagrams, refer to [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md).*

---

## 10. Services

Services house the business rules of the application.
*   **TMDBService**: Directly communicates with TMDB, resolves image details, parses query structures, and manages data caching.
*   **MovieService**: Orchestrates feed combinations (such as `home()`), manages discovery filters, and handles merging database interaction attributes (favorite statuses, watchlist checks, user scores) into raw TMDB data arrays.
*   *For Service layer specifications, refer to [ARCHITECTURE.md](ARCHITECTURE.md#service-layer).*

---

## 11. Controllers

Controllers receive request data, execute simple parameter boundary checks, and delegate operations to services.
*   **MovieController**: Reads movie identifiers (`id`), enforces search limits, checks filters, and outputs JSON arrays using the global `Response` utility.
*   *For Controller layer specifications, refer to [ARCHITECTURE.md](ARCHITECTURE.md#controller-layer).*

---

## 12. Middleware

*   **Location:** `/middleware` folder.
*   **Planned Architecture:** Router groups inherit prefix paths and middleware checks (e.g., `AuthMiddleware` for `/favorite` routes) to intercept requests before executing controller targets.

---

## 13. Helpers

Global utility functions mapping to general application requirements:
*   [response.php](file:///d:/kulyah/project/elitis_bckend/helpers/response.php): JSON Response formatting helper.
*   [jwt_helper.php](file:///d:/kulyah/project/elitis_bckend/helpers/jwt_helper.php): Encodes, decodes, and verifies JWT Bearer tokens.
*   [upload.php](file:///d:/kulyah/project/elitis_bckend/helpers/upload.php): Handles local file uploads for user avatars and custom headers.
*   [validator.php](file:///d:/kulyah/project/elitis_bckend/helpers/validator.php): Parses validation constraints.
*   [auth.php](file:///d:/kulyah/project/elitis_bckend/helpers/auth.php): Authenticates account passwords.

---

## 14. API Flow

Reference [ARCHITECTURE.md](ARCHITECTURE.md#api-flow) for request parsing sequence structures.

---

## 15. Development Rules

*   **No Code Churn**: Do not modify existing service method signatures without explicit permission.
*   **No Custom Frameworks**: Keep the structure native PHP.
*   **Test Before Commits**: Run PHP syntax checks (`php -l`) on any modified script file before committing changes.

---

## 16. AI Rules

*   **Read context:** Always load and read [docs/AI_CONTEXT.md](AI_CONTEXT.md) and related files in this folder before writing files.
*   **Strict Coding style:** Enforce PSR-12 spacing, explicit strict types, parameters, return type declarations, and PHPDocs.
*   **Separation of Layers:** Ensure logic is stored inside appropriate layers (Services for business rules, Models for queries, Controllers for gatekeeping inputs).

---

## 17. Deployment

Deploy local developer builds (XAMPP/Docker) directly to production targets on InfinityFree (`https://elitisxd.ct.ws`). Detailed instructions are documented in [DEPLOYMENT.md](DEPLOYMENT.md).

---

## 18. Future Roadmap

Reference [ROADMAP.md](ROADMAP.md) for immediate modules, database schemas, deployment checklists, and long-term features.
