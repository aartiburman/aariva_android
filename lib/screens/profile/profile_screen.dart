import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/menu_provider.dart';
import '../auth/signup_screen.dart';
import '../more/my_orders_screen.dart';
import '../more/settings_screen.dart';
import '../more/addresses_screen.dart';
import '../wishlist/wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>();
    final wishlist = context.watch<WishlistProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_outline, size: 80, color: colorScheme.onSurfaceVariant),
                const SizedBox(height: 16),
                Text('Sign in to view profile', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Access your orders, wishlist & more', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen())),
                  child: const Text('Sign In / Sign Up'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  auth.user!.name[0].toUpperCase(),
                  style: TextStyle(fontSize: 24, color: colorScheme.onPrimaryContainer),
                ),
              ),
              title: Text(auth.user!.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              subtitle: Text(auth.user!.email),
              trailing: IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {},
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Orders', value: '${orders.orders.length}', icon: Icons.receipt_long, colorScheme: colorScheme)),
              Expanded(child: _StatCard(label: 'Wishlist', value: '${wishlist.itemCount}', icon: Icons.favorite, colorScheme: colorScheme)),
              Expanded(child: _StatCard(label: 'Addresses', value: '1', icon: Icons.location_on, colorScheme: colorScheme)),
            ],
          ),
          const SizedBox(height: 24),
          Text('Account', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ProfileTile(icon: Icons.receipt_long_outlined, title: 'My Orders', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyOrdersScreen()))),
                _ProfileTile(icon: Icons.favorite_outline, title: 'Wishlist', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WishlistScreen()))),
                _ProfileTile(icon: Icons.location_on_outlined, title: 'Addresses', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddressesScreen()))),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Settings', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ProfileTile(icon: Icons.settings_outlined, title: 'Settings', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                _ProfileTile(icon: Icons.info_outline, title: 'About', onTap: () {}),
                _ProfileTile(
                  icon: Icons.logout,
                  title: 'Sign Out',
                  textColor: colorScheme.error,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Sign Out'),
                        content: const Text('Are you sure you want to sign out?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                          FilledButton.icon(onPressed: () { context.read<AuthProvider>().logout(); Navigator.of(ctx).pop(); }, icon: const Icon(Icons.logout), label: const Text('Sign Out')),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('More', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Consumer<MenuProvider>(
            builder: (context, menuProvider, _) {
              if (menuProvider.menuItems.isEmpty) return const SizedBox.shrink();
              return Card(
                child: Column(
                  children: menuProvider.menuItems.map((item) => _ProfileTile(
                    icon: _iconForMenu(item.icon ?? ''),
                    title: item.title,
                    onTap: () {},
                  )).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

IconData _iconForMenu(String iconName) {
  switch (iconName.toLowerCase()) {
    case 'orders':
    case 'receipt':
      return Icons.receipt_long_outlined;
    case 'wishlist':
    case 'favorite':
      return Icons.favorite_outline;
    case 'address':
    case 'location':
      return Icons.location_on_outlined;
    case 'settings':
    case 'setting':
      return Icons.settings_outlined;
    case 'about':
    case 'info':
      return Icons.info_outline;
    case 'contact':
    case 'phone':
      return Icons.contact_phone_outlined;
    case 'help':
    case 'support':
      return Icons.help_outline;
    case 'privacy':
    case 'policy':
      return Icons.privacy_tip_outlined;
    case 'terms':
    case 'condition':
      return Icons.description_outlined;
    case 'faq':
      return Icons.quiz_outlined;
    case 'blog':
    case 'article':
      return Icons.article_outlined;
    case 'shipping':
    case 'delivery':
      return Icons.local_shipping_outlined;
    case 'payment':
    case 'card':
      return Icons.credit_card_outlined;
    case 'return':
    case 'refund':
      return Icons.replay_outlined;
    default:
      return Icons.link_outlined;
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final ColorScheme colorScheme;

  const _StatCard({required this.label, required this.value, required this.icon, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;

  const _ProfileTile({required this.icon, required this.title, required this.onTap, this.textColor});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: textColor),
      title: Text(title, style: textColor != null ? TextStyle(color: textColor) : null),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
