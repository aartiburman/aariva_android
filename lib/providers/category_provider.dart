import 'package:flutter/foundation.dart';
import '../models/category.dart';
import '../services/home_service.dart';

class CategoryProvider extends ChangeNotifier {
  final HomeService _homeService = HomeService();

  List<CategoryModel> _categories = [];
  CategoryModel? _selectedCategory;
  bool _isLoading = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  CategoryModel? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCategories({String lang = 'en'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _homeService.getCategories(lang: lang);
      _categories = data.map((json) => CategoryModel.fromJson(json)).toList();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setCategory(CategoryModel? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  CategoryModel? getCategoryByName(String name) {
    try {
      return _categories.firstWhere((c) => c.name.toLowerCase() == name.toLowerCase());
    } catch (_) {
      return null;
    }
  }
}
