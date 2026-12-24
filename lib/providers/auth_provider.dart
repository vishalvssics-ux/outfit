import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_outfit/models/user_model.dart';
import 'package:flutter_outfit/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  static const String _tokenKey = 'looma_auth_token';
  static const String _userKey = 'looma_auth_user';

  String? _token;
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  String? get token => _token;
  UserModel? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void updateLocalUser(UserModel updatedUser) {
    _user = updatedUser;
    _persistSession();
    notifyListeners();
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString(_tokenKey, _token!);
    }
    if (_user != null) {
      await prefs.setString(_userKey, jsonEncode(_user!.toJson()));
    }
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    final savedUserJson = prefs.getString(_userKey);

    if (savedToken == null || savedToken.isEmpty) {
      return false;
    }

    _token = savedToken;
    ApiService.setToken(savedToken);

    if (savedUserJson != null) {
      try {
        _user = UserModel.fromJson(
          jsonDecode(savedUserJson) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    bool agreeToTerms = true,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/auth/register',
        requiresAuth: false,
        body: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'password': password,
          'agreeToTerms': agreeToTerms,
        },
      );

      final data = res['data'] as Map<String, dynamic>? ?? {};
      _token = data['token']?.toString();
      if (data['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }

      ApiService.setToken(_token);
      await _persistSession();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/auth/login',
        requiresAuth: false,
        body: {
          'email': email.trim(),
          'password': password,
        },
      );

      final data = res['data'] as Map<String, dynamic>? ?? {};
      _token = data['token']?.toString();
      if (data['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }

      ApiService.setToken(_token);
      await _persistSession();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> socialLogin({
    required String provider,
    required String email,
    required String fullName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/auth/social',
        requiresAuth: false,
        body: {
          'provider': provider,
          'email': email.trim(),
          'fullName': fullName.trim(),
        },
      );

      final data = res['data'] as Map<String, dynamic>? ?? {};
      _token = data['token']?.toString();
      if (data['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }

      ApiService.setToken(_token);
      await _persistSession();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/auth/forgot-password',
        requiresAuth: false,
        body: {'email': email.trim()},
      );

      _isLoading = false;
      notifyListeners();
      return res['data'] as Map<String, dynamic>? ?? {};
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> resendOtp(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/auth/resend-otp',
        requiresAuth: false,
        body: {'email': email.trim()},
      );

      _isLoading = false;
      notifyListeners();
      return res['data'] as Map<String, dynamic>? ?? {};
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<String?> verifyOtp({
    required String email,
    required String code,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/auth/verify-otp',
        requiresAuth: false,
        body: {
          'email': email.trim(),
          'code': code.trim(),
        },
      );

      final data = res['data'] as Map<String, dynamic>? ?? {};
      _isLoading = false;
      notifyListeners();
      return data['resetToken']?.toString();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.post(
        '/auth/reset-password',
        requiresAuth: false,
        body: {
          'email': email.trim(),
          'resetToken': resetToken,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    String? currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.put(
        '/users/change-password',
        body: {
          if (currentPassword != null && currentPassword.isNotEmpty)
            'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) {
        await ApiService.post('/auth/logout');
      }
    } catch (_) {}

    _token = null;
    _user = null;
    _errorMessage = null;
    ApiService.setToken(null);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);

    notifyListeners();
  }
}
