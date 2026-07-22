# Elitisxd Backend - Security Model

This document outlines the security architecture, data validation guidelines, and protection measures implemented in the Elitisxd backend.

---

## Authentication & Authorization

### 1. JSON Web Tokens (JWT)
*   **Implementation:** Authenticated client sessions use JWTs containing secure payload signatures. The tokens are encoded and verified using [JWTHelper](file:///d:/kulyah/project/elitis_bckend/helpers/jwt_helper.php).
*   **Security Configuration:** Keys, algorithms (e.g. HS256), token lifetimes, and leeway parameters are configured globally in [config/jwt.php](file:///d:/kulyah/project/elitis_bckend/config/jwt.php).
*   **Bearer Auth:** Clients send tokens in HTTP request headers:
    ```http
    Authorization: Bearer <JWT_TOKEN>
    ```

### 2. Password Hashing
*   **Implementation:** User passwords must be processed using secure bcrypt hashing algorithms (`PASSWORD_BCRYPT` with a minimum cost factor of 10) via PHP's `password_hash()` and verified using `password_verify()`.
*   **No Plaintext:** Plaintext passwords are never stored in the database.

---

## Network & Access Control

### 1. Cross-Origin Resource Sharing (CORS)
*   **Implementation:** CORS policies are handled in `config/cors.php`, defining allowed origins, headers, and request verbs to block unverified web request origins.

### 2. HTTPS Communication
*   **Enforcement:** In production (`https://elitisxd.ct.ws`), the application relies on SSL/TLS encryption. All requests to backend APIs must occur over HTTPS.

---

## Data Protection & Injection Prevention

### 1. SQL Injection (SQLi) Prevention
*   **Prepared Statements:** All database interactions are executed using PDO prepared statements:
    ```php
    $stmt = $pdo->prepare("SELECT * FROM users WHERE email = :email");
    $stmt->execute(['email' => $email]);
    ```
*   **No SQL Concatenation:** Concatenating variable parameters directly into query strings is strictly prohibited.

### 2. Input Validation
*   **Parameters Filter:** Query parameters and request variables must be parsed using PHP validation filters (e.g. `filter_input` with `FILTER_VALIDATE_INT`).
*   **Search Boundaries:** Enforce validation rules on inputs (e.g., query must be non-empty, page numbers must be positive integers).

### 3. Output Sanitization
*   **JSON Encoding:** The helper `Response::success` encodes outputs using `json_encode()` with `JSON_UNESCAPED_UNICODE`, automatically converting characters safely.
*   **HTML Escaping:** If data is printed to administrative panels, sanitize it using `htmlspecialchars()` to prevent Cross-Site Scripting (XSS).

---

## Key and Token Protection

### 1. TMDB Credentials
*   **Bearer Authentication:** TMDB queries use a read-only Authorization Bearer token instead of query parameter keys, keeping tokens hidden in transit.
*   **Constant Insulation:** The credentials (`TMDB_BEARER_TOKEN` and `TMDB_API_KEY`) are stored in [config/tmdb.php](file:///d:/kulyah/project/elitis_bckend/config/tmdb.php) and kept out of public repositories.

---

## Future Enhancements

*   **Middleware Guards:** Intercept protected routes and parse JWT payloads using `AuthMiddleware` before executing controller actions.
*   **Rate Limiter:** Introduce IP-based rate limiting (e.g., max 60 calls per minute) to protect backend services from Denial of Service (DoS) attacks.
*   **Log Redaction:** Sanitize log outputs to ensure sensitive data (passwords, JWT payloads) is never printed to server disk logs.
