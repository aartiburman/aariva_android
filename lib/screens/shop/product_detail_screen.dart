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
import '../../providers/auth_provider.dart';
import '../../widgets/login_prompt_sheet.dart';
import 'add_review_sheet.dart';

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
    } catch (_) {}
    if (mounted) setState(() => _isRelatedLoading = false);
  }

  Future<void> _onRefresh() async {
    if (_product.id.isEmpty) return;
    try {
      final detail = await ProductService().getProductDetail(_product.id);
      if (mounted) setState(() => _product = detail);
      await _fetchRelatedProducts();
    } catch (_) {}
  }

  void _navigateToCart(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
  }

  List<String> _displayImages(Product product) {
    if (_selectedColor != null) {
      for (final v in product.variants) {
        if (v.color == _selectedColor && v.images.isNotEmpty) return v.images;
      }
    }
    return product.images;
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
        content: const Text('Added to cart!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(label: 'View Cart', onPressed: () => _navigateToCart(context)),
      ),
    );
  }

  void _handleBuyNow(BuildContext context) {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      requireAuth(context, () {
        _navigateToCheckout(context);
      });
      return;
    }
    _navigateToCheckout(context);
  }

  void _navigateToCheckout(BuildContext context) {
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
    final images = _displayImages(product);
    final hasDiscount = product.discountPercentage > 0;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            _buildImageSlider(images, colorScheme),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNameRow(product, colorScheme, theme, hasDiscount),
                    const SizedBox(height: 12),
                    _buildRatingBadge(product, theme),
                    const SizedBox(height: 16),
                    _buildPriceSection(product, colorScheme, theme, hasDiscount),
                    const SizedBox(height: 20),
                    _buildOffersBanner(colorScheme),
                    const SizedBox(height: 20),
                    if (product.colors.isNotEmpty) _buildColorSelector(product, colorScheme, theme),
                    if (product.sizes.isNotEmpty) _buildSizeSelector(product, colorScheme, theme),
                    const SizedBox(height: 20),
                    _buildDescription(product, theme, colorScheme),
                    const SizedBox(height: 20),
                    _buildReviewButton(context, product, colorScheme),
                    const SizedBox(height: 24),
                    if (_isRelatedLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (_relatedProducts.isNotEmpty)
                      _buildRelatedProducts(context, colorScheme, theme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(colorScheme, theme),
    );
  }

  Widget _buildImageSlider(List<String> images, ColorScheme colorScheme) {
    return SliverAppBar(
      expandedHeight: 380,
      pinned: true,
      backgroundColor: colorScheme.surface,
      leading: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: colorScheme.surface.withAlpha(220), shape: BoxShape.circle),
            child: Icon(Icons.arrow_back, size: 20, color: colorScheme.onSurface),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Consumer<WishlistProvider>(
            builder: (context, wishlist, _) {
              return IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: colorScheme.surface.withAlpha(220), shape: BoxShape.circle),
                  child: Icon(
                    wishlist.isInWishlist(_product.id) ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                    color: wishlist.isInWishlist(_product.id) ? colorScheme.error : colorScheme.onSurface,
                  ),
                ),
                onPressed: () => context.read<WishlistProvider>().toggleWishlist(_product),
              );
            },
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Column(
          children: [
            Expanded(
              child: images.isEmpty
                  ? Container(color: colorScheme.surfaceContainerHighest, child: const Center(child: Icon(Icons.image, size: 48)))
                  : PageView.builder(
                      controller: _pageController,
                      itemCount: images.length,
                      onPageChanged: (i) => setState(() => _currentImageIndex = i),
                      itemBuilder: (_, i) {
                        return GestureDetector(
                          onTap: () => _showImageGallery(context, images, i),
                          child: CachedNetworkImage(
                            imageUrl: images[i],
                            width: double.infinity,
                            fit: BoxFit.contain,
                            placeholder: (_, _) => Container(color: colorScheme.surfaceContainerHighest),
                            errorWidget: (_, _, _) => Container(color: colorScheme.surfaceContainerHighest, child: const Icon(Icons.image)),
                          ),
                        );
                      },
                    ),
            ),
            if (images.length > 1)
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                color: colorScheme.surface,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final selected = i == _currentImageIndex;
                    return GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                        setState(() => _currentImageIndex = i);
                      },
                      child: Container(
                        width: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: CachedNetworkImage(
                            imageUrl: images[i],
                            fit: BoxFit.cover,
                            placeholder: (_, _) => Container(color: colorScheme.surfaceContainerHighest),
                            errorWidget: (_, _, _) => Container(color: colorScheme.surfaceContainerHighest),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showImageGallery(BuildContext context, List<String> images, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text('${initialIndex + 1} / ${images.length}', style: const TextStyle(color: Colors.white)),
          ),
          body: Center(
            child: PageView.builder(
              controller: PageController(initialPage: initialIndex),
              itemCount: images.length,
              itemBuilder: (_, i) => InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: images[i],
                  fit: BoxFit.contain,
                  placeholder: (_, _) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                  errorWidget: (_, _, _) => const Center(child: Icon(Icons.broken_image, color: Colors.white54, size: 48)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameRow(Product product, ColorScheme colorScheme, ThemeData theme, bool hasDiscount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(product.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.3)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.shield_outlined, size: 14, color: Colors.green.shade600),
            const SizedBox(width: 4),
            Text('Assured quality', style: TextStyle(fontSize: 12, color: Colors.green.shade600)),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingBadge(Product product, ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green.shade700,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(product.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(width: 3),
              Icon(Icons.star, size: 14, color: Colors.white, fill: 0),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '${_formatCount(product.reviewsCount)} Ratings & ${_formatCount(product.reviewsCount)} Reviews',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection(Product product, ColorScheme colorScheme, ThemeData theme, bool hasDiscount) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            formatCurrency(product.price, currency: product.currency),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              formatCurrency(product.originalPrice, currency: product.currency),
              style: TextStyle(fontSize: 15, decoration: TextDecoration.lineThrough, color: Colors.grey.shade500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(4)),
            child: Text(
              '${product.discountPercentage.round()}% off',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.red.shade700),
            ),
          ),
        ],
        const SizedBox(width: 8),
        Text('incl. of taxes', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
      ],
    );
  }

  Widget _buildOffersBanner(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.local_offer, color: Colors.red.shade600, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bank Offer: 10% instant discount on HDFC Credit Card',
              style: TextStyle(fontSize: 12, color: Colors.red.shade800, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSelector(Product product, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Color', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            if (_selectedColor != null) ...[
              const SizedBox(width: 6),
              Text('- $_selectedColor', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: product.colors.map((color) {
            final selected = _selectedColor == color;
            final colorValue = _parseColorName(color);
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColor = color;
                  _currentImageIndex = 0;
                });
                _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorValue,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colorScheme.primary : Colors.grey.shade300,
                    width: selected ? 2.5 : 1,
                  ),
                  boxShadow: selected ? [BoxShadow(color: colorScheme.primary.withAlpha(40), blurRadius: 6, spreadRadius: 1)] : null,
                ),
                child: selected
                    ? Icon(Icons.check, size: 16, color: colorValue.computeLuminance() > 0.5 ? Colors.black87 : Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Color _parseColorName(String name) {
    switch (name.toLowerCase()) {
      case 'red': return Colors.red;
      case 'blue': return Colors.blue;
      case 'green': return Colors.green;
      case 'yellow': return Colors.yellow;
      case 'black': return Colors.black;
      case 'white': return Colors.white;
      case 'grey': case 'gray': return Colors.grey;
      case 'purple': return Colors.purple;
      case 'orange': return Colors.orange;
      case 'pink': return Colors.pink;
      case 'brown': return Colors.brown;
      case 'gold': case 'golden': return Colors.amber;
      case 'silver': return Colors.blueGrey;
      case 'navy': return const Color(0xFF000080);
      case 'maroon': return const Color(0xFF800000);
      case 'teal': return Colors.teal;
      case 'indigo': return Colors.indigo;
      case 'cream': return const Color(0xFFFFFDD0);
      case 'beige': return const Color(0xFFF5F5DC);
      default: return Colors.grey.shade300;
    }
  }

  Widget _buildSizeSelector(Product product, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Size', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: product.sizes.map((size) {
            final selected = _selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = size),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? colorScheme.primary : colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? colorScheme.primary : Colors.grey.shade300,
                    width: selected ? 0 : 1,
                  ),
                ),
                child: Text(
                  size,
                  style: TextStyle(
                    color: selected ? colorScheme.onPrimary : Colors.grey.shade700,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDescription(Product product, ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _showFullDescription(context, product.description, theme),
          child: Row(
            children: [
              Text('Description', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('Read more', style: TextStyle(fontSize: 12, color: colorScheme.primary)),
              Icon(Icons.chevron_right, size: 16, color: colorScheme.primary),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600, height: 1.5),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _showFullDescription(BuildContext context, String description, ThemeData theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              Text('Description', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text(description, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6, color: Colors.grey.shade700)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewButton(BuildContext context, Product product, ColorScheme colorScheme) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          final auth = context.read<AuthProvider>();
          if (!auth.isLoggedIn) {
            requireAuth(context, () {
              showAddReviewSheet(context, product.id);
            });
            return;
          }
          showAddReviewSheet(context, product.id);
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: const BorderSide(color: Color(0xFF00BCD4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...List.generate(5, (i) => Icon(Icons.star, size: 16, color: Colors.amber, fill: 0)),
            const SizedBox(width: 8),
            Text('Rate & Review Product', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedProducts(BuildContext context, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Similar Products', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Scaffold())),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 270,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _relatedProducts.length,
            itemBuilder: (context, index) {
              final related = _relatedProducts[index];
              return SizedBox(
                width: 160,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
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
    );
  }

  Widget _buildBottomBar(ColorScheme colorScheme, ThemeData theme) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 10, offset: const Offset(0, -3))],
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(
                  context.watch<WishlistProvider>().isInWishlist(_product.id) ? Icons.favorite : Icons.favorite_border,
                  color: context.watch<WishlistProvider>().isInWishlist(_product.id) ? colorScheme.error : colorScheme.onSurface,
                ),
                onPressed: () {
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
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => _handleBuyNow(context),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: _addedToCart ? Colors.green : colorScheme.primary),
                          foregroundColor: _addedToCart ? Colors.green : colorScheme.primary,
                        ),
                        child: Text(_addedToCart ? 'Buy Now' : 'Buy Now', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: () => _handleAddToCart(context),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: _addedToCart ? Colors.green : colorScheme.primary,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_addedToCart ? Icons.check : Icons.add_shopping_cart, size: 18),
                            const SizedBox(width: 6),
                            Text(_addedToCart ? 'Go to Cart' : 'Add to Cart', style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}
