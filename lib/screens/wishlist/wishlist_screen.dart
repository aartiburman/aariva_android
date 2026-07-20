import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/product_card.dart';
import '../shop/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: Consumer<WishlistProvider>(
        builder: (context, wishlist, _) {
          if (wishlist.itemCount == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_outline, size: 80, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('Your wishlist is empty', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Save your favorite items', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: wishlist.wishlistProducts.length,
            itemBuilder: (context, index) {
              final product = wishlist.wishlistProducts[index];
              return ProductCard(
                product: product,
                isInWishlist: true,
                showRemoveButton: true,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: product),
                )),
                onWishlistTap: () => wishlist.toggleWishlist(product),
              );
            },
          );
        },
      ),
    );
  }
}
