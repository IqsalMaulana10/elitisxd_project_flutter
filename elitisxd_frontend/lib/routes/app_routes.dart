/// Konstanta route name untuk seluruh halaman aplikasi.
class AppRoutes {
  AppRoutes._();

  // ─── Auth ─────────────────────────────────────────────────
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // ─── User (with Bottom Nav) ───────────────────────────────
  static const String mainShell = '/main';
  static const String home = '/home';
  static const String search = '/search';
  static const String favorite = '/favorite';
  static const String watchlist = '/watchlist';
  static const String profile = '/profile';

  // ─── User (without Bottom Nav) ────────────────────────────
  static const String movieDetail = '/detail';
  static const String myReview = '/review';
  static const String editProfile = '/edit-profile';

  // ─── Admin ────────────────────────────────────────────────
  static const String adminDashboard = '/admin/dashboard';
  static const String adminUsers = '/admin/users';
  static const String adminBanners = '/admin/banners';
  static const String adminFeaturedMovies = '/admin/featured-movies';
  static const String adminReviews = '/admin/reviews';
}
