import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/models/app_preferences.dart';

part 'app_preferences_notifier.g.dart';

@Riverpod(keepAlive: true)
class AppPreferencesNotifier extends _$AppPreferencesNotifier {
  static const String currencyCodeKey = 'preferred_currency_code';
  static const String themeModeKey = 'preferred_theme_mode';

  @override
  AppPreferences build() {
    _loadSavedPreferences();
    return const AppPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    if (!ref.mounted) return;

    final savedCurrency = prefs.getString(currencyCodeKey);
    final savedThemeName = prefs.getString(themeModeKey);

    state = AppPreferences(
      currencyCode:
          (savedCurrency != null && savedCurrency.isNotEmpty)
              ? savedCurrency
              : null,
      themeMode: _parseThemeMode(savedThemeName),
    );
  }

  Future<void> setCurrencyCode(String? code) async {
    final prefs = await SharedPreferences.getInstance();

    if (code == null || code.isEmpty) {
      await prefs.remove(currencyCodeKey);
      state = state.copyWith(clearCurrencyCode: true);
      return;
    }

    await prefs.setString(currencyCodeKey, code);
    state = state.copyWith(currencyCode: code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeKey, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  ThemeMode _parseThemeMode(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
