import 'package:flutter/foundation.dart';
import '../models/address.dart';
import '../services/shipping_service.dart';

class ShippingProvider extends ChangeNotifier {
  final ShippingService _shippingService = ShippingService();

  List<Address> _addresses = [];
  Address? _selected;
  bool _isLoading = false;
  String? _error;
  String? _userId;

  List<Address> get addresses => List.unmodifiable(_addresses);
  Address? get selected => _selected;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setUserId(String? userId) {
    _userId = userId;
  }

  void _ensureSelected() {
    if (_selected == null && _addresses.isNotEmpty) {
      _selected = _addresses.firstWhere((a) => a.isDefault, orElse: () => _addresses.first);
    }
  }

  void selectAddress(Address address) {
    _selected = address;
    notifyListeners();
  }

  Address? getAddressById(String id) {
    try {
      return _addresses.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> fetchAddresses() async {
    if (_userId == null || _userId!.isEmpty) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _shippingService.getShippingAddresses(_userId!);
      _addresses = data.map((json) => Address.fromJson(json)).toList();
      _ensureSelected();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addAddress(Map<String, dynamic> data) async {
    if (_userId == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final body = <String, dynamic>{...data, 'user_id': _userId!};
      await _shippingService.addShippingAddress(body);
      await fetchAddresses();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAddress(String addressId, Map<String, dynamic> data) async {
    if (_userId == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final body = <String, dynamic>{...data, 'user_id': _userId!, 'address_id': addressId};
      await _shippingService.updateShippingAddress(body);
      await fetchAddresses();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    if (_userId == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _shippingService.deleteShippingAddress(_userId!, addressId);
      _addresses.removeWhere((a) => a.id == addressId);
      if (_selected?.id == addressId) {
        _selected = _addresses.isNotEmpty ? _addresses.first : null;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
