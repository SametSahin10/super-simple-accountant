import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  final Locale locale;
  final String? currencyCode;
  final NumberFormat currencyFormatter;

  const CurrencyFormatter({
    required this.locale,
    required this.currencyFormatter,
    this.currencyCode,
  });

  factory CurrencyFormatter.fromLocale({
    required Locale locale,
    String? currencyCode,
  }) {
    final normalizedCode =
        (currencyCode != null && currencyCode.isNotEmpty) ? currencyCode : null;

    final numberFormat = normalizedCode != null
        ? NumberFormat.simpleCurrency(
            locale: locale.toString(),
            name: normalizedCode,
          )
        : NumberFormat.simpleCurrency(locale: locale.toString());

    return CurrencyFormatter(
      locale: locale,
      currencyCode: normalizedCode,
      currencyFormatter: numberFormat,
    );
  }

  String get symbol => currencyFormatter.currencySymbol;

  String format(double netAmount, {bool replaceTurkishCurrencySymbol = true}) {
    final formattedCurrency = currencyFormatter.format(netAmount);

    final currencyIsTL = formattedCurrency.contains("TL");
    final languageIsTurkish =
        locale.languageCode == "tr" || currencyCode == 'TRY';

    if (languageIsTurkish && currencyIsTL && replaceTurkishCurrencySymbol) {
      return formattedCurrency.replaceFirst("TL", "₺");
    } else {
      return formattedCurrency;
    }
  }
}
