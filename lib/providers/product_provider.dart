import 'package:flutter/foundation.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/product_service.dart';

enum ProductSort { popularity, priceLowToHigh, priceHighToLow, rating, newest }

class ProductFilter {
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;

  const ProductFilter({this.minPrice, this.maxPrice, this.minRating});

  bool get isActive => minPrice != null || maxPrice != null || minRating != null;

  ProductFilter copyWith({double? minPrice, double? maxPrice, double? minRating, bool clearPrice = false, bool clearRating = false}) {
    return ProductFilter(
      minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
      minRating: clearRating ? null : (minRating ?? this.minRating),
    );
  }

  bool apply(Product p) {
    if (minPrice != null && p.price < minPrice!) return false;
    if (maxPrice != null && p.price > maxPrice!) return false;
    if (minRating != null && p.rating < minRating!) return false;
    return true;
  }
}

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<Product> _products = [];
  List<Product> _popularProducts = [];
  List<Product> _trendingProducts = [];
  List<Product> _bestsellerProducts = [];
  List<Product> _onDealProducts = [];
  CategoryModel? _selectedCategory;
  bool _isLoading = false;
  String? _error;

  ProductSort _sort = ProductSort.popularity;
  ProductFilter _filter = const ProductFilter();

  ProductSort get sort => _sort;
  ProductFilter get filter => _filter;

  List<Product> get products {
    List<Product> list;
    if (_selectedCategory == null) {
      list = List.from(_products);
    } else {
      list = _products.where((p) =>
          p.category.toLowerCase() == _selectedCategory!.name.toLowerCase() ||
          p.categoryId == _selectedCategory!.id).toList();
    }
    list = list.where((p) => _filter.apply(p)).toList();
    _applySort(list);
    return list;
  }

  void _applySort(List<Product> list) {
    switch (_sort) {
      case ProductSort.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSort.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case ProductSort.newest:
        list.sort((a, b) => b.id.compareTo(a.id));
        break;
      case ProductSort.popularity:
        list.sort((a, b) {
          final da = b.discountPercentage.compareTo(a.discountPercentage);
          if (da != 0) return da;
          return b.rating.compareTo(a.rating);
        });
        break;
    }
  }

  List<Product> get popularProducts => _popularProducts;
  List<Product> get newProducts => _trendingProducts;
  List<Product> get trendingProducts => _trendingProducts;
  List<Product> get bestsellerProducts => _bestsellerProducts;
  List<Product> get onDealProducts => _onDealProducts;
  CategoryModel? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProducts({String? userId, String? categoryId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.getProducts(userId: userId, category: categoryId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchPopularProducts() async {
    try {
      _popularProducts = await _productService.getPopularProducts();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchTrendingProducts({String? userId}) async {
    try {
      _trendingProducts = await _productService.getTrendingProducts(userId: userId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchBestsellerProducts() async {
    try {
      _bestsellerProducts = await _productService.getBestsellerProducts();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchOnDealProducts() async {
    try {
      _onDealProducts = await _productService.getOnDealProducts();
      notifyListeners();
    } catch (_) {}
  }

  void setCategory(CategoryModel? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void setFilter(ProductFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void clearFilters() {
    _filter = const ProductFilter();
    notifyListeners();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Product> search(String query) {
    if (query.isEmpty) return [];
    return _products
        .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final results = await _productService.searchProducts(query);
    return results;
  }

  Future<void> fetchProductsByCategory(String categoryId, {String? userId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.getProductsByCategory(categoryId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
