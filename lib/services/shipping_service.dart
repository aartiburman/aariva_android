import 'api_service.dart';

class ShippingService {
  final ApiService _api = ApiService();

  Future<List<Map<String, dynamic>>> getShippingAddresses(String userId) async {
    final response = await _api.get('/get-shipping-address', queryParams: {'user_id': userId});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['addresses'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> addShippingAddress(Map<String, dynamic> data) async {
    final response = await _api.post('/add-shipping-address', body: data);
    return response;
  }

  Future<Map<String, dynamic>> updateShippingAddress(Map<String, dynamic> data) async {
    final response = await _api.post('/update-shipping-address', body: data);
    return response;
  }

  Future<Map<String, dynamic>> editShippingAddress(String addressId, String userId) async {
    final response = await _api.get('/edit-shipping-address', queryParams: {'address_id': addressId, 'user_id': userId});
    return response;
  }

  Future<Map<String, dynamic>> deleteShippingAddress(String userId, String addressId) async {
    final response = await _api.post('/delete-shipping-address', body: {'user_id': userId, 'address_id': addressId});
    return response;
  }
}
