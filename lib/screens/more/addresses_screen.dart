import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/address.dart';
import '../../providers/shipping_provider.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Address address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text('Remove "${address.fullAddress}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ShippingProvider>().deleteAddress(address.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/address-form'),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: Consumer<ShippingProvider>(
        builder: (context, shipping, _) {
          if (shipping.isLoading && shipping.addresses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (shipping.addresses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off, size: 80, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No addresses saved', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Add a delivery address to get started', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: shipping.addresses.length,
            itemBuilder: (context, index) {
              final address = shipping.addresses[index];
              final isSelected = shipping.selected?.id == address.id;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: isSelected ? BorderSide(color: colorScheme.primary, width: 1.5) : BorderSide.none,
                ),
                child: ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.location_on, color: colorScheme.onPrimaryContainer),
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(address.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      if (address.isDefault)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(8)),
                          child: Text('Default', style: TextStyle(fontSize: 10, color: colorScheme.onPrimaryContainer)),
                        ),
                      if (isSelected)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: colorScheme.primary, borderRadius: BorderRadius.circular(8)),
                          child: Text('Selected', style: TextStyle(fontSize: 10, color: colorScheme.onPrimary)),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(address.phone),
                      Text(address.fullAddress),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => Navigator.of(context).pushNamed('/address-form', arguments: {'address': address}),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, address),
                      ),
                    ],
                  ),
                  onTap: () => shipping.selectAddress(address),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
