// ignore_for_file: prefer_final_fields

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/product.dart';
import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/product_service.dart';
import '../../widgets/product_card.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../utils/helpers.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentImageIndex = 0;
  String? _selectedSize;
  String? _selectedColor;
  final PageController _pageController = PageController();
  List<Product> _relatedProducts = [];
  bool _isRelatedLoading = false;
  bool _addedToCart = false;
  late Product _product;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    if (_product.sizes.isNotEmpty) _selectedSize = _product.sizes.first;
    if (_product.colors.isNotEmpty) _selectedColor = _product.colors.first;
    _fetchRelatedProducts();
  }

  Future<void> _fetchRelatedProducts() async {
    if (_product.id.isEmpty) return;
    setState(() => _isRelatedLoading = true);
    try {
      final related = await ProductService().getRelatedProducts(_product.id);
      if (mounted) setState(() => _relatedProducts = related);
    } catch (_) {
      // ignore
    } finally {
      if (mounted) setState(() => _isRelatedLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    if (_product.id.isEmpty) return;
    try {
      final detail = await ProductService().getProductDetail(_product.id);
      if (mounted) setState(() => _product = detail);
      await _fetchRelatedProducts();
    } catch (_) {
      // ignore
    }
  }

  void _navigateToCart(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
  }

  String? _resolveVariantId() {
    final variants = _product.availableVariants;
    if (_product.variants.isEmpty) return null;
    for (final v in variants) {
      final sizeMatch = _selectedSize == null || v.sizes.isEmpty || v.sizes.contains(_selectedSize);
      final colorMatch = _selectedColor == null || v.color == null || v.color == _selectedColor;
      if (sizeMatch && colorMatch && v.id.isNotEmpty) return v.id;
    }
    return variants.firstWhere((v) => v.id.isNotEmpty, orElse: () => variants.first).id;
  }

  void _handleAddToCart(BuildContext context) {
    if (_addedToCart) {
      _navigateToCart(context);
      return;
    }
    context.read<CartProvider>().addItem(_product, size: _selectedSize, color: _selectedColor, variantId: _resolveVariantId());
    setState(() => _addedToCart = true);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Expanded(child: Text('Added to cart!')),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 18),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'Close',
              onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(label: 'View Cart', onPressed: () => _navigateToCart(context)),
      ),
    );
  }

  void _handleBuyNow(BuildContext context) {
    final item = CartItem(
      product: _product,
      selectedSize: _selectedSize,
      selectedColor: _selectedColor,
      variantId: _resolveVariantId(),
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CheckoutScreen(buyNowItem: item)),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final product = _product;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: colorScheme.surface.withAlpha(200), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              Consumer<WishlistProvider>(
                builder: (context, wishlist, _) {
                  return IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: colorScheme.surface.withAlpha(200), shape: BoxShape.circle),
                      child: Icon(
                        wishlist.isInWishlist(product.id) ? Icons.favorite : Icons.favorite_outline,
                        color: wishlist.isInWishlist(product.id) ? colorScheme.error : null,
                      ),
                    ),
                    onPressed: () => context.read<WishlistProvider>().toggleWishlist(product),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  product.images.isEmpty
                      ? Container(color: colorScheme.surfaceContainerHighest, child: const Center(child: Icon(Icons.image, size: 48)))
                      : PageView.builder(
                          controller: _pageController,
                          itemCount: product.images.length,
                          onPageChanged: (index) => setState(() => _currentImageIndex = index),
                          itemBuilder: (context, index) {
                            return CachedNetworkImage(
                              imageUrl: product.images[index],
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => Container(color: colorScheme.surfaceContainerHighest),
                              errorWidget: (_, _, _) => Container(color: colorScheme.surfaceContainerHighest, child: const Icon(Icons.image)),
                            );
                          },
                        ),
                  if (product.images.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          product.images.length,
                          (i) => Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == _currentImageIndex ? colorScheme.primary : colorScheme.onSurface.withAlpha(100),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(product.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      ),
                      Column(
                        children: [
                          Text(formatCurrency(product.price), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary)),
                          if (product.originalPrice > product.price)
                            Text(formatCurrency(product.originalPrice), style: theme.textTheme.bodyMedium?.copyWith(decoration: TextDecoration.lineThrough, color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, size: 18, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text('${product.rating}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      Text(' (${product.reviewsCount} reviews)', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Description', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(product.description, style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                  if (product.sizes.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text('Size', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: product.sizes.map((size) {
                        final selected = _selectedSize == size;
                        return ChoiceChip(
                          label: Text(size),
                          selected: selected,
                          onSelected: (_) => setState(() => _selectedSize = size),
                          selectedColor: colorScheme.primaryContainer,
                          labelStyle: TextStyle(color: selected ? colorScheme.onPrimaryContainer : colorScheme.onSurface),
                        );
                      }).toList(),
                    ),
                  ],
                  if (product.colors.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text('Color', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: product.colors.map((color) {
                        final selected = _selectedColor == color;
                        return ChoiceChip(
                          label: Text(color),
                          selected: selected,
                          onSelected: (_) => setState(() => _selectedColor = color),
                          selectedColor: colorScheme.primaryContainer,
                          labelStyle: TextStyle(color: selected ? colorScheme.onPrimaryContainer : colorScheme.onSurface),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_isRelatedLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_relatedProducts.isNotEmpty) ...[
                    Text('Similar Products', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _relatedProducts.length,
                        itemBuilder: (context, index) {
                          final related = _relatedProducts[index];
                          return SizedBox(
                            width: 160,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ProductCard(
                                product: related,
                                isInWishlist: context.watch<WishlistProvider>().isInWishlist(related.id),
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: related),
                                )),
                                onWishlistTap: () => context.read<WishlistProvider>().toggleWishlist(related),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            boxShadow: [BoxShadow(color: colorScheme.shadow.withAlpha(30), blurRadius: 12, offset: const Offset(0, -2))],
          ),
          child: Row(
            children: [
              Material(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () {
                    context.read<WishlistProvider>().toggleWishlist(_product);
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.read<WishlistProvider>().isInWishlist(_product.id) ? 'Added to wishlist!' : 'Removed from wishlist'),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 52,
                    width: 52,
                    alignment: Alignment.center,
                    child: Icon(
                      context.watch<WishlistProvider>().isInWishlist(_product.id) ? Icons.favorite : Icons.favorite_outline,
                      color: context.watch<WishlistProvider>().isInWishlist(_product.id) ? colorScheme.error : colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _handleBuyNow(context),
                        child: const Text('Buy Now'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _handleAddToCart(context),
                        icon: Icon(_addedToCart ? Icons.shopping_cart_checkout : Icons.add_shopping_cart),
                        label: Text(_addedToCart ? 'Go to Cart' : 'Add to Cart'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
