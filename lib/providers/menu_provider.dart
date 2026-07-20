import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';
import '../services/content_service.dart';

class MenuProvider extends ChangeNotifier {
  final ContentService _contentService = ContentService();

  List<MenuItem> _menuItems = [];
  bool _isLoading = false;
  String? _error;

  List<MenuItem> get menuItems => _menuItems;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchMenu({String lang = 'en'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _contentService.getFooterMenu(lang: lang);
      _menuItems = data.map((json) => MenuItem.fromJson(json)).toList();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
