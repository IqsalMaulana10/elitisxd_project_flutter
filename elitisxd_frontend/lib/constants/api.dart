/// Endpoint constants for local PHP REST API and TMDB API.
class ApiEndpoints {
  // Auth endpoints
  static const String login = '/auth/login.php';
  static const String register = '/auth/register.php';

  // User endpoints
  static const String profile = '/user/profile.php';
  static const String editProfile = '/user/edit_profile.php';
  static const String favorite = '/user/favorite.php';
  static const String watchlist = '/user/watchlist.php';
  static const String review = '/user/review.php';

  // Admin endpoints
  static const String adminDashboard = '/admin/dashboard.php';
  static const String adminUsers = '/admin/users.php';
  static const String adminBanners = '/admin/banners.php';
  static const String adminFeaturedMovies = '/admin/featured_movies.php';
  static const String adminReviews = '/admin/reviews.php';
}
