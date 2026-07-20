import 'api_service.dart';

class WishlistService {
  final ApiService _api = ApiService();

  Future<void> addToWishlist({
    required String productId,
    required String userId,
    String? color,
    String? size,
    int qty = 1,
    String lang = 'en',
    String ipAddress = '',
  }) async {
    final body = <String, dynamic>{
      'product_id': productId,
      'user_id': userId,
      'qty': qty.toString(),
      'action': '1',
      'lang': lang,
      'ip_address': ipAddress,
    };
    if (color != null) body['color'] = color;
    if (size != null) body['size'] = size;

    await _api.post('/add-to-wishlist', body: body);
  }

  Future<List<Map<String, dynamic>>> getWishlist(String userId, {String lang = 'en', String ipAddress = '', int page = 1}) async {
    final response = await _api.post('/get-wishlist', body: {
      'user_id': userId,
      'lang': lang,
      'ip_address': ipAddress,
      'page': page.toString(),
    });
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['wishlist'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }
}
