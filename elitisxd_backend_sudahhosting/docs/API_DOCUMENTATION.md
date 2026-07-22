# ELITISXD Backend API Documentation

Base URL:

```
http://localhost/elitis_bckend/api
```

Authentication:

API menggunakan JWT Bearer Token.

Header:

```
Authorization: Bearer {token}
Content-Type: application/json
```

---

# 1. Authentication

## Register User

### Endpoint

```
POST /auth/register
```

### Request Body

```json
{
    "name": "Iqsal Test",
    "email": "iqsal@test.com",
    "password": "password123"
}
```

### Response

```json
{
    "success": true,
    "message": "Register successful",
    "data": {
        "user_id": 3
    }
}
```

---

## Login User

### Endpoint

```
POST /auth/login
```

### Request Body

```json
{
    "email": "iqsal@test.com",
    "password": "password123"
}
```

### Response

```json
{
    "success": true,
    "message": "Login successful",
    "data": {
        "token": "jwt_token",
        "user": {
            "id":3,
            "name":"Iqsal Test",
            "email":"iqsal@test.com"
        }
    }
}
```

---

# 2. Movie Module

## Popular Movies

### Endpoint

```
GET /movie/popular
```

### Response

```json
{
    "success":true,
    "data":{
        "page":1,
        "results":[
            {
                "id":550,
                "title":"Fight Club",
                "poster_url":"https://image.tmdb.org/...",
                "backdrop_url":"https://image.tmdb.org/...",
                "rating":8.4,
                "release_date":"1999-10-15",
                "overview":"..."
            }
        ]
    }
}
```

---

## Trending Movies

```
GET /movie/trending
```

Response format sama seperti popular.

---

## Now Playing Movies

```
GET /movie/now-playing
```

---

## Upcoming Movies

```
GET /movie/upcoming
```

---

## Top Rated Movies

```
GET /movie/top-rated
```

---

## Search Movie

### Endpoint

```
GET /movie/search?query=fight
```

### Parameter

| Parameter | Type |
|-|-|
| query | string |
| page | integer |

---

## Discover Movie

### Endpoint

```
GET /movie/discover
```

Digunakan untuk filter:

- genre
- rating
- tahun
- sorting

---

## Movie Detail

### Endpoint

```
GET /movie/detail?id=550
```

### Response

```json
{
    "success":true,
    "data":{
        "id":550,
        "title":"Fight Club",
        "poster_url":"...",
        "backdrop_url":"...",
        "rating":8.4,
        "release_date":"1999-10-15",
        "overview":"...",
        "genres":[
            "Drama"
        ],
        "cast":[
            {
                "name":"Brad Pitt",
                "character":"Tyler Durden"
            }
        ],
        "trailer_url":"https://youtube.com/..."
    }
}
```

---

# 3. Favorite Module

Semua endpoint favorite membutuhkan JWT.

---

## Add Favorite

### Endpoint

```
POST /favorite/add
```

### Body

```json
{
    "movie_id":550
}
```

### Response

```json
{
    "success":true,
    "message":"Movie added to favorites",
    "data":{
        "movie":{
            "id":550,
            "title":"Fight Club",
            "poster_url":"..."
        }
    }
}
```

---

## Get Favorite List

```
GET /favorite/list
```

### Response

```json
{
    "success":true,
    "data":[
        {
            "id":1,
            "movie":{
                "id":550,
                "title":"Fight Club",
                "poster_url":"..."
            }
        }
    ]
}
```

---

## Delete Favorite

```
DELETE /favorite/delete
```

Body:

```json
{
    "movie_id":550
}
```

---

# 4. Watchlist Module

---

## Add Watchlist

```
POST /watchlist/add
```

Body:

```json
{
    "movie_id":550
}
```

---

## Get Watchlist

```
GET /watchlist/list
```

Response:

```json
{
    "success":true,
    "data":[
        {
            "movie":{
                "id":550,
                "title":"Fight Club",
                "poster_url":"..."
            }
        }
    ]
}
```

---

## Delete Watchlist

```
DELETE /watchlist/delete
```

Body:

```json
{
    "movie_id":550
}
```

---

# 5. Review Module

---

## Add Review

### Endpoint

```
POST /review/add
```

Body:

```json
{
    "movie_id":550,
    "rating":5,
    "comment":"Film klasik yang sangat bagus"
}
```

---

## Get Movie Reviews

### Endpoint

```
GET /review/list?movie_id=550
```

Response:

```json
{
    "success":true,
    "data":[
        {
            "id":1,
            "user":{
                "id":3,
                "name":"Iqsal Test"
            },
            "movie_id":550,
            "rating":5,
            "comment":"Film klasik yang sangat bagus",
            "created_at":"2026-07-12"
        }
    ]
}
```

---

## Delete Review

```
DELETE /review/delete
```

Body:

```json
{
    "review_id":1
}
```

---

# Error Response Format

Semua error menggunakan format:

```json
{
    "success":false,
    "message":"Error message",
    "errors":null
}
```

---

# Status Code

| Code | Description |
|-|-|
|200|Success|
|201|Created|
|400|Bad Request|
|401|Unauthorized|
|404|Not Found|
|500|Server Error|

---

# Version

Current API Version:

```
v1.0.0
```

Project:

```
ELITISXD
Movie Rating & Review Platform
```