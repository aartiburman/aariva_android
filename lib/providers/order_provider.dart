import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/address.dart';
import '../models/cart_item.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  String? _userId;
  String? _lastOrderId;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get lastOrderId => _lastOrderId;

  void setUserId(String? userId) {
    _userId = userId;
  }

  Future<void> fetchOrders() async {
    if (_userId == null || _userId!.isEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getOrders(_userId!);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Map<String, dynamic> _buildPayload(Address address, String paymentMode, String email, {required List<Map<String, dynamic>> items}) {
    return {
      'user_id': _userId!,
      'payment_mode': paymentMode,
      'email': email,
      'shipping_address_id': address.id,
      'name': address.name,
      'phone': address.phone,
      'address_line': address.addressLine,
      'city': address.city,
      if (address.cityId != null) 'city_id': address.cityId,
      'state': address.state,
      if (address.stateId != null) 'state_id': address.stateId,
      if (address.countryId != null) 'country_id': address.countryId,
      'pincode': address.pincode,
      'is_default': address.isDefault ? 1 : 0,
      if (address.latitude != null) 'latitude': address.latitude,
      if (address.longitude != null) 'longitude': address.longitude,
      'items': items,
    };
  }

  List<Map<String, dynamic>> _itemsFromCart(List<CartItem> cart) {
    return cart
        .map((item) => <String, dynamic>{
              'product_id': item.product.id,
              'variant_id': item.variantId ?? item.product.id,
              'qty': item.quantity,
              if (item.selectedSize != null) 'size': item.selectedSize,
              if (item.selectedColor != null) 'color': item.selectedColor,
            })
        .toList();
  }

  Future<bool> placeOrder(Address address, String paymentMode, List<CartItem> cartItems, {String email = ''}) async {
    if (_userId == null || _userId!.isEmpty) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = _buildPayload(address, paymentMode, email, items: _itemsFromCart(cartItems));
      final response = await _orderService.placeOrder(data);
      _lastOrderId = response['order_id']?.toString() ?? response['id']?.toString() ?? response['order_number']?.toString();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> buyNow(Address address, CartItem item, {String paymentMode = 'COD', String email = ''}) async {
    if (_userId == null || _userId!.isEmpty) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = <String, dynamic>{
        'user_id': _userId!,
        'payment_mode': paymentMode,
        'email': email,
        'shipping_address_id': address.id,
        'name': address.name,
        'phone': address.phone,
        'address_line': address.addressLine,
        'city': address.city,
        if (address.cityId != null) 'city_id': address.cityId,
        'state': address.state,
        if (address.stateId != null) 'state_id': address.stateId,
        if (address.countryId != null) 'country_id': address.countryId,
        'pincode': address.pincode,
        'is_default': address.isDefault ? 1 : 0,
        if (address.latitude != null) 'latitude': address.latitude,
        if (address.longitude != null) 'longitude': address.longitude,
        'product_id': item.product.id,
        'variant_id': item.variantId ?? item.product.id,
        'quantity': item.quantity,
        if (item.selectedSize != null) 'size': item.selectedSize,
        if (item.selectedColor != null) 'color': item.selectedColor,
      };
      final response = await _orderService.buyNow(data);
      _lastOrderId = response['order_id']?.toString() ?? response['id']?.toString() ?? response['order_number']?.toString();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      await _orderService.cancelOrder(_userId!, orderId);
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = Order(
          id: _orders[index].id,
          items: _orders[index].items,
          totalAmount: _orders[index].totalAmount,
          status: OrderStatus.cancelled,
          date: _orders[index].date,
          shippingAddress: _orders[index].shippingAddress,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
