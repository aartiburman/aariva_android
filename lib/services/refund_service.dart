import 'api_service.dart';

class RefundService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getWalletDetails(String userId) async {
    final response = await _api.get('/wallet-details', queryParams: {'user_id': userId});
    return response;
  }

  Future<Map<String, dynamic>> requestRefund(Map<String, dynamic> data) async {
    final response = await _api.post('/refund-request', body: data);
    return response;
  }

  Future<List<Map<String, dynamic>>> getMyRefunds(String userId) async {
    final response = await _api.get('/my-refunds', queryParams: {'user_id': userId});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['refunds'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }
}
