import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/data_sources/entry_local_data_source.dart';
import 'package:super_simple_accountant/data_sources/entry_remote_data_source.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/monthly_summary.dart';
import 'package:super_simple_accountant/repositories/entry_repository.dart';
import 'package:super_simple_accountant/screens/add_entry_screen.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/widgets/home/monthly_summary_card.dart';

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

  group('AppPreferencesNotifier', () {
    test('persists currency code and theme mode in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});

      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(appPreferencesProvider).currencyCode, isNull);
      expect(container.read(appPreferencesProvider).themeMode, ThemeMode.system);

      await container.read(appPreferencesProvider.notifier).setCurrencyCode('USD');
      await container
          .read(appPreferencesProvider.notifier)
          .setThemeMode(ThemeMode.dark);

      final updated = container.read(appPreferencesProvider);

      expect(updated.currencyCode, 'USD');
      expect(updated.themeMode, ThemeMode.dark);

      final prefs = await SharedPreferences.getInstance();

      expect(
        prefs.getString(AppPreferencesNotifier.currencyCodeKey),
        'USD',
      );
      expect(
        prefs.getString(AppPreferencesNotifier.themeModeKey),
        'dark',
      );
    });
  });

  group('MonthlySummaryCard', () {
    testWidgets('displays net balance, income, expenses and triggers month nav',
        (tester) async {
      var previousTapped = false;
      var nextTapped = false;

      final formatter = CurrencyFormatter(
        locale: const Locale('en', 'US'),
        currencyCode: 'USD',
        currencyFormatter: NumberFormat.simpleCurrency(
          locale: 'en_US',
          name: 'USD',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MonthlySummaryCard(
              selectedMonth: DateTime(2026, 11),
              summary: const MonthlySummary(income: 2500.0, expenses: 450.25),
              currencyFormatter: formatter,
              onPreviousMonth: () => previousTapped = true,
              onNextMonth: () => nextTapped = true,
              canGoNext: true,
            ),
          ),
        ),
      );

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('\$2,049.75'), findsOneWidget);
      expect(find.text('\$2,500.00'), findsOneWidget);
      expect(find.text('\$450.25'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('previous_month_button')));
      await tester.tap(find.byKey(const ValueKey('next_month_button')));

      expect(previousTapped, isTrue);
      expect(nextTapped, isTrue);
    });
  });

  group('AddEntryScreen', () {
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

    Widget wrapWithApp(Widget child) {
      final formatter = CurrencyFormatter(
        locale: const Locale('en', 'US'),
        currencyCode: 'USD',
        currencyFormatter: NumberFormat.simpleCurrency(
          locale: 'en_US',
          name: 'USD',
        ),
      );

      return ProviderScope(
        overrides: [
          currencyFormatterProvider.overrideWithValue(formatter),
          entitlementProvider.overrideWith(() => _StubEntitlementNotifier()),
          userStreamProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );
    }

    testWidgets('saves decimal expense entry locally', (tester) async {
      await tester.pumpWidget(wrapWithApp(const AddEntryScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('amount_text_field')),
        '18.50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_text_field')),
        'Sweetgreen lunch',
      );

      await tester.tap(find.byKey(const ValueKey('category_chip_1')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('save_entry_button')));
      await tester.pumpAndSettle();

      final captured = verify(() => mockLocal.saveEntry(captureAny())).captured;
      expect(captured.length, 1);

      final saved = captured.single as Entry;
      expect(saved.amount, -18.50);
      expect(saved.description, 'Sweetgreen lunch');
      expect(saved.category?.id, 1);
    });

    testWidgets('edits existing entry and toggles to income', (tester) async {
      final existing = Entry(
        id: 'existing-1',
        amount: -12.00,
        createdAt: DateTime(2026, 12, 1, 12, 0),
        description: 'Old item',
        category: Category(id: 2, name: 'Shopping'),
        source: const EntrySource.basic(),
      );

      await tester.pumpWidget(
        wrapWithApp(AddEntryScreen(existingEntry: existing)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('income_toggle_button')));
      await tester.enterText(
        find.byKey(const ValueKey('amount_text_field')),
        '42.75',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_text_field')),
        'Refund',
      );

      await tester.tap(find.byKey(const ValueKey('save_entry_button')));
      await tester.pumpAndSettle();

      final captured = verify(() => mockLocal.saveEntry(captureAny())).captured;
      expect(captured.length, 1);

      final updated = captured.single as Entry;
      expect(updated.id, 'existing-1');
      expect(updated.amount, 42.75);
      expect(updated.description, 'Refund');
    });
  });
}
