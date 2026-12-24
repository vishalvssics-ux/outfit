import 'package:flutter/foundation.dart';
import 'package:flutter_outfit/models/clothing_model.dart';
import 'package:flutter_outfit/services/api_service.dart';

class ClosetProvider extends ChangeNotifier {
  static const List<String> categories = [
    'All',
    'Tops',
    'Bottoms',
    'Dresses',
    'Footwear',
    'Outerwear',
  ];

  List<ClothingModel> _clothes = [];
  String _selectedCategory = 'All';
  String _searchText = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<ClothingModel> get clothes => _clothes;
  String get selectedCategory => _selectedCategory;
  String get searchText => _searchText;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ClothingModel> get filteredClothes {
    return _clothes.where((item) {
      final categoryMatch =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final query = _searchText.toLowerCase();
      final searchMatch = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.color.toLowerCase().contains(query);
      return categoryMatch && searchMatch;
    }).toList();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchText(String value) {
    _searchText = value;
    notifyListeners();
  }

  void reset() {
    _clothes = [];
    _selectedCategory = 'All';
    _searchText = '';
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchClothes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get('/closet');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      final list = data['items'] as List<dynamic>? ?? [];
      _clothes = list
          .whereType<Map<String, dynamic>>()
          .map(ClothingModel.fromJson)
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addClothing({
    required String name,
    required String category,
    required String color,
    String? imageFilePath,
    String? imageUrl,
  }) async {
    _errorMessage = null;
    try {
      final Map<String, dynamic> res;
      if (imageFilePath != null && imageFilePath.isNotEmpty) {
        res = await ApiService.sendMultipart(
          'POST',
          '/closet',
          fields: {
            'name': name.trim(),
            'category': category,
            'color': color.trim(),
          },
          fileField: 'image',
          filePath: imageFilePath,
        );
      } else {
        res = await ApiService.post(
          '/closet',
          body: {
            'name': name.trim(),
            'category': category,
            'color': color.trim(),
            if (imageUrl != null && imageUrl.trim().isNotEmpty)
              'imageUrl': imageUrl.trim(),
          },
        );
      }
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['item'] is Map<String, dynamic>) {
        _clothes.insert(
          0,
          ClothingModel.fromJson(data['item'] as Map<String, dynamic>),
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateClothing({
    required String id,
    required String name,
    required String category,
    required String color,
    String? imageFilePath,
    String? imageUrl,
  }) async {
    _errorMessage = null;
    try {
      final Map<String, dynamic> res;
      if (imageFilePath != null && imageFilePath.isNotEmpty) {
        res = await ApiService.sendMultipart(
          'PUT',
          '/closet/$id',
          fields: {
            'name': name.trim(),
            'category': category,
            'color': color.trim(),
          },
          fileField: 'image',
          filePath: imageFilePath,
        );
      } else {
        res = await ApiService.put(
          '/closet/$id',
          body: {
            'name': name.trim(),
            'category': category,
            'color': color.trim(),
            if (imageUrl != null) 'imageUrl': imageUrl.trim(),
          },
        );
      }
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['item'] is Map<String, dynamic>) {
        final updated =
            ClothingModel.fromJson(data['item'] as Map<String, dynamic>);
        final index = _clothes.indexWhere((c) => c.id == id);
        if (index != -1) {
          _clothes[index] = updated;
          notifyListeners();
        }
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleFavorite(String id) async {
    final index = _clothes.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    final previous = _clothes[index];
    _clothes[index] = previous.copyWith(favorite: !previous.favorite);
    notifyListeners();

    try {
      final res = await ApiService.patch('/closet/$id/favorite');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (data['item'] is Map<String, dynamic>) {
        _clothes[index] =
            ClothingModel.fromJson(data['item'] as Map<String, dynamic>);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _clothes[index] = previous;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteClothing(String id) async {
    final index = _clothes.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    final removed = _clothes.removeAt(index);
    notifyListeners();

    try {
      await ApiService.delete('/closet/$id');
      return true;
    } catch (e) {
      _clothes.insert(index, removed);
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
