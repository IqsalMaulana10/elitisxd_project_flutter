import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/storage.dart';

/// Repository abstracting data flow for authentication operations.
class AuthRepository {
  final AuthService _authService;

  AuthRepository(this._authService);

  Future<UserModel?> login(String email, String password) async {
    final response = await _authService.login(email, password);
    if (response != null && response['success'] == true) {
      final data = response['data'];
      final token = data['token'];
      final userMap = data['user'];
      
      final user = UserModel.fromJson(userMap);
      
      // Save session securely
      await AppStorage.saveToken(token);
      await AppStorage.saveUser(user);
      
      return user;
    }
    return null;
  }

  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _authService.register(
      name: name,
      username: username,
      email: email,
      password: password,
    );
    return response != null && response['success'] == true;
  }
}
