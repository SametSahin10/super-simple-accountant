import 'dart:typed_data';

import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/data_sources/entry_local_data_source.dart';
import 'package:super_simple_accountant/data_sources/entry_remote_data_source.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entries_state_model.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/receipt/receipt_analysis_result.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/repositories/entry_repository.dart';
import 'package:super_simple_accountant/screens/add_entry_screen.dart';
import 'package:super_simple_accountant/screens/receipt_confirmation_screen.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';
import 'package:super_simple_accountant/services/review_prompt_service.dart';
import 'package:super_simple_accountant/services/review_prompt_types.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/widgets/voice/voice_confirmation_sheet.dart';

class _FakeReviewGateway implements InAppReviewGateway {
  bool available = true;
  Object? isAvailableError;
  Object? requestReviewError;
  int isAvailableCallCount = 0;
  int requestReviewCallCount = 0;

  @override
  Future<bool> isAvailable() async {
    isAvailableCallCount += 1;

    if (isAvailableError != null) {
      throw isAvailableError!;
    }

    return available;
  }

  @override
  Future<void> requestReview() async {
    requestReviewCallCount += 1;

    if (requestReviewError != null) {
      throw requestReviewError!;
    }
  }
}

class _TrackedEvent {
  final String name;
  final Map<String, Object?>? properties;

  const _TrackedEvent(this.name, this.properties);
}

class _RecordingAnalyticsService implements AnalyticsService {
  final List<_TrackedEvent> events = [];

  @override
  Future<void> track(
    String eventName, {
    Map<String, Object?>? properties,
  }) async {
    events.add(_TrackedEvent(eventName, properties));
  }

  @override
  Future<void> identify(String userId) async {}

  @override
  Future<void> registerSuperProperties(Map<String, Object?> properties) async {}

  @override
  Future<void> setUserProperties(Map<String, Object?> properties) async {}

  @override
  Future<void> flush() async {}

  @override
  Future<void> reset() async {}
}

class _MockLocalDataSource extends Mock implements EntryLocalDataSource {}

class _MockRemoteDataSource extends Mock implements EntryRemoteDataSource {}

class _MockConnectivityService extends Mock implements ConnectivityService {}

class _FakeEntry extends Fake implements Entry {}

class _StubEntitlementNotifier extends EntitlementNotifier {
  @override
  Entitlement build() => Entitlement.standard;
}

class _SeededEntriesStateNotifier extends EntriesStateNotifier {
  final List<Entry> _initialEntries;

  _SeededEntriesStateNotifier(this._initialEntries);

  @override
  EntriesStateModel build() {
    return EntriesStateModel.initial().copyWith(
      entries: _initialEntries,
      widgetState: WidgetState.loaded,
    );
  }
}

class _ReviewEvaluationCall {
  final int totalEntryCount;
  final ReviewPromptSource source;

  const _ReviewEvaluationCall(this.totalEntryCount, this.source);
}

class _SpyReviewPromptService extends ReviewPromptService {
  final List<_ReviewEvaluationCall> calls = [];

  _SpyReviewPromptService()
      : super(
          gateway: _FakeReviewGateway(),
          analyticsService: _RecordingAnalyticsService(),
          promptDelay: Duration.zero,
        );

  @override
  Future<ReviewPromptEvaluationOutcome> evaluateAndRequestReview({
    required int totalEntryCount,
    required ReviewPromptSource source,
  }) async {
    calls.add(_ReviewEvaluationCall(totalEntryCount, source));
    return ReviewPromptEvaluationOutcome.requested;
  }
}

