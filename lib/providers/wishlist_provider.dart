import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/wishlist_service.dart';
import 'auth_provider.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _wishlistService = WishlistService();

  List<Product> _items = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get items => List.unmodifiable(_items);
  List<Product> get wishlistProducts => _items;
  int get itemCount => _items.length;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWishlist(AuthProvider auth) async {
    final uid = auth.userId;
    if (uid == null || uid.isEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final wishlistData = await _wishlistService.getWishlist(uid);
      _items = wishlistData.map((data) {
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

        double parseWishPrice(String key) {
          final val = p[key];
          if (val is num) return val.toDouble();
          if (val is String) return double.tryParse(val) ?? 0;
          return 0;
        }

        return Product(
          id: p['id']?.toString() ?? '',
          name: p['name'] as String? ?? p['product_name'] as String? ?? '',
          description: p['description'] as String? ?? p['short_description'] as String? ?? '',
          price: parseWishPrice('price'),
          originalPrice: parseWishPrice('original_price'),
          category: p['category_name'] as String? ?? p['category'] as String? ?? '',
          images: imageUrl() != null ? [imageUrl()!] : [],
          rating: (p['rating_stars'] as num?)?.toDouble() ?? (p['rating'] as num?)?.toDouble() ?? 0,
          reviewsCount: p['review_count'] as int? ?? p['reviews_count'] as int? ?? 0,
          currency: p['currency'] as String? ?? 'NPR',
        );
      }).toList();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void toggleWishlist(Product product, {String? userId}) {
    final exists = _items.any((item) => item.id == product.id);
    if (exists) {
      _items.removeWhere((item) => item.id == product.id);
      if (userId != null) {
        _wishlistService.addToWishlist(productId: product.id, userId: userId, qty: 0).catchError((_) {});
      }
    } else {
      _items.insert(0, product);
      if (userId != null) {
        _wishlistService.addToWishlist(productId: product.id, userId: userId).catchError((_) {});
      }
    }
    notifyListeners();
  }

  Future<void> syncWishlist(AuthProvider auth) async {
    final uid = auth.userId;
    if (uid == null || uid.isEmpty) return;

    for (final product in _items) {
      try {
        await _wishlistService.addToWishlist(
          productId: product.id,
          userId: uid,
        );
      } catch (_) {}
    }
  }

  bool isInWishlist(String productId) {
    return _items.any((item) => item.id == productId);
  }
}
