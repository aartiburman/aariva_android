class ProductVariant {
  final String id;
  final String? color;
  final List<String> sizes;
  final double price;
  final double originalPrice;
  final List<String> images;

  ProductVariant({
    required this.id,
    this.color,
    this.sizes = const [],
    this.price = 0,
    this.originalPrice = 0,
    this.images = const [],
  });
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final double rating;
  final int reviewsCount;
  final String category;
  final String categoryId;
  final List<String> images;
  final List<String> sizes;
  final List<String> colors;
  final List<ProductVariant> variants;
  final bool isPopular;
  final bool isNew;
  final String currency;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    this.rating = 0,
    this.reviewsCount = 0,
    required this.category,
    this.categoryId = '',
    required this.images,
    this.sizes = const [],
    this.colors = const [],
    this.variants = const [],
    this.isPopular = false,
    this.isNew = false,
    this.currency = 'NPR',
  });

  List<ProductVariant> get availableVariants {
    if (variants.isEmpty) {
      return [ProductVariant(id: id, sizes: sizes, color: colors.isNotEmpty ? colors.first : null, price: price, originalPrice: originalPrice)];
    }
    return variants;
  }

  double get discountPercentage =>
      originalPrice > 0 ? ((originalPrice - price) / originalPrice * 100).roundToDouble() : 0;
}
