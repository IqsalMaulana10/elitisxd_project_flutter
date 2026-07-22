import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/profile_repository.dart';
import '../services/profile_service.dart';
import '../core/network/api_client.dart';
import 'auth_provider.dart';

/// Provider handling user profile logic.
class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _profileRepository = ProfileRepository(ProfileService(ApiClient()));

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<UserModel?> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _profileRepository.getProfile();
      _isLoading = false;
      notifyListeners();
      return user;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String username,
    required AuthProvider authProvider,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _profileRepository.updateProfile(name: name, username: username);
      if (user != null) {
        // Update user data sesion di AuthProvider langsung
        await authProvider.updateCurrentUser(user);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> uploadAvatar({
    required String filePath,
    required AuthProvider authProvider,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _profileRepository.uploadAvatar(filePath);
      if (user != null) {
        await authProvider.updateCurrentUser(user);
        return true;
      } else {
        _errorMessage = 'Gagal mengunggah foto profil';
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
