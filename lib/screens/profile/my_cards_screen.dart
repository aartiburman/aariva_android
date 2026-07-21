import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../providers/auth_provider.dart';

class MyCardsScreen extends StatefulWidget {
  const MyCardsScreen({super.key});

  @override
  State<MyCardsScreen> createState() => _MyCardsScreenState();
}

class _MyCardsScreenState extends State<MyCardsScreen> {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _cards = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  String _val(dynamic v) => v?.toString() ?? '';

  Future<void> _loadCards() async {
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
      final response = await _authService.getMyCard(userId);
      final List<dynamic> list = response['data'] as List<dynamic>? ??
          response['cards'] as List<dynamic>? ??
          [];
      setState(() {
        _cards = list.cast<Map<String, dynamic>>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteCard(String cardId) async {
    try {
      final userId = context.read<AuthProvider>().userId;
      if (userId == null) return;
      await _authService.deleteCard(userId, cardId);
      await _loadCards();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Card deleted'), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete card: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  void _showAddCardSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddCardSheet(
        onSaved: () {
          _loadCards();
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  String _maskedNumber(dynamic cardField) {
    final raw = _val(cardField).replaceAll(RegExp(r'\s+'), '');
    if (raw.length >= 4) {
      final last4 = raw.substring(raw.length - 4);
      return '**** **** **** $last4';
    }
    return raw;
  }

  IconData _cardIcon(dynamic typeField) {
    final type = _val(typeField).toLowerCase();
    if (type.contains('visa') || type.contains('master') || type.contains('credit')) {
      return Icons.credit_card;
    }
    return Icons.account_balance;
  }

  Color _cardColor(int index) {
    final colors = [
      [const Color(0xFF1A1A2E), const Color(0xFF16213E)],
      [const Color(0xFF0F3460), const Color(0xFF533483)],
      [const Color(0xFF2D4059), const Color(0xFFEA5455)],
      [const Color(0xFF232526), const Color(0xFF414345)],
    ];
    final c = colors[index % colors.length];
    return c[0];
  }

  Color _cardAccent(int index) {
    final accents = [
      const Color(0xFFFFB300),
      const Color(0xFFFF6B6B),
      const Color(0xFF4ECDC4),
      const Color(0xFFFFE66D),
    ];
    return accents[index % accents.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Cards')),
      body: _buildBody(theme, colorScheme),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCardSheet,
        child: const Icon(Icons.add),
      ),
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
                onPressed: _loadCards,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }
    if (_cards.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.credit_card_outlined, size: 80, color: colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text('No saved cards', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Tap + to add a new card', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadCards,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _cards.length,
        itemBuilder: (context, index) {
          final card = _cards[index];
          final id = _val(card['id']);
          final cardNumber = card['card_number'] ?? card['card_no'] ?? card['card'] ?? '';
          final holderName = card['card_holder_name'] ?? card['name'] ?? card['holder_name'] ?? '';
          final expiry = card['expiry_date'] ?? card['expiry'] ?? card['exp_date'] ?? '';
          final cardType = card['card_type'] ?? card['type'] ?? '';

          return Dismissible(
            key: Key(id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: colorScheme.error,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.delete_outline, color: colorScheme.onError, size: 28),
            ),
            confirmDismiss: (_) async {
              return await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Card'),
                  content: const Text('Are you sure you want to delete this card?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                  ],
                ),
              );
            },
            onDismissed: (_) => _deleteCard(id),
            child: Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_cardColor(index), _cardColor(index).withBlue((_cardColor(index).blue + 40).clamp(0, 255))],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(_cardIcon(cardType), color: _cardAccent(index), size: 32),
                        if (cardType.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(cardType.toUpperCase(), style: TextStyle(fontSize: 11, color: _cardAccent(index), fontWeight: FontWeight.w600, letterSpacing: 1)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _maskedNumber(cardNumber),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 2),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CARD HOLDER', style: TextStyle(fontSize: 9, color: Colors.white.withAlpha(150), letterSpacing: 1)),
                            const SizedBox(height: 4),
                            Text(holderName, style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('EXPIRES', style: TextStyle(fontSize: 9, color: Colors.white.withAlpha(150), letterSpacing: 1)),
                            const SizedBox(height: 4),
                            Text(expiry, style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddCardSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const _AddCardSheet({required this.onSaved});

  @override
  State<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<_AddCardSheet> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberCtrl = TextEditingController();
  final _holderNameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _holderNameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  String _detectCardType(String number) {
    final clean = number.replaceAll(RegExp(r'\s+'), '');
    if (clean.startsWith('4')) return 'Visa';
    if (clean.startsWith(RegExp(r'5[1-5]'))) return 'Mastercard';
    if (clean.startsWith(RegExp(r'3[47]'))) return 'Amex';
    if (clean.startsWith(RegExp(r'6(?:011|5)'))) return 'Discover';
    return 'Card';
  }

  void _formatCardNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    _cardNumberCtrl.value = TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }

  void _formatExpiry(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 2) {
      final formatted = '${digits.substring(0, digits.length.clamp(0, 2))}${digits.length > 2 ? '/${digits.substring(2, digits.length.clamp(2, 4))}' : ''}';
      _expiryCtrl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final userId = context.read<AuthProvider>().userId;
      await AuthService().updateCard({
        'user_id': userId,
        'card_number': _cardNumberCtrl.text.replaceAll(RegExp(r'\s+'), ''),
        'card_holder_name': _holderNameCtrl.text,
        'expiry_date': _expiryCtrl.text,
        'cvv': _cvvCtrl.text,
        'card_type': _detectCardType(_cardNumberCtrl.text),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Card added successfully'), behavior: SnackBarBehavior.floating),
        );
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add card: $e'), behavior: SnackBarBehavior.floating),
        );
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(left: 24, right: 24, top: 8, bottom: 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add New Card', style: theme.textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: _cardNumberCtrl,
              keyboardType: TextInputType.number,
              maxLength: 19,
              decoration: const InputDecoration(
                labelText: 'Card Number',
                prefixIcon: Icon(Icons.credit_card_outlined),
                counterText: '',
              ),
              onChanged: _formatCardNumber,
              validator: (v) => v == null || v.replaceAll(RegExp(r'\s+'), '').length < 13 ? 'Enter a valid card number' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _holderNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Card Holder Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Enter card holder name' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expiryCtrl,
                    keyboardType: TextInputType.datetime,
                    maxLength: 5,
                    decoration: const InputDecoration(
                      labelText: 'Expiry Date (MM/YY)',
                      prefixIcon: Icon(Icons.calendar_today),
                      counterText: '',
                    ),
                    onChanged: _formatExpiry,
                    validator: (v) => v == null || v.length < 5 ? 'Enter valid expiry' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _cvvCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'CVV',
                      prefixIcon: Icon(Icons.lock_outline),
                      counterText: '',
                    ),
                    validator: (v) => v == null || v.length < 3 ? 'Enter valid CVV' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Card'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
