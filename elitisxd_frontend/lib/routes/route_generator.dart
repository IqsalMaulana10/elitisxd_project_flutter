import 'package:flutter/material.dart';
import 'app_routes.dart';
import 'page_transitions.dart';
import '../models/movie_model.dart';
// ─── Auth Screens ────────────────────────────────────────────
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';

import '../screens/main/main_shell.dart';

// ─── User Screens ────────────────────────────────────────────
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/detail/movie_detail_screen.dart';
import '../screens/favorite/favorite_screen.dart';
import '../screens/watchlist/watchlist_screen.dart';
import '../screens/review/my_review_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';

// ─── Admin Screens ───────────────────────────────────────────
import '../screens/admin/dashboard/admin_dashboard_screen.dart';
import '../screens/admin/users/manage_users_screen.dart';
import '../screens/admin/banners/manage_banners_screen.dart';
import '../screens/admin/featured_movies/manage_featured_movies_screen.dart';
import '../screens/admin/reviews/manage_reviews_screen.dart';

/// Generates routes with custom page transitions.
class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ─── Auth ───────────────────────────────────────────────
      case AppRoutes.splash:
        return FadePageRoute(page: const SplashScreen());
      case AppRoutes.login:
        return FadePageRoute(page: const LoginScreen());
      case AppRoutes.register:
        return SlidePageRoute(page: const RegisterScreen());

      // ─── User (main screens — dibungkus Bottom Nav) ──────────
      case AppRoutes.mainShell:
        final int index = settings.arguments as int? ?? 0;
        return FadePageRoute(page: MainShell(initialIndex: index));
      case AppRoutes.home:
        return FadePageRoute(page: const MainShell(initialIndex: 0));
      case AppRoutes.search:
        return FadePageRoute(page: const MainShell(initialIndex: 1));
      case AppRoutes.favorite:
        return FadePageRoute(page: const MainShell(initialIndex: 2));
      case AppRoutes.watchlist:
        return FadePageRoute(page: const MainShell(initialIndex: 3));
      case AppRoutes.profile:
        return FadePageRoute(page: const MainShell(initialIndex: 4));

      // ─── User (detail screens) ─────────────────────────────
      case AppRoutes.movieDetail:
        final movie = settings.arguments as MovieModel;
        return SlidePageRoute(page: MovieDetailScreen(movie: movie));
      case AppRoutes.myReview:
        return SlidePageRoute(page: const MyReviewScreen());
      case AppRoutes.editProfile:
        return SlidePageRoute(page: const EditProfileScreen());

      // ─── Admin ─────────────────────────────────────────────
      case AppRoutes.adminDashboard:
        return FadePageRoute(page: const AdminDashboardScreen());
      case AppRoutes.adminUsers:
        return SlidePageRoute(page: const ManageUsersScreen());
      case AppRoutes.adminBanners:
        return SlidePageRoute(page: const ManageBannersScreen());
      case AppRoutes.adminFeaturedMovies:
        return SlidePageRoute(page: const ManageFeaturedMoviesScreen());
      case AppRoutes.adminReviews:
        return SlidePageRoute(page: const ManageReviewsScreen());

      // ─── Error ─────────────────────────────────────────────
      default:
        return _errorRoute(settings.name);
    }
  }

  static Route<dynamic> _errorRoute(String? routeName) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text(
            'Route "$routeName" tidak ditemukan.',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
