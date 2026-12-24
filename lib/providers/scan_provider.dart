import 'package:flutter/foundation.dart';
import 'package:flutter_outfit/models/outfit_model.dart';
import 'package:flutter_outfit/models/scan_model.dart';
import 'package:flutter_outfit/services/api_service.dart';

class ScanProvider extends ChangeNotifier {
  int _selectedMode = 0; // 0 = Full Outfit, 1 = Single Item
  bool _flashOn = false;
  OutfitScanModel? _currentScan;
  List<OutfitScanModel> _scanHistory = [];
  List<OutfitModel> _generatedPairings = [];
  bool _isScanning = false;
  bool _isGeneratingPairings = false;
  bool _isSavingToCloset = false;
  String? _errorMessage;

  int get selectedMode => _selectedMode;
  String get modeApiValue => _selectedMode == 0 ? 'full_outfit' : 'single_item';
  bool get flashOn => _flashOn;
  OutfitScanModel? get currentScan => _currentScan;
  List<OutfitScanModel> get scanHistory => _scanHistory;
  List<OutfitModel> get generatedPairings => _generatedPairings;
  bool get isScanning => _isScanning;
  bool get isGeneratingPairings => _isGeneratingPairings;
  bool get isSavingToCloset => _isSavingToCloset;
  String? get errorMessage => _errorMessage;

  void setMode(int index) {
    _selectedMode = index;
    notifyListeners();
  }

  void toggleFlash() {
    _flashOn = !_flashOn;
    notifyListeners();
  }

  void selectScan(OutfitScanModel scan) {
    _currentScan = scan;
    _generatedPairings = scan.generatedOutfits;
    notifyListeners();
  }

  void reset() {
    _currentScan = null;
    _scanHistory = [];
    _generatedPairings = [];
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> performScan() async {
    _isScanning = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/scans',
        body: {
          'mode': modeApiValue,
          'flashUsed': _flashOn,
        },
      );
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['scan'] is Map<String, dynamic>) {
        final scan =
            OutfitScanModel.fromJson(data['scan'] as Map<String, dynamic>);
        _currentScan = scan;
        _scanHistory.insert(0, scan);
      }

      _isScanning = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isScanning = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchScanHistory() async {
    _errorMessage = null;
    try {
      final res = await ApiService.get('/scans');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      final list = data['scans'] as List<dynamic>? ?? [];
      _scanHistory = list
          .whereType<Map<String, dynamic>>()
          .map(OutfitScanModel.fromJson)
          .toList();
      if (_currentScan == null && _scanHistory.isNotEmpty) {
        _currentScan = _scanHistory.first;
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<String?> saveCurrentScanToCloset() async {
    if (_currentScan == null) return null;
    _isSavingToCloset = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        '/scans/${_currentScan!.id}/save-to-closet',
      );
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['scan'] is Map<String, dynamic>) {
        _currentScan =
            OutfitScanModel.fromJson(data['scan'] as Map<String, dynamic>);
      }
      _isSavingToCloset = false;
      notifyListeners();
      return res['message']?.toString() ?? 'Saved detected pieces to closet.';
    } catch (e) {
      _errorMessage = e.toString();
      _isSavingToCloset = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> generatePairings() async {
    if (_currentScan == null) {
      final scanned = await performScan();
      if (!scanned || _currentScan == null) return false;
    }

    _isGeneratingPairings = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post('/scans/${_currentScan!.id}/pairings');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      final list = data['pairings'] as List<dynamic>? ?? [];
      _generatedPairings = list
          .whereType<Map<String, dynamic>>()
          .map(OutfitModel.fromJson)
          .toList();
      _isGeneratingPairings = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isGeneratingPairings = false;
      notifyListeners();
      return false;
    }
  }
}
