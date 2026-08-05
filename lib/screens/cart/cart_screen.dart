import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/cart_item_widget.dart';
import '../../widgets/skeleton.dart';
import '../../utils/helpers.dart';
import '../../widgets/login_prompt_sheet.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isLoading && cart.items.isEmpty) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 3,
              itemBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: ProductCardSkeleton(),
              ),
            );
          }

          if (cart.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('Your cart is empty', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Add items to get started', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Start Shopping'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return CartItemWidget(
                      item: item,
                      onRemove: () => cart.removeItem(item.product.id),
                      onQuantityChanged: (qty) => cart.updateQuantity(item.product.id, qty),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10, offset: const Offset(0, -2))],
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _SummaryRow(label: 'Subtotal', amount: cart.subtotal, colorScheme: colorScheme, theme: theme),
                      const SizedBox(height: 8),
                      _SummaryRow(label: 'Shipping', amount: cart.shipping, colorScheme: colorScheme, theme: theme),
                      const Divider(height: 24),
                      _SummaryRow(label: 'Total', amount: cart.total, colorScheme: colorScheme, theme: theme, isBold: true),
                      const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    final auth = context.read<AuthProvider>();
                    if (!auth.isLoggedIn) {
                      requireAuth(context, () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
                      });
                      return;
                    }
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
                  },
                  child: Text('Checkout - ${formatCurrency(cart.total)}', style: const TextStyle(fontSize: 16)),
                ),
              ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double amount;
  final ColorScheme colorScheme;
  final ThemeData theme;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.amount,
    required this.colorScheme,
    required this.theme,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: isBold ? FontWeight.bold : null)),
        Text(
          formatCurrency(amount),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: isBold ? FontWeight.bold : null,
            color: isBold ? colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}
