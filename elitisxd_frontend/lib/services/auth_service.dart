import '../core/network/api_client.dart';

/// Service class handling network request calls to Authentication endpoints.
class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<dynamic> login(String email, String password) async {
    return await _apiClient.post(
      '/api/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );
  }

  Future<dynamic> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    return await _apiClient.post(
      '/api/auth/register',
      body: {
        'name': name,
        'username': username,
        'email': email,
        'password': password,
      },
    );
  }
}