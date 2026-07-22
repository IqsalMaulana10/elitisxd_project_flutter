import '../models/banner_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../services/admin_service.dart';

/// Repository abstracting data flow for admin operations.
class AdminRepository {
  final AdminService _adminService;

  AdminRepository(this._adminService);

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _adminService.getDashboardStats();
      if (response != null && response['success'] == true) {
        return response['data'] ?? {};
      }
    } catch (e) {
      print('AdminRepository: Error fetching stats: $e');
    }
    return {};
  }

  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _adminService.getUsers();
      if (response != null && response['success'] == true) {
        final List<dynamic> list = response['data'] ?? [];
        return list.map((json) => UserModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('AdminRepository: Error fetching users: $e');
    }
    return [];
  }

  Future<bool> deleteUser(int userId) async {
    try {
      final response = await _adminService.deleteUser(userId);
      return response != null && response['success'] == true;
    } catch (e) {
      print('AdminRepository: Error deleting user: $e');
      return false;
    }
  }

  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _adminService.getBanners();
      if (response != null && response['success'] == true) {
        final List<dynamic> list = response['data'] ?? [];
        return list.map((json) => BannerModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('AdminRepository: Error fetching banners: $e');
    }
    return [];
  }

  Future<bool> addBanner({
    required String title,
    required String imageUrl,
    String? redirectUrl,
    required bool isActive,
  }) async {
    try {
      final response = await _adminService.addBanner(
        title: title,
        imageUrl: imageUrl,
        redirectUrl: redirectUrl,
        isActive: isActive,
      );
      return response != null && response['success'] == true;
    } catch (e) {
      print('AdminRepository: Error adding banner: $e');
      return false;
    }
  }

  Future<bool> deleteBanner(int bannerId) async {
    try {
      final response = await _adminService.deleteBanner(bannerId);
      return response != null && response['success'] == true;
    } catch (e) {
      print('AdminRepository: Error deleting banner: $e');
      return false;
    }
  }

  Future<List<ReviewModel>> getReviews() async {
    try {
      final response = await _adminService.getReviews();
      if (response != null && response['success'] == true) {
        final List<dynamic> list = response['data'] ?? [];
        return list.map((json) => ReviewModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('AdminRepository: Error fetching reviews: $e');
    }
    return [];
  }

  Future<bool> deleteReview(int reviewId) async {
    try {
      final response = await _adminService.deleteReview(reviewId);
      return response != null && response['success'] == true;
    } catch (e) {
      print('AdminRepository: Error deleting review: $e');
      return false;
    }
  }
}
