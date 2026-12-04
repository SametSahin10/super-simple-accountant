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
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/repositories/entry_repository.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/widgets/voice/voice_confirmation_sheet.dart';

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

  group('VoiceParseResult.fromMap', () {
    test('parses multiple entries with fallback for invalid category/date', () {
      final result = VoiceParseResult.fromMap({
        'transcript': '18.50 lunch at Sweetgreen and 2500 salary',
        'quota': {'remaining': 4, 'limit': 5, 'isPlus': false},
        'entries': [
          {
            'amount': 18.50,
            'type': 'expense',
            'description': 'Sweetgreen lunch',
            'categoryId': 1,
            'date': '2026-12-03',
          },
          {
            'amount': 2500,
            'type': 'income',
            'description': 'Salary',
            'categoryId': 99,
            'date': 'bad-date',
          },
          {
            'amount': 0,
            'type': 'expense',
            'description': 'Ignored zero',
            'categoryId': 2,
            'date': '2026-12-03',
          },
        ],
      });

      expect(result.transcript, '18.50 lunch at Sweetgreen and 2500 salary');
      expect(result.remainingFreeActions, 4);
      expect(result.entries.length, 2);

      expect(result.entries[0].amount, 18.50);
      expect(result.entries[0].isExpense, isTrue);
      expect(result.entries[0].categoryId, 1);
      expect(result.entries[0].date.year, 2026);
      expect(result.entries[0].date.month, 12);
      expect(result.entries[0].date.day, 3);

      expect(result.entries[1].amount, 2500.0);
      expect(result.entries[1].isExpense, isFalse);
      expect(result.entries[1].categoryId, 7);
    });
  });

  group('AiQuotaNotifier', () {
    test('persists remaining free AI actions in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(aiQuotaProvider), AiQuotaNotifier.defaultFreeLimit);

      await container.read(aiQuotaProvider.notifier).setRemaining(3);
      expect(container.read(aiQuotaProvider), 3);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(AiQuotaNotifier.remainingKey), 3);
    });
  });

  group('VoiceConfirmationSheet', () {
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

    testWidgets('edits, removes a draft, and saves remaining entries locally',
        (tester) async {
      final parseResult = VoiceParseResult(
        transcript: '18.50 lunch and 4.50 coffee',
        remainingFreeActions: 4,
        entries: [
          ParsedVoiceEntry(
            amount: 18.50,
            isExpense: true,
            description: 'Lunch',
            categoryId: 1,
            date: DateTime(2026, 12, 4),
          ),
          ParsedVoiceEntry(
            amount: 4.50,
            isExpense: true,
            description: 'Coffee',
            categoryId: 1,
            date: DateTime(2026, 12, 4),
          ),
        ],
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
            home: Scaffold(
              body: VoiceConfirmationSheet(result: parseResult),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Review 2 Voice Entries'), findsOneWidget);
      expect(find.text('Save All (2)'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('voice_amount_field_0')),
        '21.00',
      );
      await tester.tap(find.byKey(const ValueKey('remove_voice_draft_1')));
      await tester.pumpAndSettle();

      expect(find.text('Save Entry'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('save_all_voice_entries_button')),
      );
      await tester.pumpAndSettle();

      final captured = verify(() => mockLocal.saveEntry(captureAny())).captured;
      expect(captured.length, 1);

      final saved = captured.single as Entry;
      expect(saved.amount, -21.0);
      expect(saved.description, 'Lunch');
      expect(saved.source, isA<VoiceEntrySource>());
    });
  });
}
