<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Front Controller (api/index.php)
 * ==========================================================
 */
// Load Favorite
require_once __DIR__ . '/../models/FavoriteModel.php';
require_once __DIR__ . '/../services/FavoriteService.php';
// Load Watchlist
require_once __DIR__ . '/../models/WatchlistModel.php';
require_once __DIR__ . '/../services/WatchlistService.php';
// Load Configurations
require_once __DIR__ . '/../config/constants.php';
require_once __DIR__ . '/../config/tmdb.php';

// Load Core Components
require_once __DIR__ . '/../core/Router.php';
require_once __DIR__ . '/../middleware/AuthMiddleware.php';

// Load Services
require_once __DIR__ . '/../services/TMDBService.php';
require_once __DIR__ . '/../services/MovieService.php';
require_once __DIR__ . '/../services/ReviewService.php';

// Load Controllers
require_once __DIR__ . '/../controllers/MovieController.php';
require_once __DIR__ . '/../controllers/AuthController.php';
require_once __DIR__ . '/../controllers/FavoriteController.php';
require_once __DIR__ . '/../controllers/WatchlistController.php';
require_once __DIR__ . '/../controllers/ReviewController.php';
require_once __DIR__ . '/../controllers/ProfileController.php';
require_once __DIR__ . '/../controllers/BannerController.php';
require_once __DIR__ . '/../controllers/ApiController.php';


// Initialize Services
$tmdbService = new TMDBService();
$movieService = new MovieService($tmdbService);
$favoriteService = new FavoriteService(
    $tmdbService
);

$watchlistService = new WatchlistService(
    $tmdbService
);
$reviewService = new ReviewService();
// Dependency Injection Container
$container = [
    MovieController::class    => fn() => new MovieController($movieService),
    AuthController::class     => fn() => new AuthController(),
    FavoriteController::class => fn() => new FavoriteController($favoriteService),
    WatchlistController::class => fn() => new WatchlistController($watchlistService),
    ReviewController::class => fn() => new ReviewController($reviewService),
    ProfileController::class => fn() => new ProfileController(),
    BannerController::class => fn() => new BannerController(),
    ApiController::class => fn() => new ApiController(),
];

// Initialize Router
$router = new Router($container);

/*
|--------------------------------------------------------------------------
| API Routes Registration
|--------------------------------------------------------------------------
*/

// Movie Routes
$router->get('/movie/home', [MovieController::class, 'home']);
$router->get('/movie/featured', [MovieController::class, 'featured']);
$router->get('/movie/popular', [MovieController::class, 'popular']);
$router->get('/movie/trending', [MovieController::class, 'trending']);
$router->get('/movie/now-playing', [MovieController::class, 'nowPlaying']);
$router->get('/movie/upcoming', [MovieController::class, 'upcoming']);
$router->get('/movie/top-rated', [MovieController::class, 'topRated']);
$router->get('/movie/discover', [MovieController::class, 'discover']);
$router->get('/movie/detail', [MovieController::class, 'detail']);
$router->get('/movie/search', [MovieController::class, 'search']);
$router->get('/movie/genres', [MovieController::class, 'genres']);


// Auth Routes

$router->post(
    '/auth/register',
    [AuthController::class, 'register']
);


$router->post(
    '/auth/login',
    [AuthController::class, 'login']
);


$router->get(
    '/auth/profile',
    [AuthController::class, 'profile']
);

// Favorite Routes
$router->group(
    '/favorite',
    function (Router $r) {

        $r->post(
            '/add',
            [FavoriteController::class, 'add']
        );


        $r->delete(
            '/remove',
            [FavoriteController::class, 'remove']
        );

        $r->get(
            '/list',
            [FavoriteController::class, 'index']
        );

    },
    [
        AuthMiddleware::class
    ]
);


// Watchlist Routes
$router->group(
    '/watchlist',
    function (Router $r) {

        $r->post(
            '/add',
            [WatchlistController::class, 'add']
        );

        $r->delete(
            '/remove',
            [WatchlistController::class, 'remove']
        );

        $r->get(
            '/list',
            [WatchlistController::class, 'list']
        );

    },
    [
        AuthMiddleware::class
    ]
);

// Review Routes
$router->group(
    '/review',
    function (Router $r) {

        $r->post(
            '/add',
            [ReviewController::class, 'add']
        );

        $r->get(
            '/list',
            [ReviewController::class, 'list']
        );

        $r->put(
            '/update',
            [ReviewController::class, 'update']
        );

        $r->delete(
            '/remove',
            [ReviewController::class, 'delete']
        );

    },
    [
        AuthMiddleware::class
    ]
);

// Profile Routes
$router->group(
    '/user',
    function (Router $r) {

        $r->get(
            '/profile',
            [ProfileController::class, 'show']
        );

        $r->post(
            '/profile',
            [ProfileController::class, 'update']
        );

        $r->post(
            '/avatar',
            [ProfileController::class, 'updateAvatar']
        );

    },
    [
        AuthMiddleware::class
    ]
);


// Banner Routes
$router->get(
    '/banner/list',
    [BannerController::class, 'list']
);


$router->get(
    '/',
    [ApiController::class, 'index']
);

// Execute Routing
$router->run();
