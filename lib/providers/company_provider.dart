import 'package:flutter/foundation.dart';
import '../services/content_service.dart';

class CompanyProvider extends ChangeNotifier {
  final ContentService _contentService = ContentService();

  String _logoUrl = '';
  String _companyName = 'Aariva';
  bool _isLoading = false;
  bool _apiFailed = false;

  String get logoUrl => _logoUrl;
  String get companyName => _companyName;
  bool get isLoading => _isLoading;
  bool get apiFailed => _apiFailed;
  bool get hasLogo => _logoUrl.isNotEmpty;

  Future<void> fetchCompanyInfo() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _contentService.getCompanyInfo();
      final data = response['data'] as Map<String, dynamic>? ?? response['company'] as Map<String, dynamic>? ?? response;

      _companyName = data['name'] is String ? data['name'] as String : (data['company_name'] is String ? data['company_name'] as String : 'Aariva');
      _logoUrl = data['logo'] is String ? data['logo'] as String : (data['company_logo'] is String ? data['company_logo'] as String : '');
      _apiFailed = false;
    } catch (_) {
      _apiFailed = true;
    }

    _isLoading = false;
    notifyListeners();
  }
}
