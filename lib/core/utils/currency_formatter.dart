import 'package:intl/intl.dart';
import '../constants/app_currencies.dart';

class CurrencyFormatter {
  static final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _compactFormat = NumberFormat.compact(locale: 'en_US');

  static String format(double amount, {String? currencyCode, bool showSymbol = true}) {
    final formattedNumber = _numberFormat.format(amount);
    if (!showSymbol) return formattedNumber;

    final currency = currencyCode != null
        ? AppCurrencies.fromCode(currencyCode)
        : AppCurrencies.defaultCurrency;

    return '$formattedNumber ${currency.symbolAr}';
  }

  static String formatCompact(double amount, {String? currencyCode, bool showSymbol = true}) {
    final compact = _compactFormat.format(amount);
    if (!showSymbol) return compact;

    final currency = currencyCode != null
        ? AppCurrencies.fromCode(currencyCode)
        : AppCurrencies.defaultCurrency;

    return '$compact ${currency.symbolAr}';
  }
}

