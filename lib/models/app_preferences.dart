import 'package:flutter/material.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String label;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
  });
}

const List<CurrencyOption> supportedCurrencies = [
  CurrencyOption(code: 'USD', symbol: '\$', label: 'US Dollar (USD)'),
  CurrencyOption(code: 'EUR', symbol: '€', label: 'Euro (EUR)'),
  CurrencyOption(code: 'GBP', symbol: '£', label: 'British Pound (GBP)'),
  CurrencyOption(code: 'CAD', symbol: 'CA\$', label: 'Canadian Dollar (CAD)'),
  CurrencyOption(code: 'AUD', symbol: 'A\$', label: 'Australian Dollar (AUD)'),
  CurrencyOption(code: 'TRY', symbol: '₺', label: 'Turkish Lira (TRY)'),
  CurrencyOption(code: 'JPY', symbol: '¥', label: 'Japanese Yen (JPY)'),
  CurrencyOption(code: 'CHF', symbol: 'CHF', label: 'Swiss Franc (CHF)'),
  CurrencyOption(code: 'INR', symbol: '₹', label: 'Indian Rupee (INR)'),
  CurrencyOption(code: 'BRL', symbol: 'R\$', label: 'Brazilian Real (BRL)'),
];

class AppPreferences {
  final String? currencyCode;
  final ThemeMode themeMode;

  const AppPreferences({
    this.currencyCode,
    this.themeMode = ThemeMode.system,
  });

  AppPreferences copyWith({
    String? currencyCode,
    bool clearCurrencyCode = false,
    ThemeMode? themeMode,
  }) {
    return AppPreferences(
      currencyCode:
          clearCurrencyCode ? null : (currencyCode ?? this.currencyCode),
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
