import 'package:flutter/foundation.dart';
import 'package:flutter_outfit/models/user_model.dart';
import 'package:flutter_outfit/services/api_service.dart';

class ProfileProvider extends ChangeNotifier {
  UserModel? _user;
  ProfileStats _stats = const ProfileStats();
  List<String> _availableStyleTags = const [
    'Minimal',
    'Earth Tones',
    'Smart Casual',
    'Capsule',
  ];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  UserModel? get user => _user;
  ProfileStats get stats => _stats;
  List<String> get availableStyleTags => _availableStyleTags;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  void reset() {
    _user = null;
    _stats = const ProfileStats();
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get('/users/profile');
      final data = res['data'] as Map<String, dynamic>? ?? {};

      if (data['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }
      if (data['stats'] is Map<String, dynamic>) {
        _stats = ProfileStats.fromJson(data['stats'] as Map<String, dynamic>);
      }
      if (data['availableStyleTags'] is List<dynamic>) {
        final tags = (data['availableStyleTags'] as List<dynamic>)
            .map((e) => e.toString())
            .toList();
        if (tags.isNotEmpty) {
          _availableStyleTags = tags;
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String username,
    required String email,
    required String bio,
    required List<String> styleTags,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.put(
        '/users/profile',
        body: {
          'fullName': fullName.trim(),
          'username': username.trim(),
          'email': email.trim(),
          'bio': bio.trim(),
          'styleTags': styleTags,
        },
      );

      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleDailyOutfitAlerts() async {
    final current = _user?.dailyOutfitAlerts ?? true;
    final nextValue = !current;

    if (_user != null) {
      _user = _user!.copyWith(dailyOutfitAlerts: nextValue);
      notifyListeners();
    }

    try {
      final res = await ApiService.patch(
        '/users/preferences',
        body: {'dailyOutfitAlerts': nextValue},
      );
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        notifyListeners();
      }
      return true;
    } catch (e) {
      if (_user != null) {
        _user = _user!.copyWith(dailyOutfitAlerts: current);
      }
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
