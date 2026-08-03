import 'package:flutter/material.dart';
import 'home/home_screen.dart';
import '../screens/shop/shop_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';
import '../screens/profile/profile_screen.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../providers/menu_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/shipping_provider.dart';
import '../providers/attendance_provider.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userId = auth.userId;
      if (userId != null && userId.isNotEmpty) {
        context.read<CartProvider>().setUserId(userId);
        context.read<OrderProvider>().setUserId(userId);
        context.read<ShippingProvider>().setUserId(userId);
        context.read<CartProvider>().fetchCart();
        context.read<ShippingProvider>().fetchAddresses();
      }
      final employeeId = auth.employeeId;
      if (employeeId != null && employeeId.isNotEmpty) {
        context.read<AttendanceProvider>().setEmployeeId(employeeId);
      }
      context.read<MenuProvider>().fetchMenu();
    });
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const ShopScreen(),
    const CartScreen(),
    const WishlistScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final wishlistProvider = context.watch<WishlistProvider>();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        height: 65,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Shop'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartProvider.totalItemsCount > 0,
              label: Text('${cartProvider.totalItemsCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartProvider.totalItemsCount > 0,
              label: Text('${cartProvider.totalItemsCount}'),
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: wishlistProvider.itemCount > 0,
              label: Text('${wishlistProvider.itemCount}'),
              child: const Icon(Icons.favorite_outline),
            ),
            selectedIcon: Badge(
              isLabelVisible: wishlistProvider.itemCount > 0,
              label: Text('${wishlistProvider.itemCount}'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Wishlist',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
