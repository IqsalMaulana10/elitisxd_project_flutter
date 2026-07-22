import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

/// Secure local storage helper for token, cookies, and user session management.
class AppStorage {
  AppStorage._();

  static const _storage = FlutterSecureStorage();

  static const String _keyToken = 'auth_token';
  static const String _keyCookie = 'bypass_cookie';
  static const String _keyUser = 'user_data';

  // ─── Token Management ─────────────────────────────────────
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  // ─── Cookie Management ────────────────────────────────────
  static Future<void> saveCookie(String cookie) async {
    await _storage.write(key: _keyCookie, value: cookie);
  }

  static Future<String?> getCookie() async {
    return await _storage.read(key: _keyCookie);
  }

  // ─── User Session Management ──────────────────────────────
  static Future<void> saveUser(UserModel user) async {
    final userJson = jsonEncode(user.toJson());
    await _storage.write(key: _keyUser, value: userJson);
  }

  static Future<UserModel?> getUser() async {
    final userJson = await _storage.read(key: _keyUser);
    if (userJson != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(userJson);
        return UserModel.fromJson(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // ─── Clear Storage ────────────────────────────────────────
  static Future<void> clearSession() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyUser);
    // Note: We don't delete the bypass cookie so we don't have to resolve the challenge again
  }
}
