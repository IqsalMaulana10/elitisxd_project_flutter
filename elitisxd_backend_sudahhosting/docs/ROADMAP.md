# Elitisxd Backend - Development Roadmap

This document maps out completed features, in-progress modules, and long-term improvements planned for the Elitisxd PHP backend.

---

## Current Roadmap Checklist

### Core Setup & Utilities
*   [x] **Config Setup**: Application configurations initialized (`app.php`, `database.php`, `tmdb.php`, `jwt.php`, `cors.php`).
*   [x] **Helpers Layer**: Core helpers completed (`response.php` JSON outputs, `jwt_helper.php` signature encodes, `upload.php` file inputs, `validator.php` fields check, `auth.php` passwords).
*   [x] **Front Controller Core**: Centralized entry routing `Router` class and Apache `api/.htaccess` redirect rules implemented.

### Movie Module
*   [x] **TMDB Service**: Communication methods, dynamic sizing resolvers, error parsers, and a 2% probabilistic file caching system created.
*   [x] **Movie Service**: Data logic aggregator, popular/trending feed combiner (`home()`), and DB merge structures implemented.
*   [x] **Movie Controller**: Enforces query rules, parameter ranges, and routes responses using the centralized `execute()` try-catch helper.

### Auth & User Module
*   [ ] **User Model**: Mappings to database tables (`users` table).
*   [ ] **Auth Service**: Logic rules for registration, password hashing, and user credential validation.
*   [ ] **Auth Controller**: Validates POST bodies and logs users in.
*   [ ] **Auth Middleware**: Validates JWT Bearer tokens and rejects unauthorized routes.

### User Interaction Modules
*   [ ] **Favorite Module**: Models and controller routes to link users with TMDB movie favorites.
*   [ ] **Watchlist Module**: Models and controller routes to manage watchlists.
*   [ ] **Reviews Module**: Models and controller routes for local rating scales (1-10) and user comments.

### Admin Dashboard
*   [ ] **Admin Controller**: Metric aggregation and user suspension routes.
*   [ ] **Admin Logging**: Audit logging inside `admin` table.

### Testing & Verification
*   [ ] **Unit Testing**: Implement lightweight PHPUnit testing suite or API verification scripts in scratch space.
*   [ ] **Integration Verification**: Validate endpoint performance.

### Deployment & Client Integration
*   [ ] **InfinityFree Hosting Setup**: Establish MySQL databases and deploy code.
*   [ ] **Flutter Integration**: Test connections between Flutter http clients and production endpoints (`https://elitisxd.ct.ws/api/`).

---

## Long-Term Improvements

1.  **Redis Cache Integration:** Replace local `/cache` file storage with Redis in-memory storage for faster data reads.
2.  **API Versioning:** Update routing system to resolve paths via `/api/v1/...` to allow backward-compatible contract evolution.
3.  **Dynamic Rate Limiting:** Implement middleware utilizing client IP addresses to restrict users to a maximum of 60 requests per minute to prevent abuse.
4.  **Continuous Integration/Continuous Deployment (CI/CD):** Configure automated GitHub Actions pipelines to run code style checks (PSR-12) and deploy to production servers upon pushes.
5.  **Recommendation Engine:** Analyze local database ratings and favorites to deliver personalized movie recommendations directly to the user.
