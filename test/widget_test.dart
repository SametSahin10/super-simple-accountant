import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats USD amount cleanly', () {
      const locale = Locale('en', 'US');

      final formatter = CurrencyFormatter(
        locale: locale,
        currencyFormatter: NumberFormat.simpleCurrency(
          locale: locale.toString(),
        ),
      );

      expect(formatter.format(42.5), '\$42.50');
    });

    test('replaces TL with Turkish lira symbol when enabled', () {
      const locale = Locale('tr', 'TR');

      final formatter = CurrencyFormatter(
        locale: locale,
        currencyFormatter: NumberFormat.simpleCurrency(
          locale: locale.toString(),
          name: 'TL',
        ),
      );

      expect(formatter.format(100), contains('₺'));
    });
  });

  testWidgets('AppLocalizations loads English title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            return Text(AppLocalizations.of(context)!.appTitle);
          },
        ),
      ),
    );

    expect(find.text('Super Simple Accountant'), findsOneWidget);
  });
}
