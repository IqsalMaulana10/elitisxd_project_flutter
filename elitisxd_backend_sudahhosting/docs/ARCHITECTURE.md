# Elitisxd Backend - Architecture

This document details the backend architectural pattern, layout guidelines, request workflows, and software engineering principles implemented in the Elitisxd project.

---

## Clean Architecture Principles

To build a codebase that is scalable, maintainable, and easy to deploy on shared servers, we adhere to the following principles:

1.  **Separation of Concerns (SoC):** Each layer has distinct responsibilities. Controllers do not parse SQL, and Database Models do not parse HTTP headers.
2.  **Dependency Rule:** Core business rules are independent of external frameworks or libraries. Layer dependencies point inwards:
    *   *Controller* -> *Service* -> *Model / TMDBService* -> *Database / External API*
3.  **Single Responsibility Principle (SRP):** Each class does exactly one thing. For example, `TMDBService` acts only as the TMDB API communication client.
4.  **Open/Closed Principle (OCP):** Designing modules (like the Front Controller and Router) so they are open to extension (e.g. adding new endpoints or middleware) but closed to modifications of the core dispatcher code.
5.  **DRY (Don't Repeat Yourself):** Reusable utilities like the cURL dispatch method, response wrappers, and exception catch blocks are centralized.

---

## Architectural Flow Diagrams

### Core Architecture Flow (Local Database Mappings)

```mermaid
graph TD
    Client[Flutter Client] -->|1. HTTP Request| Router[Front Controller & Router]
    Router -->|2. Route Match & Dispatch| Controller[Controller Layer]
    Controller -->|3. Centrally Execute Callback| Service[Service Layer]
    Service -->|4. Query Data| Model[Model Layer]
    Model -->|5. SQL Statements| DB[(MySQL Database)]
    DB -->|6. Raw Database Arrays| Model
    Model -->|7. Entity Array| Service
    Service -->|8. Formatted Response Data| Controller
    Controller -->|9. JSON Output Success/Error| Client
```

### External Integration Flow (TMDB Gateway)

```mermaid
graph TD
    Client[Flutter Client] -->|1. HTTP Request| Router[Front Controller & Router]
    Router -->|2. Dispatch Action| Controller[Controller Layer]
    Controller -->|3. Invoke Service| MovieService[Movie Service]
    MovieService -->|4. Query API| TMDBService[TMDB Service]
    TMDBService -->|5a. Check Cache| Cache[(File Cache)]
    Cache -.->|5b. Return Cache Data| TMDBService
    TMDBService -->|6a. cURL Exec on Cache Miss| TMDB_API[TMDB API v3]
    TMDB_API -.->|6b. JSON Payload| TMDBService
    TMDBService -->|7. Return Response Array| MovieService
    MovieService -->|8. Return Payload Array| Controller
    Controller -->|9. Output JSON | Client
```

---

## Layer Responsibilities

### 1. Front Controller & Routing Layer
*   **Files:** `api/index.php`, `core/Router.php`
*   **Responsibilities:**
    *   Initialize constants and autoloader requires.
    *   Instantiate services and register them inside the Dependency Injection (DI) container.
    *   Match paths relative to subfolders and parse dynamic segments.
    *   Dispatch actions to matched controller methods or throw structured 404/405/500 errors.

### 2. Controller Layer
*   **Files:** `/controllers/*Controller.php`
*   **Responsibilities:**
    *   Interface between the routing core and business services.
    *   Validate query parameters (such as `page` limits, positive ID integers, search strings).
    *   Delegate operations to services using the centralized execution method `execute()`.
    *   Format HTTP outcomes using static helpers (`Response::success`, `Response::error`).

### 3. Service Layer
*   **Files:** `/services/*Service.php`
*   **Responsibilities:**
    *   House all business rules (such as checking criteria, sorting results, merging sets).
    *   Inject dependencies (like `TMDBService`) through the class constructor.
    *   Prepare and format clean associative arrays to return to controllers.

### 4. Model Layer
*   **Files:** `/models/*Model.php`
*   **Responsibilities:**
    *   Map domain properties to database tables.
    *   Perform SQL selections, updates, deletions, and inserts using secure prepared statements.
    *   Isolate SQL parameters completely from outer routing contexts.

### 5. Utility Helpers
*   **Files:** `/helpers/*php`
*   **Responsibilities:** Provide stateless utilities for general requirements (JWT payload handling, file uploading configurations, hashing, schema checking, and JSON output formatting).
