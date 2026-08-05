import 'api_service.dart';
import '../models/product.dart';

class ProductService {
  final ApiService _api = ApiService();

  Future<List<Product>> getProducts({String? category, String? search, int page = 1, String lang = 'en', String? userId}) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'lang': lang,
    };
    if (category != null && category.isNotEmpty) queryParams['category_id'] = category;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (userId != null) queryParams['user_id'] = userId;

    final response = await _api.get('/product-list', queryParams: queryParams);
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> getPopularProducts() async {
    final response = await _api.get('/get-popular-product');
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> getTrendingProducts({String? userId, String lang = 'en'}) async {
    final queryParams = <String, String>{'lang': lang};
    if (userId != null) queryParams['user_id'] = userId;
    final response = await _api.get('/get-trending-product', queryParams: queryParams);
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> getBestsellerProducts() async {
    final response = await _api.get('/get-bestseller-product');
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> getOnDealProducts() async {
    final response = await _api.get('/get-ondeal-product');
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> searchProducts(String query, {int page = 1}) async {
    final response = await _api.get('/product-search', queryParams: {'search': query, 'page': page.toString()});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<Product> getProductDetail(String productId, {String lang = 'en'}) async {
    final response = await _api.get('/get-product-detail', queryParams: {'product_id': productId, 'lang': lang});
    final data = response['data'] as Map<String, dynamic>? ?? response['product'] as Map<String, dynamic>? ?? response;
    return _parseProduct(data);
  }

  Future<List<Product>> getRelatedProducts(String productId, {String lang = 'en'}) async {
    final response = await _api.get('/get-product-detail', queryParams: {'product_id': productId, 'lang': lang});
    final related = response['related_products'] as List<dynamic>? ?? [];
    return related.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> getProductsByCategory(String categoryId, {String lang = 'en', int page = 1}) async {
    final response = await _api.get('/product-list', queryParams: {'category_id': categoryId, 'lang': lang, 'page': page.toString()});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['products'] as List<dynamic>? ?? [];
    return data.map((json) => _parseProduct(json as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getProductCoupons(String productId) async {
    final response = await _api.get('/product-coupons', queryParams: {'product_id': productId});
    return response;
  }

  Future<Map<String, dynamic>> applyCoupon(String userId, String couponCode, String ipAddress) async {
    final response = await _api.post('/apply-coupon', body: {
      'user_id': userId,
      'coupon_code': couponCode,
      'ip_address': ipAddress,
    });
    return response;
  }

  Future<List<Map<String, dynamic>>> getCoupons() async {
    final response = await _api.get('/get-coupons');
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['coupons'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Product _parseProduct(Map<String, dynamic> json) {
    final variants = (json['variants'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

    List<String> extractImages() {
      final urls = <String>[];
      final raw = json['image'];
      if (raw is String && raw.isNotEmpty && !raw.contains('no_image')) {
        urls.add(raw);
      } else if (raw is List) {
        urls.addAll(raw.map((e) => e is String ? e : (e is Map && e['url'] is String ? e['url'] as String : '')).where((s) => s.isNotEmpty));
      }
      for (final v in variants) {
        final rawImages = v['images'];
        if (rawImages is List) {
          urls.addAll(rawImages.map((e) => e is String ? e : (e is Map && e['url'] is String ? e['url'] as String : '')).where((s) => s.isNotEmpty));
        }
        final singleImage = v['image'];
        if (singleImage is String && singleImage.isNotEmpty) urls.add(singleImage);
      }
      final thumb = json['thumbnail'];
      if (thumb is String && thumb.isNotEmpty) urls.add(thumb);
      return urls.isEmpty ? [] : urls;
    }

    List<String> extractSizes() {
      List<String> parseSizeString(dynamic val) {
        if (val is List) return val.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
        if (val is String && val.isNotEmpty) return val.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        return [];
      }
      
      final rootSizes = parseSizeString(json['sizes']);
      if (rootSizes.isNotEmpty) return rootSizes;
      
      final rootSize = parseSizeString(json['size']);
      if (rootSize.isNotEmpty) return rootSize;

      for (final v in variants) {
        final variantSizes = parseSizeString(v['size'] ?? v['sizes']);
        if (variantSizes.isNotEmpty) return variantSizes;
      }
      return [];
    }

    double parsePrice(String key) {
      final val = json[key];
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0;
      return 0;
    }

    List<ProductVariant> parseVariants() {
      if (variants.isEmpty) return [];
      return variants.map((v) {
        List<String> parseSize(dynamic val) {
          if (val is List) return val.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
          if (val is String && val.isNotEmpty) return val.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
          return [];
        }
        final variantSizes = parseSize(v['size'] ?? v['sizes']);
        List<String> extractVariantImages() {
          final urls = <String>[];
          final rawImages = v['images'];
          if (rawImages is List) {
            urls.addAll(rawImages.map((e) => e is String ? e : (e is Map && e['url'] is String ? e['url'] as String : '')).where((s) => s.isNotEmpty));
          }
          final singleImage = v['image'];
          if (singleImage is String && singleImage.isNotEmpty) urls.add(singleImage);
          return urls;
        }
        return ProductVariant(
          id: v['id']?.toString() ?? '',
          color: (v['color'] is String) ? v['color'] as String : null,
          sizes: variantSizes,
          price: parsePrice('price'),
          originalPrice: parsePrice('original_price'),
          images: extractVariantImages(),
        );
      }).toList();
    }

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? json['product_name'] as String? ?? '',
      description: json['description'] as String? ?? json['short_description'] as String? ?? '',
      price: parsePrice('price'),
      originalPrice: parsePrice('original_price'),
      rating: (json['rating_stars'] as num?)?.toDouble() ?? (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['review_count'] as int? ?? json['reviews_count'] as int? ?? json['total_reviews'] as int? ?? 0,
      category: json['category_name'] as String? ?? json['category'] as String? ?? '',
      categoryId: json['category_id']?.toString() ?? json['cat_id']?.toString() ?? '',
      images: extractImages(),
      sizes: extractSizes(),
      colors: (json['colors'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      variants: parseVariants(),
      isPopular: json['is_popular'] as bool? ?? json['popular'] as bool? ?? json['isPopular'] as bool? ?? false,
      isNew: json['is_new'] as bool? ?? json['new'] as bool? ?? json['isNew'] as bool? ?? false,
      currency: json['currency'] as String? ?? 'NPR',
    );
  }
}
