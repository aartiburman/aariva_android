import 'api_service.dart';
import '../models/product.dart';

class HomeService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getHomeData({String userId = '', String lang = 'en', String ipAddress = '127.0.0.1'}) async {
    final response = await _api.post('/home', body: {
      'user_id': userId,
      'lang': lang,
      'ip_address': ipAddress,
    });
    return response;
  }

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is List) return value.whereType<Map<String, dynamic>>().toList();
    return [];
  }

  List<Map<String, dynamic>> getHeroBanners(Map<String, dynamic> home) {
    return _asList(home['hero_banner']);
  }

  List<Map<String, dynamic>> getDealBanners(Map<String, dynamic> home) {
    return _asList(home['deal_banner']);
  }

  List<Map<String, dynamic>> getBottomBanners(Map<String, dynamic> home) {
    return _asList(home['bottom_banner']);
  }

  List<Map<String, dynamic>> getMenu(Map<String, dynamic> home) {
    return _asList(home['menu']);
  }

  List<Map<String, dynamic>> getCategoryProducts(Map<String, dynamic> home) {
    return _asList(home['category_product']);
  }

  List<Product> parseProducts(List<dynamic>? list) {
    if (list == null) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((json) => _parseHomeProduct(json))
        .toList();
  }

  Product _parseHomeProduct(Map<String, dynamic> json) {
    List<String> images = [];
    final raw = json['image'];
    if (raw is String && raw.isNotEmpty) {
      images.add(raw);
    } else if (raw is List) {
      images.addAll(raw.whereType<String>());
    }
    if (images.isEmpty && json['thumbnail'] is String) images.add(json['thumbnail'] as String);

    double parse(numKey) {
      final v = json[numKey];
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0;
      return 0;
    }

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['short_description'] as String? ?? json['description'] as String? ?? '',
      price: parse('price'),
      originalPrice: parse('original_price') > 0 ? parse('original_price') : parse('actual_price'),
      rating: (json['rating_stars'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['review_count'] as int? ?? 0,
      category: json['category_name'] as String? ?? '',
      images: images,
      currency: json['currency'] as String? ?? 'NPR',
      isPopular: json['is_popular'] as bool? ?? false,
      isNew: json['is_new'] as bool? ?? false,
    );
  }

  Future<List<Map<String, dynamic>>> getCategories({String lang = 'en'}) async {
    final response = await _api.get('/get-categories', queryParams: {'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['categories'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getSubcategories({String lang = 'en'}) async {
    final response = await _api.get('/get-subcategories', queryParams: {'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['subcategories'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getChildCategories({String lang = 'en'}) async {
    final response = await _api.get('/get-childcategories', queryParams: {'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['categories'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getBrands({String lang = 'en'}) async {
    final response = await _api.get('/get-brands', queryParams: {'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['brands'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getCountries() async {
    final response = await _api.get('/get-countries');
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['countries'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getStates(String countryId) async {
    final response = await _api.get('/get-states', queryParams: {'country_id': countryId});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['states'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getCities(String stateId) async {
    final response = await _api.get('/get-cities', queryParams: {'state_id': stateId});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['cities'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getCompanyInfo() async {
    final response = await _api.get('/get-company-info');
    return response;
  }

  Future<List<Map<String, dynamic>>> getBanners({String userId = '', String lang = 'en', String ipAddress = '127.0.0.1'}) async {
    final response = await _api.post('/home', body: {
      'user_id': userId,
      'lang': lang,
      'ip_address': ipAddress,
    });
    return getHeroBanners(response);
  }
}
