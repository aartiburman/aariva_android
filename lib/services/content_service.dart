import 'api_service.dart';

class ContentService {
  final ApiService _api = ApiService();

  Future<List<Map<String, dynamic>>> getBlogs() async {
    final response = await _api.get('/blog');
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['blogs'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getBlogDetail(String slug) async {
    final response = await _api.get('/blog-detail', queryParams: {'slug': slug});
    final data = response['data'] as Map<String, dynamic>? ?? response['blog'] as Map<String, dynamic>? ?? response;
    return data;
  }

  Future<List<Map<String, dynamic>>> getFooterMenu({String lang = 'en'}) async {
    final response = await _api.get('/footer-menu', queryParams: {'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['menu'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getFaqs({String lang = 'en'}) async {
    final response = await _api.get('/get-faqs', queryParams: {'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['faqs'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getAboutUs() async {
    final response = await _api.get('/get-about-us');
    return response;
  }

  Future<Map<String, dynamic>> getTermsAndCondition() async {
    final response = await _api.get('/get-terms-and-condition');
    return response;
  }

  Future<Map<String, dynamic>> getPrivacyPolicy() async {
    final response = await _api.get('/get-privacy-policy');
    return response;
  }

  Future<Map<String, dynamic>> getCompanyInfo() async {
    final response = await _api.get('/get-company-info');
    return response;
  }
}
