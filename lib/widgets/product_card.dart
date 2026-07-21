import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../utils/helpers.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isInWishlist;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onAddToCart;
  final bool isHorizontal;
  final bool showRemoveButton;

  const ProductCard({
    super.key,
    required this.product,
    this.isInWishlist = false,
    this.onTap,
    this.onWishlistTap,
    this.onAddToCart,
    this.isHorizontal = false,
    this.showRemoveButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isHorizontal) return _buildHorizontalCard(theme, colorScheme);

    final hasDiscount = product.discountPercentage > 0;
    final heroTag = 'product_${product.id}';

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  Hero(
                    tag: heroTag,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.92, end: 1.0),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: Transform.scale(
                          scale: value,
                          child: CachedNetworkImage(
                            imageUrl: product.images.isNotEmpty ? product.images.first : '',
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => Container(color: colorScheme.surfaceContainerHighest),
                            errorWidget: (_, _, _) => Container(
                              color: colorScheme.surfaceContainerHighest,
                              child: Icon(Icons.image, color: colorScheme.onSurfaceVariant),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: colorScheme.error,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '-${product.discountPercentage.round()}%',
                              style: TextStyle(color: colorScheme.onError, fontSize: 11, fontWeight: FontWeight.w800),
                            ),
                          ),
                        if (product.isNew && !hasDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('NEW', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: onWishlistTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withAlpha(220),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isInWishlist ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: isInWishlist ? colorScheme.error : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _RatingRow(product: product),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatCurrency(product.price, currency: product.currency),
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (hasDiscount)
                                Text(
                                  formatCurrency(product.originalPrice, currency: product.currency),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: colorScheme.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: onAddToCart ?? onTap,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.add_shopping_cart, size: 16, color: colorScheme.onPrimary),
                          ),
                        ),
                      ],
                    ),
                    if (showRemoveButton) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onWishlistTap,
                          icon: Icon(Icons.delete_outline, size: 16, color: colorScheme.error),
                          label: Text('Remove', style: TextStyle(color: colorScheme.error)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: colorScheme.error.withAlpha(120)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalCard(ThemeData theme, ColorScheme colorScheme) {
    final hasDiscount = product.discountPercentage > 0;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: colorScheme.outlineVariant, width: 0.5)),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: product.images.isNotEmpty ? product.images.first : '',
                    width: 120,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: colorScheme.surfaceContainerHighest),
                    errorWidget: (_, _, _) => Container(color: colorScheme.surfaceContainerHighest, child: Icon(Icons.image, color: colorScheme.onSurfaceVariant)),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: colorScheme.error, borderRadius: BorderRadius.circular(4)),
                        child: Text('-${product.discountPercentage.round()}%', style: TextStyle(color: colorScheme.onError, fontSize: 9, fontWeight: FontWeight.w800)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(product.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    _RatingRow(product: product),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(formatCurrency(product.price, currency: product.currency), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary)),
                        if (hasDiscount) ...[
                          const SizedBox(width: 6),
                          Text(formatCurrency(product.originalPrice, currency: product.currency), style: theme.textTheme.bodySmall?.copyWith(decoration: TextDecoration.lineThrough, color: colorScheme.onSurfaceVariant, fontSize: 11)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                onPressed: onWishlistTap,
                icon: Icon(isInWishlist ? Icons.favorite : Icons.favorite_outline, color: isInWishlist ? colorScheme.error : colorScheme.onSurfaceVariant, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  final Product product;

  const _RatingRow({required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.green.shade700,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(product.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11)),
              const SizedBox(width: 2),
              Icon(Icons.star, size: 10, color: Colors.white, fill: 0),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '(${_formatCount(product.reviewsCount)})',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 11),
          overflow: TextOverflow.ellipsis,
        ),
        const Spacer(),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}
