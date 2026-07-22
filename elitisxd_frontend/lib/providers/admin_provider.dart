import 'package:flutter/material.dart';
import '../models/banner_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../repositories/admin_repository.dart';
import '../services/admin_service.dart';
import '../core/network/api_client.dart';

/// Provider handling Admin dashboard stats and lists logic.
class AdminProvider extends ChangeNotifier {
  final AdminRepository _adminRepository = AdminRepository(AdminService(ApiClient()));

  Map<String, dynamic> _stats = {
    'users_count': 0,
    'reviews_count': 0,
    'banners_count': 0,
    'movies_count': 0,
  };
  List<UserModel> _users = [];
  List<BannerModel> _banners = [];
  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────
  Map<String, dynamic> get stats => _stats;
  List<UserModel> get users => _users;
  List<BannerModel> get banners => _banners;
  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── Fetch Methods ────────────────────────────────────────

  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _stats = await _adminRepository.getDashboardStats();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _adminRepository.getUsers();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBanners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _banners = await _adminRepository.getBanners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReviews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reviews = await _adminRepository.getReviews();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Admin Operations ─────────────────────────────────────

  Future<bool> deleteUser(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _adminRepository.deleteUser(userId);
      if (success) {
        _users.removeWhere((u) => u.id == userId);
        // Refresh stats
        await fetchDashboardStats();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> addBanner({
    required String title,
    required String imageUrl,
    String? redirectUrl,
    required bool isActive,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _adminRepository.addBanner(
        title: title,
        imageUrl: imageUrl,
        redirectUrl: redirectUrl,
        isActive: isActive,
      );
      if (success) {
        await fetchBanners();
        await fetchDashboardStats();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteBanner(int bannerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _adminRepository.deleteBanner(bannerId);
      if (success) {
        _banners.removeWhere((b) => b.id == bannerId);
        await fetchDashboardStats();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteReview(int reviewId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _adminRepository.deleteReview(reviewId);
      if (success) {
        _reviews.removeWhere((r) => r.id == reviewId);
        await fetchDashboardStats();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}
