import '../core/network/api_client.dart';

/// Service class handling network request calls to Admin endpoints.
class AdminService {
  final ApiClient _apiClient;

  AdminService(this._apiClient);

  Future<dynamic> getDashboardStats() async {
    return await _apiClient.get('/api/admin/dashboard');
  }

  Future<dynamic> getUsers() async {
    return await _apiClient.get('/api/admin/users');
  }

  Future<dynamic> deleteUser(int userId) async {
    return await _apiClient.post('/api/admin/users/delete', body: {
      'user_id': userId,
    });
  }

  Future<dynamic> getBanners() async {
    return await _apiClient.get('/api/admin/banners');
  }

  Future<dynamic> addBanner({
    required String title,
    required String imageUrl,
    String? redirectUrl,
    required bool isActive,
  }) async {
    return await _apiClient.post('/api/admin/banners', body: {
      'title': title,
      'image_url': imageUrl,
      'redirect_url': redirectUrl,
      'is_active': isActive ? 1 : 0,
    });
  }

  Future<dynamic> deleteBanner(int bannerId) async {
    return await _apiClient.post('/api/admin/banners/delete', body: {
      'banner_id': bannerId,
    });
  }

  Future<dynamic> getReviews() async {
    return await _apiClient.get('/api/admin/reviews');
  }

  Future<dynamic> deleteReview(int reviewId) async {
    return await _apiClient.post('/api/admin/reviews/delete', body: {
      'review_id': reviewId,
    });
  }
}
