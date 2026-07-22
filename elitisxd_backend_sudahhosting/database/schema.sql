-- ==========================================================
-- ELITISXD DATABASE SCHEMA
-- ==========================================================
-- Database:
-- Movie Recommendation Application
--
-- Movie Data:
-- Managed by TMDB API
--
-- Database Responsibility:
-- User Management
-- Authentication
-- User Interaction
-- ==========================================================


SET FOREIGN_KEY_CHECKS = 0;


-- ==========================================================
-- USERS TABLE
-- ==========================================================

CREATE TABLE IF NOT EXISTS users (

    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    name VARCHAR(100) NOT NULL,

    email VARCHAR(150) NOT NULL UNIQUE,

    password VARCHAR(255) NOT NULL,

    avatar VARCHAR(255) DEFAULT NULL,

    role ENUM('user','admin') DEFAULT 'user',

    email_verified_at TIMESTAMP NULL DEFAULT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,


    INDEX idx_users_email(email),

    INDEX idx_users_role(role)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- ==========================================================
-- SESSIONS TABLE
-- JWT Refresh Token Storage
-- ==========================================================

CREATE TABLE IF NOT EXISTS sessions (

    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,


    user_id INT UNSIGNED NOT NULL,


    refresh_token TEXT NOT NULL,


    expires_at DATETIME NOT NULL,


    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,


    CONSTRAINT fk_sessions_user

    FOREIGN KEY (user_id)

    REFERENCES users(id)

    ON DELETE CASCADE,


    INDEX idx_sessions_user(user_id)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- ==========================================================
-- FAVORITES TABLE
-- User Favorite Movies
--
-- Movie data stored:
-- Only TMDB Movie ID
-- ==========================================================

CREATE TABLE IF NOT EXISTS favorites (

    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,


    user_id INT UNSIGNED NOT NULL,


    tmdb_movie_id INT UNSIGNED NOT NULL,


    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,


    CONSTRAINT fk_favorites_user

    FOREIGN KEY(user_id)

    REFERENCES users(id)

    ON DELETE CASCADE,


    UNIQUE KEY unique_user_movie_favorite
    (
        user_id,
        tmdb_movie_id
    ),


    INDEX idx_favorite_movie(tmdb_movie_id)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- ==========================================================
-- WATCHLIST TABLE
-- Movies User Wants To Watch
-- ==========================================================

CREATE TABLE IF NOT EXISTS watchlists (

    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,


    user_id INT UNSIGNED NOT NULL,


    tmdb_movie_id INT UNSIGNED NOT NULL,


    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,


    CONSTRAINT fk_watchlists_user

    FOREIGN KEY(user_id)

    REFERENCES users(id)

    ON DELETE CASCADE,


    UNIQUE KEY unique_user_movie_watchlist
    (
        user_id,
        tmdb_movie_id
    ),


    INDEX idx_watchlist_movie(tmdb_movie_id)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- ==========================================================
-- REVIEWS TABLE
-- User Movie Review
-- ==========================================================

CREATE TABLE IF NOT EXISTS reviews (

    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,


    user_id INT UNSIGNED NOT NULL,


    tmdb_movie_id INT UNSIGNED NOT NULL,


    rating DECIMAL(2,1) NOT NULL,


    comment TEXT NOT NULL,


    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,


    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

    ON UPDATE CURRENT_TIMESTAMP,


    CONSTRAINT fk_reviews_user

    FOREIGN KEY(user_id)

    REFERENCES users(id)

    ON DELETE CASCADE,


    INDEX idx_review_movie(tmdb_movie_id),


    INDEX idx_review_user(user_id),


    CHECK(rating >= 0 AND rating <= 10)


) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- ==========================================================
-- INSERT DEFAULT ADMIN ACCOUNT
-- Password:
-- Change after installation
--
-- Password hash generated with PHP password_hash()
-- ==========================================================

INSERT INTO users
(
    name,
    email,
    password,
    role
)

VALUES
(
    'Administrator',
    'admin@elitisxd.com',

    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llw3yJ9G6ZP5wKp1Q8r3u',

    'admin'
)

ON DUPLICATE KEY UPDATE
email = email;



SET FOREIGN_KEY_CHECKS = 1;