import 'package:flutter/material.dart';
import '../models/banner_model.dart';
import '../repositories/banner_repository.dart';
import '../services/banner_service.dart';
import '../core/network/api_client.dart';

/// Provider handling Home page banner promotional slide listings.
class BannerProvider extends ChangeNotifier {
  final BannerRepository _bannerRepository = BannerRepository(BannerService(ApiClient()));

  List<BannerModel> _banners = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────
  List<BannerModel> get banners => _banners;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── Fetch Methods ────────────────────────────────────────

  /// Fetches active banners from the repository.
  /// Prevents double requests if already loading.
  Future<void> fetchBanners({bool force = false}) async {
    if (_isLoading) return;
    if (_banners.isNotEmpty && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _banners = await _bannerRepository.getBanners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('BannerService: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refreshes the banner list by forcing a network call.
  Future<void> refreshBanners() async {
    await fetchBanners(force: true);
  }
}
