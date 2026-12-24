import 'package:flutter/foundation.dart';
import 'package:flutter_outfit/models/outfit_model.dart';
import 'package:flutter_outfit/services/api_service.dart';

class HomeProvider extends ChangeNotifier {
  HomeDashboardModel? _dashboard;
  List<PairingModel> _allPairings = [];
  bool _isLoading = false;
  String? _errorMessage;

  HomeDashboardModel? get dashboard => _dashboard;
  List<PairingModel> get allPairings => _allPairings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void reset() {
    _dashboard = null;
    _allPairings = [];
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchHomeDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get('/home');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      _dashboard = HomeDashboardModel.fromJson(data);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool?> toggleSaveTodaysPick() async {
    final pick = _dashboard?.todaysPick;
    if (pick == null) return null;

    final nextSaved = !pick.isSaved;
    _dashboard = HomeDashboardModel(
      greeting: _dashboard!.greeting,
      weather: _dashboard!.weather,
      todaysPick: pick.copyWith(isSaved: nextSaved),
      closetPairings: _dashboard!.closetPairings,
      wardrobeSnapshot: _dashboard!.wardrobeSnapshot,
    );
    notifyListeners();

    try {
      final res = await ApiService.patch('/outfits/${pick.id}/save');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['outfit'] is Map<String, dynamic>) {
        final updated =
            OutfitModel.fromJson(data['outfit'] as Map<String, dynamic>);
        _dashboard = HomeDashboardModel(
          greeting: _dashboard!.greeting,
          weather: _dashboard!.weather,
          todaysPick: updated,
          closetPairings: _dashboard!.closetPairings,
          wardrobeSnapshot: _dashboard!.wardrobeSnapshot,
        );
        notifyListeners();
        return updated.isSaved;
      }
      return nextSaved;
    } catch (e) {
      _dashboard = HomeDashboardModel(
        greeting: _dashboard!.greeting,
        weather: _dashboard!.weather,
        todaysPick: pick,
        closetPairings: _dashboard!.closetPairings,
        wardrobeSnapshot: _dashboard!.wardrobeSnapshot,
      );
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchAllPairings() async {
    try {
      final res = await ApiService.get('/home/pairings');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      final list = data['pairings'] as List<dynamic>? ?? [];
      _allPairings = list
          .whereType<Map<String, dynamic>>()
          .map(PairingModel.fromJson)
          .toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
