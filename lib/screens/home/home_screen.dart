import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/company_provider.dart';
import '../../services/home_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/banner_carousel.dart';
import '../shop/shop_screen.dart';
import '../shop/product_detail_screen.dart';
import '../../models/product.dart';
import '../more/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeService _homeService = HomeService();

  bool _isLoading = true;
  String? _error;

  List<Product> _popular = [];
  List<Product> _trending = [];
  List<Product> _lowest = [];
  List<Product> _deal = [];
  List<Map<String, dynamic>> _heroBanners = [];
  List<Map<String, dynamic>> _dealBanners = [];
  List<Map<String, dynamic>> _bottomBanners = [];
  List<Map<String, dynamic>> _menu = [];
  List<Map<String, dynamic>> _categoryProducts = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CompanyProvider>().fetchCompanyInfo();
      context.read<CategoryProvider>().fetchCategories();
      _fetchHome();
    });
  }

  Future<void> _fetchHome() async {
    setState(() => _isLoading = true);
    try {
      final home = await _homeService.getHomeData();

      _heroBanners = _homeService.getHeroBanners(home);
      _dealBanners = _homeService.getDealBanners(home);
      _bottomBanners = _homeService.getBottomBanners(home);
      _menu = _homeService.getMenu(home);
      _categoryProducts = _homeService.getCategoryProducts(home);

      _popular = _homeService.parseProducts(home['products'] as List<dynamic>?);
      _trending = _homeService.parseProducts(home['tranding_products'] as List<dynamic>?);
      _lowest = _homeService.parseProducts(home['lowestpriceproducts'] as List<dynamic>?);
      _deal = _homeService.parseProducts(home['deal_products'] as List<dynamic>?);
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: _isLoading
          ? CustomScrollView(
              slivers: [
                _buildSliverAppBar(theme, colorScheme),
                SliverToBoxAdapter(child: _buildSearchBar(context, theme, colorScheme)),
                SliverToBoxAdapter(child: _buildCategoryGrid(context, theme, colorScheme)),
                const SliverToBoxAdapter(child: BannerSkeleton()),
                const SliverToBoxAdapter(child: ProductCardSkeletonList()),
                const SliverToBoxAdapter(child: ProductCardSkeletonList()),
              ],
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Failed to load', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(_error!, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _fetchHome, child: const Text('Retry')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchHome,
                  child: CustomScrollView(
                    slivers: [
                      _buildSliverAppBar(theme, colorScheme),
                      SliverToBoxAdapter(child: _buildSearchBar(context, theme, colorScheme)),
                      SliverToBoxAdapter(child: _buildCategoryGrid(context, theme, colorScheme)),
                      if (_heroBanners.isNotEmpty) SliverToBoxAdapter(child: BannerCarousel(banners: _heroBanners, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())))),
                      if (_deal.isNotEmpty) _buildProductSection('Deal of the Day', _deal, context, theme, colorScheme, isDeal: true),
                      if (_popular.isNotEmpty) _buildProductSection('Popular Products', _popular, context, theme, colorScheme),
                      if (_dealBanners.isNotEmpty) SliverToBoxAdapter(child: BannerCarousel(banners: _dealBanners, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())))),
                      if (_trending.isNotEmpty) _buildProductSection('Trending Now', _trending, context, theme, colorScheme),
                      if (_lowest.isNotEmpty) _buildProductSection('Lowest Price', _lowest, context, theme, colorScheme),
                      ..._buildCategorySections(context, theme, colorScheme),
                      if (_bottomBanners.isNotEmpty) SliverToBoxAdapter(child: BannerCarousel(banners: _bottomBanners, height: 120, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())))),
                      _buildFooterMenu(theme, colorScheme),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSliverAppBar(ThemeData theme, ColorScheme colorScheme) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 52,
      toolbarHeight: 52,
      backgroundColor: colorScheme.surface,
      title: Consumer<CompanyProvider>(
        builder: (context, company, _) {
          if (company.hasLogo) {
            return Image.network(company.logoUrl, height: 32, fit: BoxFit.contain, errorBuilder: (_, _, _) => _buildLogoTitle(theme));
          }
          return _buildLogoTitle(theme);
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        ),
      ],
    );
  }

  Widget _buildLogoTitle(ThemeData theme) {
    return Image.asset('assets/images/logo.png', height: 32, fit: BoxFit.contain);
  }

  Widget _buildSearchBar(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Material(
        elevation: 0,
        borderRadius: BorderRadius.circular(12),
        color: colorScheme.surfaceContainerHighest,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.search, color: colorScheme.onSurfaceVariant, size: 20),
                const SizedBox(width: 12),
                Text('Search products...', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForCategory(String name) {
    switch (name.toLowerCase()) {
      case 'electronics':
      case 'gadgets':
        return Icons.devices;
      case 'fashion':
      case 'clothing':
        return Icons.checkroom;
      case 'home':
      case 'furniture':
        return Icons.chair;
      case 'beauty':
      case 'cosmetics':
        return Icons.spa;
      case 'groceries':
      case 'food':
        return Icons.shopping_basket;
      case 'toys':
      case 'games':
        return Icons.sports_esports;
      case 'sports':
        return Icons.sports_soccer;
      case 'jewelry':
        return Icons.diamond;
      case 'bags':
      case 'handbags':
        return Icons.shopping_bag;
      default:
        return Icons.category;
    }
  }

  Widget _buildCategoryGrid(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    final categories = context.watch<CategoryProvider>().categories;
    if (categories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];
          return _CategoryItem(
            imageUrl: category.image,
            icon: _iconForCategory(category.name),
            label: category.name,
            colorScheme: colorScheme,
            onTap: () {
              context.read<ProductProvider>().setCategory(category);
              context.read<ProductProvider>().fetchProducts(categoryId: category.id);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
            },
          );
        },
      ),
    );
  }

  List<Widget> _buildCategorySections(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    final widgets = <Widget>[];
    for (final cat in _categoryProducts) {
      final products = _homeService.parseProducts(cat['products'] as List<dynamic>?);
      if (products.isEmpty) continue;
      final catImage = cat['image'] is String
          ? cat['image'] as String
          : (cat['category_image'] is String ? cat['category_image'] as String : null);
      widgets.add(
        _buildProductSection(
          cat['name'] is String ? cat['name'] as String : 'Products',
          products,
          context,
          theme,
          colorScheme,
          imageUrl: catImage,
        ),
      );
    }
    return widgets;
  }

  Widget _buildProductSection(String title, List<Product> products, BuildContext context, ThemeData theme, ColorScheme colorScheme, {bool isDeal = false, String? imageUrl}) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (isDeal)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(color: colorScheme.error, borderRadius: BorderRadius.circular(4)),
                        child: Text('DEAL', style: TextStyle(color: colorScheme.onError, fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    if (imageUrl != null && imageUrl.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(imageUrl, width: 28, height: 28, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
                        ),
                      ),
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
                  child: Text('View All', style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 280,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return SizedBox(
                  width: 165,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ProductCard(
                      product: product,
                      isInWishlist: context.watch<WishlistProvider>().isInWishlist(product.id),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: product),
                      )),
                      onWishlistTap: () => context.read<WishlistProvider>().toggleWishlist(product),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterMenu(ThemeData theme, ColorScheme colorScheme) {
    if (_menu.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        color: colorScheme.surfaceContainerHighest,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Categories', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _menu.map((item) {
                final name = item['name'] is String ? item['name'] as String : '';
                final image = item['image'] is String ? item['image'] as String : null;
                final itemIcon = image != null && image.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(image, width: 18, height: 18, fit: BoxFit.cover, errorBuilder: (_, _, _) => Icon(_iconForCategory(name), size: 16, color: colorScheme.primary)),
                      )
                    : Icon(_iconForCategory(name), size: 16, color: colorScheme.primary);
                return InkWell(
                  onTap: () {
                    final category = context.read<CategoryProvider>().getCategoryByName(name);
                    if (category != null) {
                      context.read<ProductProvider>().setCategory(category);
                      context.read<ProductProvider>().fetchProducts(categoryId: category.id);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
                    }
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        itemIcon,
                        const SizedBox(width: 6),
                        Text(name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '© Aariva • All rights reserved',
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String? imageUrl;
  final IconData icon;
  final String label;
  final ColorScheme colorScheme;
  final VoidCallback onTap;

  const _CategoryItem({
    this.imageUrl,
    required this.icon,
    required this.label,
    required this.colorScheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(imageUrl!, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_, _, _) => Icon(icon, color: colorScheme.onPrimaryContainer, size: 26)),
                  )
                : Icon(icon, color: colorScheme.onPrimaryContainer, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: colorScheme.onSurface), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
