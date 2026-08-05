import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/refund_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/helpers.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final RefundService _refundService = RefundService();
  double _balance = 0;
  String _currency = 'NPR';
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  String _val(dynamic v) => v?.toString() ?? '';

  Future<void> _loadWallet() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final userId = context.read<AuthProvider>().userId;
      if (userId == null || userId.isEmpty) {
        setState(() {
          _isLoading = false;
          _error = 'User not logged in';
        });
        return;
      }
      final response = await _refundService.getWalletDetails(userId);
      final data = response['data'] as Map<String, dynamic>? ?? response;
      final transactionsRaw = data['transactions'] as List<dynamic>? ?? [];

      setState(() {
        _balance = (data['balance'] as num?)?.toDouble() ??
            (data['wallet_balance'] as num?)?.toDouble() ??
            (data['amount'] as num?)?.toDouble() ??
            0;
        _currency = data['currency'] as String? ?? 'NPR';
        _transactions = transactionsRaw.cast<Map<String, dynamic>>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: _buildBody(theme, colorScheme),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text('Something went wrong', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _loadWallet,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadWallet,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colorScheme.primary, colorScheme.primary.withAlpha(180)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withAlpha(60),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Wallet Balance', style: TextStyle(fontSize: 14, color: Colors.white.withAlpha(200))),
                const SizedBox(height: 8),
                Text(
                  formatCurrency(_balance, currency: _currency),
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Recent Transactions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_transactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text('No transactions yet', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
              ),
            )
          else
            ..._transactions.map((txn) {
              final txnAmount = (txn['amount'] as num?)?.toDouble() ?? 0;
              final type = _val(txn['type']).toLowerCase();
              final isCredit = type == 'credit';
              final description = _val(txn['description'] ?? txn['note'] ?? txn['reason']);
              final dateStr = _val(txn['date'] ?? txn['created_at']);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isCredit ? Colors.green.withAlpha(30) : colorScheme.errorContainer.withAlpha(80),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isCredit ? Colors.green : colorScheme.error,
                    ),
                  ),
                  title: Text(description.isNotEmpty ? description : (isCredit ? 'Credit' : 'Debit'), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: dateStr.isNotEmpty ? Text(dateStr, style: theme.textTheme.bodySmall) : null,
                  trailing: Text(
                    '${isCredit ? '+' : '-'}${formatCurrency(txnAmount, currency: _currency)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCredit ? Colors.green : colorScheme.error,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
