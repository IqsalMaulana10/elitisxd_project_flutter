import '../core/network/api_client.dart';

/// Service class handling network request calls to User Profile endpoints.
class ProfileService {
  final ApiClient _apiClient;

  ProfileService(this._apiClient);

  Future<dynamic> getProfile() async {
    return await _apiClient.get('/api/user/profile');
  }

  Future<dynamic> updateProfile({
    required String name,
    required String username,
  }) async {
    return await _apiClient.post(
      '/api/user/profile',
      body: {
        'name': name,
        'username': username,
      },
    );
  }

  Future<dynamic> uploadAvatar(String filePath) async {
    return await _apiClient.multipartPost(
      '/api/user/avatar',
      fileField: 'avatar',
      filePath: filePath,
    );
  }
}