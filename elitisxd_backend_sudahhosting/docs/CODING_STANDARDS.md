# Elitisxd Backend - Coding Standards

This document establishes the official coding standards, code layout regulations, and programming best practices for the Elitisxd PHP backend.

---

## Language Standard: PHP 8.2

*   **Strict Typing:** Every PHP file must declare strict types on the first execution line:
    ```php
    <?php
    declare(strict_types=1);
    ```
*   **Property Promotion:** Use constructor property promotion to declare class dependencies:
    ```php
    public function __construct(
        private readonly TMDBService $tmdbService
    ) {}
    ```
*   **Strict Return Type & Parameter Hints:** Define data types explicitly for all method signatures. Use nullable type indicators (e.g. `?array`) when return types may be empty:
    ```php
    private function readCache(string $key): ?array
    ```

---

## Coding Style Guide (PSR-12)

*   **Casing:**
    *   Class names use `PascalCase` (e.g. `MovieController`).
    *   Method names and variables use `camelCase` (e.g. `nowPlaying`, `movieId`).
    *   Constants use UPPERCASE (e.g. `TMDB_CACHE_DURATION`).
*   **Braces Layout:**
    *   Opening braces for classes and methods must go on the next line.
    *   Opening braces for control structures (if, foreach, try) must go on the same line.
*   **Indentation:** Enforce 4-space indentation. Tabs are strictly prohibited.
*   **Spacing:** Single spaces between parameters, control statements, and operator expressions.

---

## Clean Code Principles

*   **DRY (Don't Repeat Yourself):** Consolidate repetitive tasks. For example, all TMDB HTTP query logic is isolated in a single private `request()` method.
*   **KISS (Keep It Simple, Stupid):** Avoid overly complex architectures. Prefer straightforward classes and direct array mappings.
*   **SOLID Principles:**
    *   *Single Responsibility (SRP):* Classes do exactly one job.
    *   *Open/Closed (OCP):* Design systems that are open to extension but closed to modification.
*   **Early Returns:** Minimize nested code paths. Check error conditions early and return immediately.
    ```php
    // Good:
    if (trim($query) === '') {
        return [];
    }
    return $this->request('/search/movie', ...);
    ```

---

## Documentation (PHPDoc)

*   Every class, property, and method must include standard PHPDoc annotations detailing parameter expectations and return models:
    ```php
    /**
     * Search movies by query.
     *
     * @param string $query
     * @param int $page
     * @return array
     * @throws RuntimeException
     */
    ```

---

## Error & Exception Handling

*   **No Exit in Logic Layers:** Never call `die`, `exit`, or print output directly in Service or Model classes.
*   **Throw Exceptions:** Throw standard exceptions (such as `RuntimeException` or `InvalidArgumentException`) inside Services if checks fail or queries crash.
*   **Centralized Error Parsing:** Catch all exceptions centrally inside controllers using execution wrappers (e.g., `execute(callable $callback)`) to format responses using the `Response` helper.
