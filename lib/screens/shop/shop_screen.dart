import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../models/product.dart';
import '../../widgets/product_card.dart';
import '../../widgets/category_chip.dart';
import '../../utils/helpers.dart';
import '../cart/cart_screen.dart';
import '../../widgets/skeleton.dart';
import 'product_detail_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  ProductSort _sort = ProductSort.popularity;

  final List<Map<String, dynamic>> _sortOptions = const [
    {'value': ProductSort.popularity, 'label': 'Popularity'},
    {'value': ProductSort.priceLowToHigh, 'label': 'Price: Low to High'},
    {'value': ProductSort.priceHighToLow, 'label': 'Price: High to Low'},
    {'value': ProductSort.rating, 'label': 'Customer Rating'},
    {'value': ProductSort.newest, 'label': 'Newest First'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().fetchCategories();
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    final productProvider = context.read<ProductProvider>();
    double? minPrice = productProvider.filter.minPrice;
    double? maxPrice = productProvider.filter.maxPrice;
    double? minRating = productProvider.filter.minRating;
    final minCtrl = TextEditingController(text: minPrice?.toString() ?? '');
    final maxCtrl = TextEditingController(text: maxPrice?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
              const SizedBox(height: 8),
              Text('Price Range', style: Theme.of(ctx).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Min', hintText: '0'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: maxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Max', hintText: 'Any'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Minimum Rating', style: Theme.of(ctx).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [0.0, 3.0, 4.0, 4.5].map((r) {
                  final selected = (minRating ?? 0) == r;
                  return ChoiceChip(
                    label: Text(r == 0 ? 'All' : '${r.toString()}★ & up'),
                    selected: selected,
                    onSelected: (_) => setModal(() => minRating = r == 0 ? null : r),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        productProvider.clearFilters();
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Clear All'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        productProvider.setFilter(ProductFilter(
                          minPrice: double.tryParse(minCtrl.text),
                          maxPrice: double.tryParse(maxCtrl.text),
                          minRating: minRating,
                        ));
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productProvider = context.watch<ProductProvider>();
    final wishlistProvider = context.watch<WishlistProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Search products...', border: InputBorder.none),
                onChanged: (v) => setState(() {}),
              )
            : const Text('Shop'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchController.clear();
              });
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final categoryProvider = context.read<CategoryProvider>();
          final productProvider = context.read<ProductProvider>();
          await categoryProvider.fetchCategories();
          if (!mounted) return;
          await productProvider.fetchProducts(
                categoryId: productProvider.selectedCategory?.id,
              );
        },
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categoryProvider.categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return CategoryChip(
                    label: 'All',
                    icon: Icons.grid_view_rounded,
                    isSelected: productProvider.selectedCategory == null,
                    onTap: () {
                      productProvider.setCategory(null);
                      productProvider.fetchProducts();
                    },
                  );
                }
                final category = categoryProvider.categories[index - 1];
                return CategoryChip(
                  label: category.name,
                  icon: Icons.label_outline,
                  isSelected: productProvider.selectedCategory?.id == category.id,
                  onTap: () {
                    productProvider.setCategory(category);
                    productProvider.fetchProducts(categoryId: category.id);
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
            ),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: _openFilterSheet,
                  icon: Badge(
                    isLabelVisible: productProvider.filter.isActive,
                    child: const Icon(Icons.tune, size: 18),
                  ),
                  label: const Text('Filter'),
                ),
                const Spacer(),
                DropdownButtonHideUnderline(
                  child: DropdownButton<ProductSort>(
                    value: _sort,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sort = value);
                        context.read<ProductProvider>().setSort(value);
                      }
                    },
                    items: _sortOptions
                        .map((o) => DropdownMenuItem(
                              value: o['value'] as ProductSort,
                              child: Text('Sort: ${o['label']}', style: theme.textTheme.bodySmall),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          if (categoryProvider.isLoading || productProvider.isLoading) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Expanded(
            child: _searchController.text.isNotEmpty
                ? _buildSearchResults(theme, productProvider, wishlistProvider)
                : _buildProductGrid(theme, productProvider, wishlistProvider),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(ThemeData theme, ProductProvider productProvider, WishlistProvider wishlistProvider) {
    if (productProvider.isLoading) {
      return const ProductGridSkeleton();
    }

    final products = productProvider.products;
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('No products found', style: theme.textTheme.titleMedium),
            if (productProvider.filter.isActive || productProvider.selectedCategory != null)
              TextButton(
                onPressed: () {
                  productProvider.clearFilters();
                  productProvider.setCategory(null);
                  productProvider.fetchProducts();
                },
                child: const Text('Clear filters'),
              ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          isInWishlist: wishlistProvider.isInWishlist(product.id),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          )),
          onWishlistTap: () => wishlistProvider.toggleWishlist(product),
          onAddToCart: () {
            context.read<CartProvider>().addItem(product);
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Expanded(child: Text('${product.name} added to cart')),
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
                action: SnackBarAction(
                  label: 'View Cart',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchResults(ThemeData theme, ProductProvider productProvider, WishlistProvider wishlistProvider) {
    final query = _searchController.text;
    final results = query.isEmpty ? <Product>[] : productProvider.search(query);
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('No results found', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final product = results[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: product.images.isNotEmpty
                  ? Image.network(product.images.first, width: 60, height: 60, fit: BoxFit.cover)
                  : Container(width: 60, height: 60, color: theme.colorScheme.surfaceContainerHighest, child: const Icon(Icons.image)),
            ),
            title: Text(product.name),
            subtitle: Text(formatCurrency(product.price, currency: product.currency)),
            trailing: IconButton(
              icon: Icon(
                wishlistProvider.isInWishlist(product.id) ? Icons.favorite : Icons.favorite_outline,
                color: wishlistProvider.isInWishlist(product.id) ? theme.colorScheme.error : null,
              ),
              onPressed: () => wishlistProvider.toggleWishlist(product),
            ),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
            )),
          ),
        );
      },
    );
  }
}
