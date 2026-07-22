import '../core/network/api_client.dart';
import '../core/exceptions/app_exception.dart';
import '../models/banner_model.dart';

/// Service class handling network request calls to Banner endpoints.
class BannerService {
  final ApiClient _apiClient;

  BannerService(this._apiClient);

  /// Fetches the list of active banners from the backend.
  /// Handles HTTP status, JSON decoding validation, and formats lists.
  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _apiClient.get('/api/banner/list');

      if (response == null) {
        throw AppException('Respon server kosong', 'BannerService: ');
      }

      if (response is String) {
        throw AppException('Format respon tidak valid (bukan JSON)', 'BannerService: ');
      }

      if (response is! Map<String, dynamic>) {
        throw AppException('Format respon tidak valid', 'BannerService: ');
      }

      if (response['success'] != true) {
        final msg = response['message']?.toString() ?? 'Gagal mengambil data banner';
        throw AppException(msg, 'BannerService: ');
      }

      final data = response['data'];
      if (data == null) {
        return [];
      }

      if (data is! List) {
        throw AppException('Format data banner tidak berupa array list', 'BannerService: ');
      }

      return data
          .map((json) => BannerModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException('Kesalahan koneksi saat mengambil data banner: $e', 'BannerService: ');
    }
  }
}
