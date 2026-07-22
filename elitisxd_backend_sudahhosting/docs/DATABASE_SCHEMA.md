# Elitisxd Backend - Database Schema

This document details the database architecture of the Elitisxd application.

---

## Why Movie Data is NOT Stored Locally

The local database stores user-generated data (accounts, reviews, bookmarks, and logs) but **does not store static movie information** (titles, overviews, ratings, casting, posters, etc.).

*   **Real-time Data Sync:** Storing millions of movies locally requires immense storage capacity and constant background syncing to reflect new releases, edits, or trending updates.
*   **Storage Optimization:** Leveraging TMDB as the primary database of record keeps the local MySQL database extremely small, fast, and hosting-friendly (crucial for limited server plans like InfinityFree).
*   **Decoupled Payload Merging:** The backend retrieves movie details on-the-fly from TMDB and dynamically injects local properties (such as user watchlist flags or custom review lists) at the service layer before returning it to the user.

---

## Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    users ||--o{ favorites : "has favorites"
    users ||--o{ watchlists : "has watchlists"
    users ||--o{ reviews : "writes reviews"
    users ||--o{ admin : "action logged"

    users {
        int id PK
        string username UNIQUE
        string email UNIQUE
        string password
        string role "admin | user"
        string status "active | inactive | banned"
        string avatar
        datetime created_at
        datetime updated_at
    }

    favorites {
        int id PK
        int user_id FK
        int movie_id "TMDB ID"
        datetime created_at
    }

    watchlists {
        int id PK
        int user_id FK
        int movie_id "TMDB ID"
        datetime created_at
    }

    reviews {
        int id PK
        int user_id FK
        int movie_id "TMDB ID"
        int rating "1 - 10"
        text review_text
        datetime created_at
        datetime updated_at
    }

    admin {
        int id PK
        int user_id FK
        string action
        string target
        datetime created_at
    }
```

---

## Table Details

### 1. `users`
*   **Tujuan:** Manages account profiles, login credentials, and permission authorization scopes.
*   **Columns:**
    *   `id` (INT, Primary Key, Auto Increment)
    *   `username` (VARCHAR(50), Unique Index, Not Null)
    *   `email` (VARCHAR(100), Unique Index, Not Null)
    *   `password` (VARCHAR(255), Not Null)
    *   `role` (VARCHAR(20), Not Null, Default: `'user'`) - Allowed: `'user'`, `'admin'`
    *   `status` (VARCHAR(20), Not Null, Default: `'active'`) - Allowed: `'active'`, `'inactive'`, `'banned'`
    *   `avatar` (VARCHAR(150), Nullable, Default: `'default-avatar.png'`)
    *   `created_at` (DATETIME, Not Null)
    *   `updated_at` (DATETIME, Nullable)
*   **Indices:**
    *   `idx_users_username` on `username`
    *   `idx_users_email` on `email`

### 2. `favorites`
*   **Tujuan:** Connects users to their marked favorite movies.
*   **Columns:**
    *   `id` (INT, Primary Key, Auto Increment)
    *   `user_id` (INT, Foreign Key referencing `users(id)`, Cascade On Delete)
    *   `movie_id` (INT, TMDB Movie ID Index, Not Null)
    *   `created_at` (DATETIME, Not Null)
*   **Constraints:**
    *   Unique constraint on `(user_id, movie_id)` to avoid duplicates.
*   **Indices:**
    *   `idx_favorites_user_movie` on `(user_id, movie_id)`
    *   `idx_favorites_movie` on `movie_id`

### 3. `watchlists`
*   **Tujuan:** Tracks books/bookmarks of movies the user plans to watch in the future.
*   **Columns:**
    *   `id` (INT, Primary Key, Auto Increment)
    *   `user_id` (INT, Foreign Key referencing `users(id)`, Cascade On Delete)
    *   `movie_id` (INT, TMDB Movie ID Index, Not Null)
    *   `created_at` (DATETIME, Not Null)
*   **Constraints:**
    *   Unique constraint on `(user_id, movie_id)` to avoid duplicate bookmarks.
*   **Indices:**
    *   `idx_watchlist_user_movie` on `(user_id, movie_id)`
    *   `idx_watchlist_movie` on `movie_id`

### 4. `reviews`
*   **Tujuan:** Stores platform-specific user ratings (1-10 scale) and movie review critiques.
*   **Columns:**
    *   `id` (INT, Primary Key, Auto Increment)
    *   `user_id` (INT, Foreign Key referencing `users(id)`, Cascade On Delete)
    *   `movie_id` (INT, TMDB Movie ID Index, Not Null)
    *   `rating` (TINYINT, Not Null, Range check: 1 to 10)
    *   `review_text` (TEXT, Not Null)
    *   `created_at` (DATETIME, Not Null)
    *   `updated_at` (DATETIME, Nullable)
*   **Indices:**
    *   `idx_reviews_movie` on `movie_id`
    *   `idx_reviews_user` on `user_id`

### 5. `admin`
*   **Tujuan:** Logs critical security events, block list modifications, and force deletes executed by admins.
*   **Columns:**
    *   `id` (INT, Primary Key, Auto Increment)
    *   `user_id` (INT, Foreign Key referencing `users(id)`, Set Null On Delete)
    *   `action` (VARCHAR(100), Not Null)
    *   `target` (VARCHAR(255), Not Null)
    *   `created_at` (DATETIME, Not Null)
*   **Indices:**
    *   `idx_admin_logs` on `user_id`
