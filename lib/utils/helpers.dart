import 'package:intl/intl.dart';
import '../models/app_locale.dart';
import '../data/locales.dart';

String formatCurrency(double amount, {String currency = 'NPR'}) {
  final symbol = _currencySymbol(currency);
  final format = NumberFormat.currency(symbol: symbol, decimalDigits: 2);
  return format.format(amount);
}

String _currencySymbol(String code) {
  final currencies = AppLocales.currencies;
  for (final c in currencies) {
    if (c.code == code) return c.symbol;
  }
  return code == 'NPR' ? 'Rs.' : '\$';
}

String formatAmount(double amount, CurrencyInfo currency) {
  final format = NumberFormat.currency(symbol: currency.symbol, decimalDigits: 2);
  return format.format(amount);
}

String localeFormatCurrency(double amount, LocaleInfo locale) {
  return formatAmount(amount, locale.currency);
}

String formatDate(DateTime date) {
  final format = DateFormat('MMM dd, yyyy');
  return format.format(date);
}

String timeAgo(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inDays > 365) return '${diff.inDays ~/ 365}y ago';
  if (diff.inDays > 30) return '${diff.inDays ~/ 30}mo ago';
  if (diff.inDays > 0) return '${diff.inDays}d ago';
  if (diff.inHours > 0) return '${diff.inHours}h ago';
  if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
  return 'Just now';
}
