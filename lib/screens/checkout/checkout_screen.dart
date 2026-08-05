import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/shipping_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/address.dart';
import '../../models/cart_item.dart';
import '../../services/product_service.dart';
import '../../utils/helpers.dart';
import '../../screens/app_shell.dart';
import '../../widgets/login_prompt_sheet.dart';

class CheckoutScreen extends StatefulWidget {
  final CartItem? buyNowItem;
  final String? size;
  final String? color;

  const CheckoutScreen({super.key, this.buyNowItem, this.size, this.color});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isPlacing = false;
  final _couponController = TextEditingController();
  String? _appliedCouponCode;
  double _couponDiscount = 0;
  bool _isApplyingCoupon = false;

  List<CartItem> get _cartItems {
    if (widget.buyNowItem != null) return [widget.buyNowItem!];
    return context.read<CartProvider>().items;
  }

  double get _subtotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get _shipping => _subtotal > 100 ? 0 : 9.99;
  double get _total => (_subtotal + _shipping - _couponDiscount).clamp(0, double.infinity);

  Future<void> _placeOrder(Address address) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      requireAuth(context, () => _placeOrder(address));
      return;
    }
    setState(() => _isPlacing = true);
    final orders = context.read<OrderProvider>();
    final email = auth.user?.email ?? '';
    final ok = widget.buyNowItem != null
        ? await orders.buyNow(address, widget.buyNowItem!, email: email)
        : await orders.placeOrder(address, 'COD', _cartItems, email: email);

    if (!mounted) return;
    setState(() => _isPlacing = false);

    if (ok) {
      if (widget.buyNowItem == null) {
        await context.read<CartProvider>().clear();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Order placed successfully!'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppShell()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orders.error ?? 'Failed to place order'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) return;
    setState(() => _isApplyingCoupon = true);
    try {
      final userId = context.read<AuthProvider>().userId ?? '';
      final ip = '0.0.0.0';
      final response = await ProductService().applyCoupon(userId, code, ip);
      final discount = (response['discount'] as num?)?.toDouble() ??
          (response['data'] is Map ? (response['data'] as Map)['discount'] as num? : null)?.toDouble() ??
          0;
      if (discount > 0) {
        setState(() {
          _appliedCouponCode = code;
          _couponDiscount = discount;
          _couponController.clear();
          _isApplyingCoupon = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Coupon applied! You saved ${formatCurrency(discount)}'), behavior: SnackBarBehavior.floating),
          );
        }
      } else {
        setState(() => _isApplyingCoupon = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid or expired coupon'), behavior: SnackBarBehavior.floating),
          );
        }
      }
    } catch (e) {
      setState(() => _isApplyingCoupon = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to apply coupon: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  void _removeCoupon() {
    setState(() {
      _appliedCouponCode = null;
      _couponDiscount = 0;
    });
  }

  void _openAddressPicker() {
    final shipping = context.read<ShippingProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddressPickerSheet(
        selected: shipping.selected,
        onSelect: (address) {
          shipping.selectAddress(address);
          Navigator.of(ctx).pop();
        },
        onAdd: () => Navigator.of(ctx).popAndPushNamed('/address-form'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final shipping = context.watch<ShippingProvider>();
    final address = shipping.selected;
    final title = widget.buyNowItem != null ? 'Buy Now' : 'Checkout';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Shipping Address', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (address != null)
            Card(
              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.location_on, color: colorScheme.onPrimaryContainer),
                ),
                title: Text(address.name),
                subtitle: Text('${address.phone}\n${address.fullAddress}'),
                isThreeLine: true,
                trailing: TextButton(
                  onPressed: _openAddressPicker,
                  child: const Text('Change'),
                ),
              ),
            )
          else
            Card(
              color: colorScheme.errorContainer.withAlpha(40),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('No shipping address', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Please add a delivery address to continue.', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed('/address-form'),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Address'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Payment Method', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.money, color: colorScheme.onPrimaryContainer),
              ),
              title: const Text('Cash on Delivery (COD)'),
              subtitle: const Text('Pay when you receive'),
              trailing: Icon(Icons.check_circle, color: colorScheme.primary),
            ),
          ),
          // Note: Add more payment methods (eWallet, Card) via API when available.
          // API: GET /get-payment-methods
          // Expected response: { "data": [{"id": "cod", "name": "Cash on Delivery"}, {"id": "esewa", "name": "eSewa"}] }
          const SizedBox(height: 24),
          Text('Apply Coupon', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _appliedCouponCode != null
                  ? Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green, size: 20),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(_appliedCouponCode!, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 8),
                              Text('(${formatCurrency(_couponDiscount)} off)', style: TextStyle(fontSize: 12, color: Colors.green)),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _removeCoupon,
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('Remove'),
                          style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _couponController,
                            decoration: const InputDecoration(
                              hintText: 'Enter coupon code',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              isDense: true,
                            ),
                            textCapitalization: TextCapitalization.characters,
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: _isApplyingCoupon ? null : _applyCoupon,
                          child: _isApplyingCoupon
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Apply'),
                        ),
                      ],
                    ),
            ),
          ),
          if (_appliedCouponCode != null) ...[
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _CheckoutRow(label: 'Coupon Discount', amount: -_couponDiscount, theme: theme),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text('Order Summary', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _CheckoutRow(label: 'Items (${_cartItems.fold(0, (s, i) => s + i.quantity)})', amount: _subtotal, theme: theme),
                  const SizedBox(height: 8),
                  _CheckoutRow(label: 'Shipping', amount: _shipping, theme: theme),
                  const Divider(height: 24),
                  _CheckoutRow(label: 'Total', amount: _total, theme: theme, isBold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: (address != null && !_isPlacing) ? () => _placeOrder(address) : null,
              child: _isPlacing
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text(widget.buyNowItem != null ? 'Place Order' : 'Place Order', style: const TextStyle(fontSize: 16)),
            ),
          ),
          if (address == null)
            const SizedBox.shrink()
          else
            const SizedBox(height: 1),
        ],
      ),
    );
  }
}

class _CheckoutRow extends StatelessWidget {
  final String label;
  final double amount;
  final ThemeData theme;
  final bool isBold;

  const _CheckoutRow({required this.label, required this.amount, required this.theme, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: isBold ? FontWeight.bold : null)),
        Text(
          formatCurrency(amount),
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: isBold ? FontWeight.bold : null),
        ),
      ],
    );
  }
}

class _AddressPickerSheet extends StatelessWidget {
  final Address? selected;
  final ValueChanged<Address> onSelect;
  final VoidCallback onAdd;

  const _AddressPickerSheet({required this.selected, required this.onSelect, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final shipping = context.watch<ShippingProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Address', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...shipping.addresses.map((address) => RadioListTile<Address>(
                  value: address,
                  groupValue: selected,
                  onChanged: (value) => onSelect(value!),
                  title: Row(
                    children: [
                      Text(address.name),
                      if (address.isDefault)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(8)),
                          child: Text('Default', style: TextStyle(fontSize: 10, color: colorScheme.onPrimaryContainer)),
                        ),
                    ],
                  ),
                  subtitle: Text('${address.phone}\n${address.fullAddress}'),
                  isThreeLine: true,
                )),
            if (shipping.addresses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('No saved addresses yet.', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add New Address'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
