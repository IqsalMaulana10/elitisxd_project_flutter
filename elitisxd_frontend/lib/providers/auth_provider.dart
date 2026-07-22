import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';
import '../core/network/api_client.dart';
import '../utils/storage.dart';

/// Provider untuk autentikasi — login, register, dan logout.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository(AuthService(ApiClient()));

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _rememberMe = false;

  // ─── Getters ──────────────────────────────────────────────
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get rememberMe => _rememberMe;

  // ─── Setters ──────────────────────────────────────────────
  set rememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  // ─── Session Initialization ───────────────────────────────
  Future<bool> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    final user = await AppStorage.getUser();
    final token = await AppStorage.getToken();

    if (user != null && token != null) {
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ─── Login ────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.login(email, password);

      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Email atau password salah';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Register ─────────────────────────────────────────────
  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authRepository.register(
        name: name,
        username: username,
        email: email,
        password: password,
      );

      if (success) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Pendaftaran gagal. Silakan periksa data Anda.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Logout ───────────────────────────────────────────────
  Future<void> logout() async {
    await AppStorage.clearSession();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> updateCurrentUser(UserModel user) async {
    _currentUser = user;
    await AppStorage.saveUser(user);
    notifyListeners();
  }

  // ─── Clear Error ──────────────────────────────────────────
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
