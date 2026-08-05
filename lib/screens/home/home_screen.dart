import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/company_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/home_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/banner_carousel.dart';
import '../../widgets/login_prompt_sheet.dart';
import '../shop/shop_screen.dart';
import '../shop/product_detail_screen.dart';
import '../../models/product.dart';
import '../more/notifications_screen.dart';
import '../../theme/app_theme.dart';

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
      final auth = context.read<AuthProvider>();
      final userId = auth.userId ?? '';
      final lang = auth.locale.langParam;
      final home = await _homeService.getHomeData(userId: userId, lang: lang);

      _heroBanners = _homeService.getHeroBanners(home);
      _dealBanners = _homeService.getDealBanners(home);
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
                SliverToBoxAdapter(
                  child: Container(
                    color: AppTheme.darkTeal,
                    child: Column(
                      children: [
                        _buildSearchBar(context, theme, colorScheme),
                        _buildCategoryGrid(context, theme, colorScheme),
                      ],
                    ),
                  ),
                ),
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
                      Text(_error!, style: theme.textTheme.bodySmall, textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis),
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
                      SliverToBoxAdapter(
                        child: Container(
                          color: AppTheme.darkTeal,
                          child: Column(
                            children: [
                              _buildSearchBar(context, theme, colorScheme),
                              _buildCategoryGrid(context, theme, colorScheme),
                            ],
                          ),
                        ),
                      ),
                      if (_heroBanners.isNotEmpty) SliverToBoxAdapter(child: BannerCarousel(banners: _heroBanners, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())))),
                      _buildFavoritePicks(context, theme, colorScheme),
                      if (_deal.isNotEmpty) _buildProductSection('Deal of the Day', _deal, context, theme, colorScheme, isDeal: true),
                      if (_popular.isNotEmpty) _buildProductSection('Popular Products', _popular, context, theme, colorScheme),
                      if (_dealBanners.isNotEmpty) SliverToBoxAdapter(child: BannerCarousel(banners: _dealBanners, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())))),
                      if (_trending.isNotEmpty) _buildProductSection('Trending Now', _trending, context, theme, colorScheme),
                      if (_lowest.isNotEmpty) _buildProductSection('Lowest Price', _lowest, context, theme, colorScheme),
                      ..._buildCategorySections(context, theme, colorScheme),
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
      backgroundColor: AppTheme.darkTeal,
      centerTitle: false,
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
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Consumer<AuthProvider>(
            builder: (context, auth, _) {
              if (auth.isLoggedIn) {
                final name = auth.user?.name ?? 'U';
                return CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.cyan,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.black),
                  ),
                );
              }
              return TextButton(
                onPressed: () => showLoginPrompt(context),
                child: const Text('Login', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              );
            },
          ),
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
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.cyan, width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppTheme.cyan, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text('Search products...', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70))),
                const Icon(Icons.camera_alt_outlined, color: AppTheme.cyan, size: 20),
                const SizedBox(width: 12),
                const Icon(Icons.mic_none, color: AppTheme.cyan, size: 20),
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
    if (categories.isEmpty) return const SizedBox(height: 16);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Wrap(
        spacing: 16,
        runSpacing: 20,
        alignment: WrapAlignment.spaceBetween,
        children: categories.take(8).map((category) {
          return SizedBox(
            width: (MediaQuery.of(context).size.width - 32 - 48) / 4,
            child: _CategoryItem(
              imageUrl: category.image,
              icon: _iconForCategory(category.name),
              label: category.name,
              colorScheme: colorScheme,
              onTap: () {
                context.read<ProductProvider>().setCategory(category);
                context.read<ProductProvider>().fetchProducts(categoryId: category.id);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFavoritePicks(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    final categories = context.watch<CategoryProvider>().categories;
    if (categories.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text('Your Favorite Picks', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categories.length > 5 ? 5 : categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return Container(
                  width: 140,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colorScheme.outlineVariant, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: category.image?.isNotEmpty ?? false
                              ? Image.network(category.image!, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, _, _) => Container(color: colorScheme.surfaceContainerHighest, child: Icon(_iconForCategory(category.name), color: colorScheme.onSurfaceVariant, size: 40)))
                              : Container(color: colorScheme.surfaceContainerHighest, child: Icon(_iconForCategory(category.name), color: colorScheme.onSurfaceVariant, size: 40)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(category.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 32,
                              child: FilledButton(
                                onPressed: () {
                                  context.read<ProductProvider>().setCategory(category);
                                  context.read<ProductProvider>().fetchProducts(categoryId: category.id);
                                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.darkTeal,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('View Store', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategorySections(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    final widgets = <Widget>[];
    for (final cat in _categoryProducts) {
      final allProducts = _homeService.parseProducts(cat['products'] as List<dynamic>?);
      if (allProducts.isEmpty) continue;
      final catName = cat['name'] is String ? cat['name'] as String : 'Products';
      final catImage = cat['image'] is String
          ? cat['image'] as String
          : (cat['category_image'] is String ? cat['category_image'] as String : null);
      final displayProducts = allProducts.take(9).toList();
      final hasMore = allProducts.length > 9;

      widgets.add(
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Row(
                  children: [
                    if (catImage != null && catImage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(catImage, width: 28, height: 28, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
                        ),
                      ),
                    Flexible(
                      child: Text(catName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: displayProducts.length,
                  itemBuilder: (context, index) {
                    final product = displayProducts[index];
                    return ProductCard(
                      product: product,
                      isInWishlist: context.watch<WishlistProvider>().isInWishlist(product.id),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: product),
                      )),
                      onWishlistTap: () => context.read<WishlistProvider>().toggleWishlist(product),
                    );
                  },
                ),
              ),
              if (hasMore)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Center(
                    child: OutlinedButton(
                      onPressed: () {
                        final category = context.read<CategoryProvider>().getCategoryByName(catName);
                        if (category != null) {
                          context.read<ProductProvider>().setCategory(category);
                          context.read<ProductProvider>().fetchProducts(categoryId: category.id);
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text('View More', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
            ],
          ),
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
          Icon(icon, color: AppTheme.gold, size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
