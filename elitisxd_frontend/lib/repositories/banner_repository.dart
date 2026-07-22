import '../models/banner_model.dart';
import '../services/banner_service.dart';

/// Repository abstracting data flow for banner promotional displays.
class BannerRepository {
  final BannerService _bannerService;

  BannerRepository(this._bannerService);

  /// Fetches the banner list from the BannerService.
  Future<List<BannerModel>> getBanners() async {
    return await _bannerService.getBanners();
  }
}
