# Elitisxd Backend - Developer Contribution Guidelines

Welcome to the Elitisxd project! To maintain code quality, security, and cleanliness as the team grows, please adhere to the following development guidelines.

---

## Coding Style

*   **Standards:** Strict compliance with **PSR-12** formatting rules.
*   **Runtime:** target PHP 8.2 compatible syntax.
*   **Typing:**
    *   Include `declare(strict_types=1);` as the first statement in all PHP files.
    *   Explicitly type all class properties, method parameters, and returns. Use nullable indicators (e.g. `?string`) where appropriate.
*   **Design Cleanliness:**
    *   Write brief, readable methods. Follow the **SOLID** principles.
    *   Avoid nested logic paths by writing early returns.
    *   Keep logic strictly separated:
        *   Controllers handle HTTP validation and JSON output formatting.
        *   Services handle business logic, data merging, and external calls.
        *   Models handle direct database operations.
*   **Section Comments:** Label functional segments using the standard format:
    ```php
    /*
    |--------------------------------------------------------------------------
    | Section Name
    |--------------------------------------------------------------------------
    */
    ```

---

## Branch Naming Conventions

*   Prefix all branch names with the type of work:
    *   `feature/` - new features (e.g., `feature/auth-jwt-login`)
    *   `bugfix/` - issue fixes (e.g., `bugfix/cache-expiration-time`)
    *   `refactor/` - code improvements without behavior changes (e.g., `refactor/router-groups`)
    *   `docs/` - documentation edits (e.g., `docs/api-responses`)
*   Use lowercase letters and separate words with hyphens (e.g., `feature/favorite-bookmarks-list`).

---

## Commit Messages

Write clear, imperative commit messages:
*   Format: `[prefix] Brief description of changes`
*   Prefixes:
    *   `[feat]` - New feature implemented.
    *   `[fix]` - Bug resolved.
    *   `[refactor]` - Code cleanups.
    *   `[docs]` - Documentation edits.
    *   `[chore]` - Build files or tooling changes.
*   *Example:* `[feat] Add JWT authentication helper for profile endpoints`

---

## Pull Request Process

1.  **Branch Off:** Pull the latest changes from `main` or `development` before starting work.
2.  **Lint Check:** Always execute a syntax verification check on modified PHP files:
    ```bash
    php -l path/to/file.php
    ```
3.  **Create PR:** Open a Pull Request referencing the related issue.
4.  **Changelog:** Document important updates in `docs/CHANGELOG.md`.

---

## Code Review

*   All Pull Requests must pass style checks and obtain at least one peer approval before merging.
*   Reviewers check for:
    *   Adherence to architecture boundaries (e.g., no raw SQL in controllers).
    *   Prepared statements for SQL safety.
    *   Adequate exception handling and boundary checks.
    *   Meaningful PHPDocs and comment cleanliness.

---

## Testing Rules

*   Write manual validation scripts in the `scratch/` directory to verify new endpoints.
*   Ensure that any automated test suites (e.g. PHPUnit) pass locally before submitting code for review.
