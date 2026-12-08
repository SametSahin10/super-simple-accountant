import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/data_sources/entry_local_data_source.dart';
import 'package:super_simple_accountant/data_sources/entry_remote_data_source.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/receipt/receipt_analysis_result.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/repositories/entry_repository.dart';
import 'package:super_simple_accountant/screens/receipt_confirmation_screen.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/state/selected_month_notifier.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

class _MockLocalDataSource extends Mock implements EntryLocalDataSource {}

class _MockRemoteDataSource extends Mock implements EntryRemoteDataSource {}

class _MockConnectivityService extends Mock implements ConnectivityService {}

class _FakeEntry extends Fake implements Entry {}

class _StubEntitlementNotifier extends EntitlementNotifier {
  @override
  Entitlement build() => Entitlement.standard;
}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeEntry());
  });

  group('ReceiptAnalysisResult.fromDynamicMap', () {
    test('parses ISO date, items, category, and quota remaining', () {
      final result = ReceiptAnalysisResult.fromDynamicMap({
        'merchant': 'Trader Joe\'s',
        'location': 'San Francisco, CA',
        'date': '2026-12-01',
        'category': {'id': 1, 'name': 'Food & Drinks'},
        'currencyCode': 'USD',
        'items': [
          {'name': 'Cold Brew', 'price': 4.99},
          {'name': 'Salad Bowl', 'price': 8.50},
        ],
        'total': 13.49,
        'quota': {'remaining': 3, 'limit': 5, 'isPlus': false},
      });

      expect(result.merchant, 'Trader Joe\'s');
      expect(result.date.year, 2026);
      expect(result.date.month, 12);
      expect(result.date.day, 1);
      expect(result.category.id, 1);
      expect(result.items.length, 2);
      expect(result.total, 13.49);
      expect(result.remainingFreeActions, 3);
      expect(result.previewGated, isFalse);
    });

    test('parses previewGated true for receipt and voice results', () {
      final receiptResult = ReceiptAnalysisResult.fromDynamicMap({
        'merchant': 'Blue Bottle',
        'date': '2026-12-08',
        'category': {'id': 1, 'name': 'Food & Drinks'},
        'currencyCode': 'USD',
        'items': const [],
        'total': 6.25,
        'quota': {
          'remaining': 0,
          'limit': 5,
          'isPlus': false,
          'previewGated': true,
        },
      });

      final voiceResult = VoiceParseResult.fromMap({
        'transcript': 'coffee 5 dollars',
        'entries': [
          {
            'amount': 5.0,
            'type': 'expense',
            'description': 'Coffee',
            'categoryId': 1,
            'date': '2026-12-08',
          },
        ],
        'quota': {
          'remaining': 0,
          'limit': 5,
          'isPlus': false,
          'previewGated': true,
        },
      });

      expect(receiptResult.remainingFreeActions, 0);
      expect(receiptResult.previewGated, isTrue);
      expect(voiceResult.remainingFreeActions, 0);
      expect(voiceResult.previewGated, isTrue);
    });
  });

  group('ReceiptConfirmationScreen', () {
    late _MockLocalDataSource mockLocal;
    late _MockRemoteDataSource mockRemote;
    late _MockConnectivityService mockConnectivity;

    setUp(() async {
      await getIt.reset();
      mockLocal = _MockLocalDataSource();
      mockRemote = _MockRemoteDataSource();
      mockConnectivity = _MockConnectivityService();

      when(() => mockLocal.getEntries()).thenAnswer((_) async => []);
      when(() => mockLocal.saveEntry(any())).thenAnswer((_) async {});
      when(() => mockConnectivity.hasInternetConnection())
          .thenAnswer((_) async => false);

      getIt.registerSingleton<EntryRepository>(
        EntryRepository(
          entryRemoteDataSource: mockRemote,
          entryLocalDataSource: mockLocal,
          connectivityService: mockConnectivity,
        ),
      );
    });

    tearDown(() async {
      await getIt.reset();
    });

    testWidgets(
      'pre-selects AI-detected category and saves receipt locally without login wall',
      (tester) async {
        final analysis = ReceiptAnalysisResult(
          merchant: 'Whole Foods',
          location: 'Austin, TX',
          currencyCode: 'USD',
          items: const [
            ReceiptItem(name: 'Organic Apples', price: 6.50),
            ReceiptItem(name: 'Oat Milk', price: 4.25),
          ],
          total: 10.75,
          date: DateTime(2026, 12, 2, 14, 30),
          category: Category(id: 1, name: 'Food & Drinks'),
        );

        final formatter = CurrencyFormatter(
          locale: const Locale('en', 'US'),
          currencyCode: 'USD',
          currencyFormatter: NumberFormat.simpleCurrency(
            locale: 'en_US',
            name: 'USD',
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currencyFormatterProvider.overrideWithValue(formatter),
              entitlementProvider.overrideWith(() => _StubEntitlementNotifier()),
              userStreamProvider.overrideWith((ref) => Stream.value(null)),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: ReceiptConfirmationScreen(
                receiptAnalysisResult: analysis,
                imagePath: '',
                imageInBytes: Uint8List(0),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final selectedChip = tester.widget<FilterChip>(
          find.byKey(const ValueKey('category_chip_1')),
        );
        expect(selectedChip.selected, isTrue);

        await tester.scrollUntilVisible(
          find.text('Line Items (2)'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Line Items (2)'), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('receipt_amount_field')),
          '42.85',
        );

        await tester.tap(find.byKey(const ValueKey('confirm_receipt_button')));
        await tester.pumpAndSettle();

        final captured = verify(() => mockLocal.saveEntry(captureAny())).captured;
        expect(captured.length, 1);

        final saved = captured.single as Entry;
        expect(saved.amount, -42.85);
        expect(saved.description, 'Whole Foods');
        expect(saved.category?.id, 1);
        expect(saved.source, isA<ReceiptEntrySource>());
      },
    );

    testWidgets(
      'shows Saved to Month snackbar and updates selectedMonthProvider when View tapped',
      (tester) async {
        final analysis = ReceiptAnalysisResult(
          merchant: 'Old Receipt Co',
          location: '',
          currencyCode: 'USD',
          items: const [],
          total: 25.00,
          date: DateTime(2026, 9, 15, 14, 30),
          category: Category(id: 1, name: 'Food & Drinks'),
        );

        final formatter = CurrencyFormatter(
          locale: const Locale('en', 'US'),
          currencyCode: 'USD',
          currencyFormatter: NumberFormat.simpleCurrency(
            locale: 'en_US',
            name: 'USD',
          ),
        );

        late ProviderContainer rootContainer;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currencyFormatterProvider.overrideWithValue(formatter),
              entitlementProvider.overrideWith(() => _StubEntitlementNotifier()),
              userStreamProvider.overrideWith((ref) => Stream.value(null)),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    rootContainer = ProviderScope.containerOf(context);
                    return ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReceiptConfirmationScreen(
                              receiptAnalysisResult: analysis,
                              imagePath: '',
                              imageInBytes: Uint8List(0),
                            ),
                          ),
                        );
                      },
                      child: const Text('Open'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('confirm_receipt_button')));
        await tester.pumpAndSettle();

        expect(find.text('Saved to September 2026'), findsOneWidget);
        expect(find.text('View'), findsOneWidget);

        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();

        expect(rootContainer.read(selectedMonthProvider), DateTime(2026, 9));
      },
    );
  });
}
