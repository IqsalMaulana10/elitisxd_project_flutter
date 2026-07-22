import '../models/user_model.dart';
import '../services/profile_service.dart';
import '../utils/storage.dart';

/// Repository abstracting data flow for user profiles.
class ProfileRepository {
  final ProfileService _profileService;

  ProfileRepository(this._profileService);

  Future<UserModel?> getProfile() async {
    try {
      final response = await _profileService.getProfile();
      if (response != null && response['success'] == true) {
        final userMap = response['data']['user'] ?? response['data'];
        final user = UserModel.fromJson(userMap);
        await AppStorage.saveUser(user);
        return user;
      }
    } catch (e) {
      print('ProfileRepository: Error fetching profile: $e');
    }
    return null;
  }

  Future<UserModel?> updateProfile({
    required String name,
    required String username,
  }) async {
    try {
      final response = await _profileService.updateProfile(name: name, username: username);
      if (response != null && response['success'] == true) {
        final userMap = response['data']['user'] ?? response['data'];
        final user = UserModel.fromJson(userMap);
        await AppStorage.saveUser(user);
        return user;
      }
    } catch (e) {
      print('ProfileRepository: Error updating profile: $e');
    }
    return null;
  }

  Future<UserModel?> uploadAvatar(String filePath) async {
    try {
      final response = await _profileService.uploadAvatar(filePath);
      if (response != null && response['success'] == true) {
        final userMap = response['data']['user'] ?? response['data'];
        final user = UserModel.fromJson(userMap);
        await AppStorage.saveUser(user);
        return user;
      }
    } catch (e) {
      print('ProfileRepository: Error uploading avatar: $e');
    }
    return null;
  }
}
