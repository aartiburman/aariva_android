import 'api_service.dart';
import '../models/order.dart';
import '../models/address.dart';

class OrderService {
  final ApiService _api = ApiService();

  Future<List<Order>> getOrders(String userId, {String lang = 'en'}) async {
    final response = await _api.get('/my-orders', queryParams: {'user_id': userId, 'lang': lang});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['orders'] as List<dynamic>? ?? [];
    return data.map((json) => _parseOrder(json as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getOrderDetail(String userId, String orderId) async {
    final response = await _api.get('/get-order-detail', queryParams: {'user_id': userId, 'order_id': orderId});
    return response;
  }

  Future<Map<String, dynamic>> trackOrder(String userId, String orderId) async {
    final response = await _api.get('/track-order', queryParams: {'user_id': userId, 'order_id': orderId});
    return response;
  }

  Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> data) async {
    final response = await _api.post('/place-order', body: data);
    return response;
  }

  Future<Map<String, dynamic>> buyNow(Map<String, dynamic> data) async {
    final response = await _api.post('/buy-now', body: data);
    return response;
  }

  Future<Map<String, dynamic>> checkout(Map<String, dynamic> data) async {
    final response = await _api.post('/checkout', body: data);
    return response;
  }

  Future<Map<String, dynamic>> checkoutAmount(Map<String, dynamic> data) async {
    final response = await _api.post('/checkout-amount', body: data);
    return response;
  }

  Future<Map<String, dynamic>> cancelOrder(String userId, String orderId) async {
    final response = await _api.post('/cancel-order', body: {'user_id': userId, 'order_id': orderId});
    return response;
  }

  String? _str(dynamic v) => v is String ? v : null;

  Order _parseOrder(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? json['order_id']?.toString() ?? json['order_number']?.toString() ?? '',
      items: [],
      totalAmount: (json['total'] as num?)?.toDouble() ?? (json['total_amount'] as num?)?.toDouble() ?? (json['grand_total'] as num?)?.toDouble() ?? 0.0,
      status: _parseStatus(_str(json['status']) ?? _str(json['order_status']) ?? 'pending'),
      date: DateTime.tryParse(_str(json['date']) ?? _str(json['created_at']) ?? _str(json['order_date']) ?? '') ?? DateTime.now(),
      shippingAddress: Address(id: '', name: '', phone: '', addressLine: '', city: '', state: '', pincode: '', isDefault: false),
    );
  }

  OrderStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
      case 'cancel':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}
