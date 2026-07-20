import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final notifications = [
      {'icon': Icons.local_offer, 'title': 'Summer Sale is Live!', 'subtitle': 'Get up to 50% off on selected items', 'time': '2h ago'},
      {'icon': Icons.inventory_2, 'title': 'Order Shipped', 'subtitle': 'Your order #ORD123456 has been shipped', 'time': '1d ago'},
      {'icon': Icons.favorite, 'title': 'Price Drop Alert', 'subtitle': 'Classic White Shirt is now \$49.99', 'time': '3d ago'},
      {'icon': Icons.star, 'title': 'New Collection', 'subtitle': 'Check out our new arrivals', 'time': '5d ago'},
      {'icon': Icons.replay, 'title': 'Back in Stock', 'subtitle': 'Running Sneakers Pro is back', 'time': '1w ago'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Clear All')),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 80, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No notifications', style: theme.textTheme.titleLarge),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final n = notifications[index];
                return ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                    child: Icon(n['icon'] as IconData, color: colorScheme.onPrimaryContainer),
                  ),
                  title: Text(n['title'] as String, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text(n['subtitle'] as String),
                  trailing: Text(n['time'] as String, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                );
              },
            ),
    );
  }
}