List<Entry> _buildSeedEntries(int count) {
  return List.generate(
    count,
    (index) => Entry(
      id: 'seed_$index',
      amount: -10.0,
      description: 'Seed $index',
      category: defaultCategories.first,
      createdAt: DateTime(2026, 12, 1, 10, index),
      source: const EntrySource.basic(),
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeEntry());
  });

  group('ReviewPromptService', () {
    late DateTime currentTime;
    late _FakeReviewGateway gateway;
    late _RecordingAnalyticsService analytics;
    late ReviewPromptService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      currentTime = DateTime.utc(2026, 12, 1, 12, 0);
      gateway = _FakeReviewGateway();
      analytics = _RecordingAnalyticsService();
      service = ReviewPromptService(
        gateway: gateway,
        analyticsService: analytics,
        clock: () => currentTime,
        promptDelay: Duration.zero,
      );
    });

    test('returns thresholdNotMet below 4 entries without calling gateway',
        () async {
      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 3,
        source: ReviewPromptSource.manual,
      );

      expect(outcome, ReviewPromptEvaluationOutcome.thresholdNotMet);
      expect(gateway.isAvailableCallCount, 0);
      expect(gateway.requestReviewCallCount, 0);
      expect(analytics.events.single.name, AnalyticsEvents.reviewPromptEvaluated);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'manual',
        AnalyticsParameters.result: 'threshold_not_met',
        AnalyticsParameters.entryCount: 3,
      });
    });

    test('requests review at exact threshold (4, manual) and saves timestamp',
        () async {
      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 4,
        source: ReviewPromptSource.manual,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(outcome, ReviewPromptEvaluationOutcome.requested);
      expect(gateway.isAvailableCallCount, 1);
      expect(gateway.requestReviewCallCount, 1);
      expect(
        prefs.getInt(ReviewPromptService.lastRequestedAtKey),
        currentTime.millisecondsSinceEpoch,
      );
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'manual',
        AnalyticsParameters.result: 'requested',
        AnalyticsParameters.entryCount: 4,
      });
    });

    test('requests review once when voice batch jumps past threshold (5)',
        () async {
      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 5,
        source: ReviewPromptSource.voice,
      );

      expect(outcome, ReviewPromptEvaluationOutcome.requested);
      expect(gateway.requestReviewCallCount, 1);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'voice',
        AnalyticsParameters.result: 'requested',
        AnalyticsParameters.entryCount: 5,
      });
    });

    test('requests review for receipt flow at or above threshold', () async {
      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 6,
        source: ReviewPromptSource.receipt,
      );

      expect(outcome, ReviewPromptEvaluationOutcome.requested);
      expect(gateway.requestReviewCallCount, 1);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'receipt',
        AnalyticsParameters.result: 'requested',
        AnalyticsParameters.entryCount: 6,
      });
    });

    test('suppresses prompt within 90-day cooldown window', () async {
      SharedPreferences.setMockInitialValues({
        ReviewPromptService.lastRequestedAtKey:
            currentTime.subtract(const Duration(days: 89)).millisecondsSinceEpoch,
      });

      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 5,
        source: ReviewPromptSource.receipt,
      );

      expect(outcome, ReviewPromptEvaluationOutcome.cooldownActive);
      expect(gateway.isAvailableCallCount, 0);
      expect(gateway.requestReviewCallCount, 0);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'receipt',
        AnalyticsParameters.result: 'cooldown_active',
        AnalyticsParameters.entryCount: 5,
      });
    });

    test('re-requests review after 90 days and updates cooldown timestamp',
        () async {
      final previousRequestTime = currentTime.subtract(const Duration(days: 90));
      SharedPreferences.setMockInitialValues({
        ReviewPromptService.lastRequestedAtKey:
            previousRequestTime.millisecondsSinceEpoch,
      });

      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 10,
        source: ReviewPromptSource.manual,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(outcome, ReviewPromptEvaluationOutcome.requested);
      expect(gateway.requestReviewCallCount, 1);
      expect(
        prefs.getInt(ReviewPromptService.lastRequestedAtKey),
        currentTime.millisecondsSinceEpoch,
      );
    });

    test('returns unavailable without stamping cooldown when unavailable',
        () async {
      gateway.available = false;

      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 4,
        source: ReviewPromptSource.manual,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(outcome, ReviewPromptEvaluationOutcome.unavailable);
      expect(gateway.isAvailableCallCount, 1);
      expect(gateway.requestReviewCallCount, 0);
      expect(prefs.getInt(ReviewPromptService.lastRequestedAtKey), isNull);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'manual',
        AnalyticsParameters.result: 'unavailable',
        AnalyticsParameters.entryCount: 4,
      });
    });

    test('returns error without throwing or stamping cooldown if isAvailable throws',
        () async {
      gateway.isAvailableError = Exception('store unavailable');

      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 4,
        source: ReviewPromptSource.voice,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(outcome, ReviewPromptEvaluationOutcome.error);
      expect(gateway.requestReviewCallCount, 0);
      expect(prefs.getInt(ReviewPromptService.lastRequestedAtKey), isNull);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'voice',
        AnalyticsParameters.result: 'error',
        AnalyticsParameters.entryCount: 4,
      });
    });

    test('returns error without throwing or stamping cooldown if requestReview throws',
        () async {
      gateway.requestReviewError = Exception('platform failure');

      final outcome = await service.evaluateAndRequestReview(
        totalEntryCount: 4,
        source: ReviewPromptSource.receipt,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(outcome, ReviewPromptEvaluationOutcome.error);
      expect(gateway.requestReviewCallCount, 1);
      expect(prefs.getInt(ReviewPromptService.lastRequestedAtKey), isNull);
      expect(analytics.events.single.properties, {
        AnalyticsParameters.source: 'receipt',
        AnalyticsParameters.result: 'error',
        AnalyticsParameters.entryCount: 4,
      });
    });
  });

  group('Entry flow review prompt wiring', () {
    late _MockLocalDataSource mockLocal;
    late _MockRemoteDataSource mockRemote;
    late _MockConnectivityService mockConnectivity;
    late _SpyReviewPromptService spyReviewService;
    late CurrencyFormatter formatter;

    setUp(() async {
      await getIt.reset();
      mockLocal = _MockLocalDataSource();
      mockRemote = _MockRemoteDataSource();
      mockConnectivity = _MockConnectivityService();
      spyReviewService = _SpyReviewPromptService();
      formatter = CurrencyFormatter(
        locale: const Locale('en', 'US'),
        currencyCode: 'USD',
        currencyFormatter: NumberFormat.simpleCurrency(
          locale: 'en_US',
          name: 'USD',
        ),
      );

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

    Widget wrapWithApp(Widget child, {required List<Entry> seedEntries}) {
      return ProviderScope(
        overrides: [
          currencyFormatterProvider.overrideWithValue(formatter),
          entitlementProvider.overrideWith(() => _StubEntitlementNotifier()),
          userStreamProvider.overrideWith((ref) => Stream.value(null)),
          entriesStateProvider.overrideWith(
            () => _SeededEntriesStateNotifier(seedEntries),
          ),
          reviewPromptServiceProvider.overrideWithValue(spyReviewService),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      );
    }

    testWidgets('manual entry evaluates review prompt with updated total count',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          Consumer(
            builder: (context, ref, _) {
              ref.watch(entriesStateProvider);
              return ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AddEntryScreen(),
                    ),
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
          seedEntries: _buildSeedEntries(3),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('amount_text_field')),
        '12.50',
      );
      await tester.tap(find.byKey(const ValueKey('decrease_amount_button')));
      await tester.pumpAndSettle();

      expect(spyReviewService.calls.length, 1);
      expect(spyReviewService.calls.single.totalEntryCount, 4);
      expect(spyReviewService.calls.single.source, ReviewPromptSource.manual);
    });

    testWidgets('voice batch jump 2 -> 5 evaluates review prompt once',
        (tester) async {
      final parseResult = VoiceParseResult(
        transcript: 'lunch 10, coffee 5, bus 3',
        remainingFreeActions: 4,
        entries: [
          ParsedVoiceEntry(
            amount: 10,
            isExpense: true,
            description: 'Lunch',
            categoryId: 1,
            date: DateTime(2026, 12, 4),
          ),
          ParsedVoiceEntry(
            amount: 5,
            isExpense: true,
            description: 'Coffee',
            categoryId: 1,
            date: DateTime(2026, 12, 4),
          ),
          ParsedVoiceEntry(
            amount: 3,
            isExpense: true,
            description: 'Bus',
            categoryId: 2,
            date: DateTime(2026, 12, 4),
          ),
        ],
      );

      await tester.pumpWidget(
        wrapWithApp(
          VoiceConfirmationSheet(result: parseResult),
          seedEntries: _buildSeedEntries(2),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('save_all_voice_entries_button')),
      );
      await tester.pumpAndSettle();

      expect(spyReviewService.calls.length, 1);
      expect(spyReviewService.calls.single.totalEntryCount, 5);
      expect(spyReviewService.calls.single.source, ReviewPromptSource.voice);
    });

    testWidgets('receipt flow evaluates review prompt with updated total count',
        (tester) async {
      final analysis = ReceiptAnalysisResult(
        merchant: 'Corner Cafe',
        location: 'Austin, TX',
        currencyCode: 'USD',
        items: const [],
        total: 8.75,
        date: DateTime(2026, 12, 4),
        category: Category(id: 1, name: 'Food & Drinks'),
      );

      await tester.pumpWidget(
        wrapWithApp(
          Consumer(
            builder: (context, ref, _) {
              ref.watch(entriesStateProvider);
              return ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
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
          seedEntries: _buildSeedEntries(3),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('confirm_receipt_button')));
      await tester.pumpAndSettle();

      expect(spyReviewService.calls.length, 1);
      expect(spyReviewService.calls.single.totalEntryCount, 4);
      expect(spyReviewService.calls.single.source, ReviewPromptSource.receipt);
    });
  });
}
