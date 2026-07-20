import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();

  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _error;
  String? _userId;

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  int get totalItemsCount => _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get shipping => subtotal > 100 ? 0 : 9.99;
  double get total => subtotal + shipping;

  void setUserId(String? userId) {
    _userId = userId;
  }

  Future<void> fetchCart() async {
    if (_userId == null || _userId!.isEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final cartData = await _cartService.getCart(_userId!);
      _items = cartData.map((data) {
        final p = data['product'] as Map<String, dynamic>? ?? data;
        final variants = (p['variants'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

        String? imageUrl() {
          final raw = p['image'];
          if (raw is String && raw.isNotEmpty && !raw.contains('no_image')) return raw;
          for (final v in variants) {
            final rawImages = v['images'];
            if (rawImages is List) {
              for (final e in rawImages) {
                if (e is String && e.isNotEmpty) return e;
                if (e is Map && e['url'] is String) return e['url'] as String;
              }
            }
          }
          return null;
        }

        double parseCartPrice(String key) {
          final val = p[key];
          if (val is num) return val.toDouble();
          if (val is String) return double.tryParse(val) ?? 0;
          return 0;
        }

        return CartItem(
          product: Product(
            id: p['id']?.toString() ?? data['product_id']?.toString() ?? '',
            name: p['name'] as String? ?? p['product_name'] as String? ?? '',
            description: p['description'] as String? ?? p['short_description'] as String? ?? '',
            price: parseCartPrice('price'),
            originalPrice: parseCartPrice('original_price'),
            category: p['category_name'] as String? ?? p['category'] as String? ?? '',
            images: imageUrl() != null ? [imageUrl()!] : [],
            rating: (p['rating_stars'] as num?)?.toDouble() ?? (p['rating'] as num?)?.toDouble() ?? 0,
            reviewsCount: p['review_count'] as int? ?? p['reviews_count'] as int? ?? 0,
            currency: p['currency'] as String? ?? 'NPR',
          ),
          quantity: data['qty'] as int? ?? data['quantity'] as int? ?? 1,
          selectedSize: data['size'] is String ? data['size'] as String : null,
          selectedColor: data['color'] is String ? data['color'] as String : null,
        );
      }).toList();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  String? _resolveVariantId(Product product, String? size, String? color) {
    if (product.variants.isEmpty) return null;
    for (final v in product.variants) {
      final sizeMatch = size == null || v.sizes.isEmpty || v.sizes.contains(size);
      final colorMatch = color == null || v.color == null || v.color == color;
      if (sizeMatch && colorMatch && v.id.isNotEmpty) return v.id;
    }
    return product.variants.firstWhere((v) => v.id.isNotEmpty, orElse: () => product.variants.first).id;
  }

  Future<void> addItem(Product product, {String? size, String? color, String? variantId}) async {
    variantId ??= _resolveVariantId(product, size, color);
    final index = _items.indexWhere(
      (item) => item.product.id == product.id && item.selectedSize == size && item.selectedColor == color && item.variantId == variantId,
    );
    if (index != -1) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product, selectedSize: size, selectedColor: color, variantId: variantId));
    }
    notifyListeners();

    if (_userId != null) {
      try {
        await _cartService.addToCart(productId: product.id, userId: _userId!, qty: 1, color: color, size: size, variantId: variantId);
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    }
  }

  Future<void> removeItem(String productId) async {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();

    if (_userId != null) {
      try {
        await _cartService.removeFromCart(productId: productId, userId: _userId!);
      } catch (_) {}
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }

    if (_userId != null) {
      try {
        if (quantity > 0) {
          await _cartService.addToCart(productId: productId, userId: _userId!, qty: quantity);
        } else {
          await _cartService.removeFromCart(productId: productId, userId: _userId!);
        }
      } catch (_) {}
    }
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
  }
}
