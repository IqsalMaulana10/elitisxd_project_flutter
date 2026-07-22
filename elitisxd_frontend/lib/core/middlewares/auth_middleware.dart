/// Middleware to handle route guarding and token validation.
class AuthMiddleware {
  // TODO: Implement checks (e.g., if token is expired, redirect to login; check user role status)
  static bool isAuthenticated() {
    return false;
  }

  static String? checkRole(String? role) {
    if (role == 'admin') {
      return '/admin-dashboard';
    }
    return '/home';
  }
}
