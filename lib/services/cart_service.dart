import 'api_service.dart';

class CartService {
  final ApiService _api = ApiService();

  Future<List<Map<String, dynamic>>> getCart(String userId, {String lang = 'en', String ipAddress = ''}) async {
    final queryParams = <String, String>{
      'user_id': userId,
      'lang': lang,
      'current_page': '1',
    };
    if (ipAddress.isNotEmpty) queryParams['ip_address'] = ipAddress;

    final response = await _api.get('/get-cart-detail', queryParams: queryParams);
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['cart'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> addToCart({
    required String productId,
    required String userId,
    int qty = 1,
    String? color,
    String? size,
    String action = '1',
    String lang = 'en',
    String ipAddress = '',
    String? variantId,
  }) async {
    final body = <String, dynamic>{
      'product_id': productId,
      'qty': qty.toString(),
      'action': action,
      'lang': lang,
      'user_id': userId,
      'ip_address': ipAddress,
    };
    if (color != null) body['color'] = color;
    if (size != null) body['size'] = size;
    if (variantId != null) body['variant_id'] = variantId;

    await _api.post('/add-remove-cart', body: body);
  }

  Future<void> removeFromCart({
    required String productId,
    required String userId,
    String? color,
    String? size,
    String? variantId,
    String ipAddress = '',
  }) async {
    final body = <String, dynamic>{
      'product_id': productId,
      'qty': '0',
      'action': '0',
      'user_id': userId,
      'ip_address': ipAddress,
    };
    if (color != null) body['color'] = color;
    if (size != null) body['size'] = size;
    if (variantId != null) body['variant_id'] = variantId;

    await _api.post('/add-remove-cart', body: body);
  }
}
