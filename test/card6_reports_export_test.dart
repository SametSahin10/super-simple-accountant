import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/category_spend.dart';
import 'package:super_simple_accountant/models/entries_state_model.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/screens/reports_screen.dart';
import 'package:super_simple_accountant/services/csv_creator_service.dart';
import 'package:super_simple_accountant/services/pdf_creator_service.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

class _StubEntriesStateNotifier extends EntriesStateNotifier {
  final List<Entry> seedEntries;

  _StubEntriesStateNotifier(this.seedEntries);

  @override
  EntriesStateModel build() {
    return EntriesStateModel(
      entries: seedEntries,
      widgetState: WidgetState.loaded,
      isSyncing: false,
    );
  }
}

void main() {

  final usdFormatter = CurrencyFormatter(
    locale: const Locale('en', 'US'),
    currencyCode: 'USD',
    currencyFormatter: NumberFormat.simpleCurrency(
      locale: 'en_US',
      name: 'USD',
    ),
  );

  group('PdfCreatorService', () {
    test('creates multi-page PDF without overflowing for 60 entries', () async {
      final entries = List.generate(60, (index) {
        return Entry(
          id: 'pdf-$index',
          amount: index.isEven ? -(10.0 + index) : (50.0 + index),
          createdAt: DateTime(2026, 12, 4).subtract(Duration(hours: index)),
          description: 'Transaction #$index',
          category: Category(id: (index % 7) + 1, name: 'Category'),
        );
      });

      final service = PdfCreatorService(currencyFormatter: usdFormatter);
      final bytes = await service.createPdf(entries);

      expect(bytes.length, greaterThan(500));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });

  group('CsvCreatorService', () {
    test('escapes commas and quotes cleanly', () {
      final entries = [
        Entry(
          id: 'csv-1',
          amount: -18.5,
          createdAt: DateTime(2026, 12, 4, 12, 30),
          description: 'Lunch, "Sweetgreen" salad',
          category: Category(id: 1, name: 'Food & Drinks'),
        ),
        Entry(
          id: 'csv-2',
          amount: 2500.0,
          createdAt: DateTime(2026, 12, 3, 9, 0),
          description: 'Monthly Salary',
          category: Category(id: 7, name: 'Other'),
        ),
      ];

      final csv = const CsvCreatorService().createCsvString(entries);

      expect(csv, contains('Date,Type,Category,Description,Amount'));
      expect(
        csv,
        contains('"Lunch, ""Sweetgreen"" salad",-18.50'),
      );
      expect(csv, contains('Income,Other,Monthly Salary,2500.00'));
    });
  });

  group('buildCategoryBreakdown', () {
    test('ranks expense categories descending with percentages', () {
      final entries = [
        Entry(
          id: '1',
          amount: -75.0,
          createdAt: DateTime(2026, 12, 4),
          category: Category(id: 1, name: 'Food & Drinks'),
        ),
        Entry(
          id: '2',
          amount: -25.0,
          createdAt: DateTime(2026, 12, 4),
          category: Category(id: 3, name: 'Transport'),
        ),
        Entry(
          id: '3',
          amount: 500.0,
          createdAt: DateTime(2026, 12, 4),
          category: Category(id: 7, name: 'Other'),
        ),
      ];

      final breakdown = buildCategoryBreakdown(entries);

      expect(breakdown.length, 2);
      expect(breakdown[0].category.id, 1);
      expect(breakdown[0].percentage, closeTo(75.0, 0.01));
      expect(breakdown[1].category.id, 3);
      expect(breakdown[1].percentage, closeTo(25.0, 0.01));
    });
  });

  group('ReportsScreen & Turkish l10n', () {
    testWidgets('renders trend card, category breakdown, and export button',
        (tester) async {
      final now = DateTime.now();

      final seededEntries = [
        Entry(
          id: 'r-1',
          amount: -45.0,
          createdAt: now,
          description: 'Dinner',
          category: Category(id: 1, name: 'Food & Drinks'),
        ),
        Entry(
          id: 'r-2',
          amount: 300.0,
          createdAt: now,
          description: 'Bonus',
          category: Category(id: 7, name: 'Other'),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currencyFormatterProvider.overrideWithValue(usdFormatter),
            entriesStateProvider.overrideWith(
              () => _StubEntriesStateNotifier(seededEntries),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ReportsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Income vs. Expenses'), findsOneWidget);
      expect(find.text('Spending by Category'), findsOneWidget);
      expect(find.byKey(const ValueKey('reports_export_button')), findsOneWidget);
      expect(find.text('Food & Drinks'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('loads Turkish localization cleanly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Text(
              AppLocalizations.of(context)!.categoryBreakdownTitle,
            ),
          ),
        ),
      );

      expect(find.text('Kategoriye Göre Harcama'), findsOneWidget);
    });
  });
}
