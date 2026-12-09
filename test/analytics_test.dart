import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/analytics/analytics_bootstrap.dart';
import 'package:super_simple_accountant/analytics/analytics_config.dart';
import 'package:super_simple_accountant/analytics/analytics_environment.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics/analytics_route_observer.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics/composite_analytics_service.dart';
import 'package:super_simple_accountant/analytics/firebase_analytics_sink.dart';
import 'package:super_simple_accountant/analytics/mixpanel_analytics_holder.dart';
import 'package:super_simple_accountant/analytics/mixpanel_analytics_sink.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/controllers/export_entries_controller.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/app_preferences.dart';
import 'package:super_simple_accountant/navigation.dart';
import 'package:super_simple_accountant/screens/about_screen.dart';
import 'package:super_simple_accountant/screens/onboarding_screen.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

class _MockMixpanel extends Mock implements Mixpanel {}

class _MockPeople extends Mock implements People {}

class _MockFirebaseAnalytics extends Mock implements FirebaseAnalytics {}

class _RecordingAnalyticsService implements AnalyticsService {
  final List<String> calls = [];
  final bool shouldThrow;
  final bool hangFlush;

  _RecordingAnalyticsService({
    this.shouldThrow = false,
    this.hangFlush = false,
  });

  @override
  Future<void> track(
    String eventName, {
    Map<String, Object?>? properties,
  }) async {
    if (shouldThrow) throw StateError('track boom');

    calls.add('track:$eventName:${properties ?? {}}');
  }

  @override
  Future<void> identify(String userId) async {
    if (shouldThrow) throw StateError('identify boom');

    calls.add('identify:$userId');
  }

  @override
  Future<void> registerSuperProperties(Map<String, Object?> properties) async {
    if (shouldThrow) throw StateError('super boom');

    calls.add('super:$properties');
  }

  @override
  Future<void> setUserProperties(Map<String, Object?> properties) async {
    if (shouldThrow) throw StateError('user boom');

    calls.add('user:$properties');
  }

  @override
  Future<void> flush() async {
    if (shouldThrow) throw StateError('flush boom');

    if (hangFlush) {
      await Completer<void>().future;
    }

    calls.add('flush');
  }

  @override
  Future<void> reset() async {
    if (shouldThrow) throw StateError('reset boom');

    calls.add('reset');
  }
}

void main() {
  group('AnalyticsConfig', () {
    test('reads env fallback and normalizes empty server URL', () {
      final config = AnalyticsConfig.fromEnvironment(
        env: {
          'MIXPANEL_TOKEN': '  token_123  ',
          'MIXPANEL_SERVER_URL': '   ',
          'MIXPANEL_DEBUG_TRACKING': 'true',
        },
        isDebug: true,
      );

      expect(config.mixpanelToken, 'token_123');
      expect(config.mixpanelServerUrl, isNull);
      expect(config.isDebugTrackingEnabled, isTrue);
      expect(config.isMixpanelEnabled, isTrue);
    });

    test('disables Mixpanel in debug unless opted in', () {
      final debugDisabled = AnalyticsConfig.fromEnvironment(
        env: {'MIXPANEL_TOKEN': 'token_123'},
        isDebug: true,
      );
      expect(debugDisabled.isMixpanelEnabled, isFalse);

      final releaseEnabled = AnalyticsConfig.fromEnvironment(
        env: {'MIXPANEL_TOKEN': 'token_123'},
        isDebug: false,
      );
      expect(releaseEnabled.isMixpanelEnabled, isTrue);
    });

    test('disables Mixpanel when token is empty or MIXPANEL_DISABLED is true',
        () {
      final emptyConfig = AnalyticsConfig.fromEnvironment(
        env: const {},
        isDebug: false,
      );
      expect(emptyConfig.isMixpanelEnabled, isFalse);

      final disabledInRelease = AnalyticsConfig.fromEnvironment(
        env: {
          'MIXPANEL_TOKEN': 'token_123',
          'MIXPANEL_DISABLED': 'true',
        },
        isDebug: false,
      );
      expect(disabledInRelease.isMixpanelDisabled, isTrue);
      expect(disabledInRelease.isMixpanelEnabled, isFalse);
    });
  });

  group('AnalyticsEnvironment', () {
    test('resolves platform and environment strings', () {
      expect(
        resolveAnalyticsPlatform(isWeb: true, targetPlatform: TargetPlatform.iOS),
        'web',
      );
      expect(
        resolveAnalyticsPlatform(
          isWeb: false,
          targetPlatform: TargetPlatform.iOS,
        ),
        'ios',
      );
      expect(
        resolveAnalyticsPlatform(
          isWeb: false,
          targetPlatform: TargetPlatform.android,
        ),
        'android',
      );
      expect(
        resolveAnalyticsEnvironment(isRelease: true, isProfile: false),
        'production',
      );
      expect(
        resolveAnalyticsEnvironment(isRelease: false, isProfile: true),
        'profile',
      );
      expect(
        resolveAnalyticsEnvironment(isRelease: false, isProfile: false),
        'debug',
      );
    });

    test('builds baseline super properties without blank optionals', () {
      final props = buildBaselineSuperProperties(
        languageCode: 'en',
        currencyCode: '  ',
        subscriptionTier: 'plus',
      );

      expect(props['platform'], isNotEmpty);
      expect(props['environment'], isNotEmpty);
      expect(props['language_code'], 'en');
      expect(props['subscription_tier'], 'plus');
      expect(props.containsKey('currency_code'), isFalse);
    });
  });

  group('CompositeAnalyticsService', () {
    test('fans out every operation and isolates sink errors', () async {
      final failing = _RecordingAnalyticsService(shouldThrow: true);
      final healthy = _RecordingAnalyticsService();
      final composite = CompositeAnalyticsService([failing, healthy]);

      await composite.track('test_event', properties: {'k': 'v'});
      await composite.identify('user_1');
      await composite.registerSuperProperties({'env': 'prod'});
      await composite.setUserProperties({'tier': 'plus'});
      await composite.flush();
      await composite.reset();

      expect(healthy.calls, [
        'track:test_event:{k: v}',
        'identify:user_1',
        'super:{env: prod}',
        'user:{tier: plus}',
        'flush',
        'reset',
      ]);
    });
  });

  group('MixpanelAnalyticsSink', () {
    test('buffers calls before late init and replays them in order on attach',
        () async {
      final holder = MixpanelAnalyticsHolder();
      final sink = MixpanelAnalyticsSink(holder);

      await sink.registerSuperProperties({'subscription_tier': 'plus'});
      await sink.setUserProperties({'currency_code': 'TRY'});
      await sink.identify('user_42');
      await sink.track('screen_viewed', properties: {'screen_name': '/'});

      expect(holder.pendingOperationCount, 4);

      final mockClient = _MockMixpanel();
      final mockPeople = _MockPeople();
      when(() => mockClient.getPeople()).thenReturn(mockPeople);
      when(() => mockClient.registerSuperProperties(any()))
          .thenAnswer((_) async {});
      when(() => mockClient.identify(any())).thenAnswer((_) async {});
      when(
        () => mockClient.track(
          any(),
          properties: any(named: 'properties'),
        ),
      ).thenAnswer((_) async {});

      await holder.attach(mockClient);

      expect(holder.pendingOperationCount, 0);
      verifyInOrder([
        () => mockClient.registerSuperProperties({'subscription_tier': 'plus'}),
        () => mockPeople.set('currency_code', 'TRY'),
        () => mockClient.identify('user_42'),
        () => mockClient.track(
              'screen_viewed',
              properties: {'screen_name': '/'},
            ),
      ]);
    });

    test('clears buffer and becomes a no-op when marked unavailable', () async {
      final holder = MixpanelAnalyticsHolder();
      final sink = MixpanelAnalyticsSink(holder);

      await sink.track('queued_before_disable');
      expect(holder.pendingOperationCount, 1);

      holder.markUnavailable();
      expect(holder.pendingOperationCount, 0);

      await sink.track('after_disable');
      await sink.identify('user_1');
      await sink.registerSuperProperties({'a': 1});
      await sink.setUserProperties({'b': 2});
      await sink.flush();
      await sink.reset();

      expect(holder.pendingOperationCount, 0);
    });

    test('delegates calls and filters null values when client is set', () async {
      final mockClient = _MockMixpanel();
      final mockPeople = _MockPeople();
      final holder = MixpanelAnalyticsHolder()..client = mockClient;
      final sink = MixpanelAnalyticsSink(holder);

      when(() => mockClient.getPeople()).thenReturn(mockPeople);
      when(
        () => mockClient.track(
          any(),
          properties: any(named: 'properties'),
        ),
      ).thenAnswer((_) async {});
      when(() => mockClient.identify(any())).thenAnswer((_) async {});
      when(() => mockClient.registerSuperProperties(any()))
          .thenAnswer((_) async {});
      when(() => mockClient.flush()).thenAnswer((_) async {});
      when(() => mockClient.reset()).thenAnswer((_) async {});

      await sink.track('e1', properties: {'keep': 1, 'drop': null});
      await sink.identify('   ');
      await sink.identify(' user_42 ');
      await sink.registerSuperProperties({'tier': 'plus', 'skip': null});
      await sink.setUserProperties({'currency': 'USD', 'empty': null});
      await sink.flush();
      await sink.reset();

      verify(() => mockClient.track('e1', properties: {'keep': 1})).called(1);
      verify(() => mockClient.identify('user_42')).called(1);
      verify(() => mockClient.registerSuperProperties({'tier': 'plus'}))
          .called(1);
      verify(() => mockPeople.set('currency', 'USD')).called(1);
      verifyNever(() => mockPeople.set('empty', any()));
      verify(() => mockClient.flush()).called(1);
      verify(() => mockClient.reset()).called(1);
    });
  });

  group('FirebaseAnalyticsSink', () {
    test('merges super properties locally and converts bool event params',
        () async {
      final mockAnalytics = _MockFirebaseAnalytics();
      final sink = FirebaseAnalyticsSink(analytics: mockAnalytics);

      when(() => mockAnalytics.setDefaultEventParameters(any()))
          .thenAnswer((_) async {});
      when(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) async {});

      await sink.registerSuperProperties({'platform': 'ios'});
      await sink.registerSuperProperties({'currency': 'TRY', 'is_plus': true});
      await sink.track('ev', properties: {'flag': true, 'count': 2, 'n': null});

      verify(
        () => mockAnalytics.setDefaultEventParameters({'platform': 'ios'}),
      ).called(1);
      verify(
        () => mockAnalytics.setDefaultEventParameters({
          'platform': 'ios',
          'currency': 'TRY',
          'is_plus': 'true',
        }),
      ).called(1);
      verify(
        () => mockAnalytics.logEvent(
          name: 'ev',
          parameters: {'flag': 'true', 'count': 2},
        ),
      ).called(1);
    });

    test('sanitizes event names and parameter names for Firebase limits',
        () async {
      final mockAnalytics = _MockFirebaseAnalytics();
      final sink = FirebaseAnalyticsSink(analytics: mockAnalytics);

      when(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) async {});

      await sink.track(
        '123_very_long_event_name_with_spaces_exceeding_forty_chars',
        properties: {
          '0_param_between_25_and_40_chars': 'ok',
          'param_exceeding_forty_characters_should_truncate': 'ok2',
        },
      );

      verify(
        () => mockAnalytics.logEvent(
          name: 'p_123_very_long_event_name_with_spaces_e',
          parameters: {
            'p_0_param_between_25_and_40_chars': 'ok',
            'param_exceeding_forty_characters_should_': 'ok2',
          },
        ),
      ).called(1);
    });

    test('truncates user property keys to 24 chars and isolates failures',
        () async {
      final mockAnalytics = _MockFirebaseAnalytics();
      final sink = FirebaseAnalyticsSink(analytics: mockAnalytics);

      when(
        () => mockAnalytics.setUserProperty(
          name: 'very_long_user_property_',
          value: any(named: 'value'),
        ),
      ).thenThrow(Exception('boom'));
      when(
        () => mockAnalytics.setUserProperty(
          name: 'valid_key',
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});

      await sink.setUserProperties({
        'very_long_user_property_name_exceeding_limit': 'ok',
        'valid_key': '0123456789012345678901234567890123456789',
      });

      verify(
        () => mockAnalytics.setUserProperty(
          name: 'very_long_user_property_',
          value: 'ok',
        ),
      ).called(1);
      verify(
        () => mockAnalytics.setUserProperty(
          name: 'valid_key',
          value: '012345678901234567890123456789012345',
        ),
      ).called(1);
    });

    test(
        'runs resetAnalyticsData and setDefaultEventParameters(null) independently',
        () async {
      final mockAnalytics = _MockFirebaseAnalytics();
      final sink = FirebaseAnalyticsSink(analytics: mockAnalytics);

      when(() => mockAnalytics.setDefaultEventParameters(any()))
          .thenAnswer((_) async {});
      when(() => mockAnalytics.resetAnalyticsData())
          .thenThrow(Exception('reset failed'));

      await sink.registerSuperProperties({'platform': 'android'});
      await sink.reset();

      verify(() => mockAnalytics.resetAnalyticsData()).called(1);
      verify(() => mockAnalytics.setDefaultEventParameters(null)).called(1);
    });
  });

  group('AnalyticsBootstrap', () {
    test('skips init when Mixpanel is disabled', () async {
      final holder = MixpanelAnalyticsHolder();
      var called = false;

      await AnalyticsBootstrap.initialize(
        config: const AnalyticsConfig(
          mixpanelToken: '',
          mixpanelServerUrl: null,
          isDebugTrackingEnabled: false,
          isDebug: false,
        ),
        holder: holder,
        initMixpanel: (
          token, {
          required trackAutomaticEvents,
          superProperties,
          serverURL,
        }) async {
          called = true;
          return _MockMixpanel();
        },
      );

      expect(called, isFalse);
      expect(holder.client, isNull);
    });

    test('populates holder, invokes onInitialized, and survives timeout',
        () async {
      final holder = MixpanelAnalyticsHolder();
      final mockClient = _MockMixpanel();
      var onInitializedCalled = false;

      await AnalyticsBootstrap.initialize(
        config: const AnalyticsConfig(
          mixpanelToken: 'token_abc',
          mixpanelServerUrl: 'https://api-eu.mixpanel.com',
          isDebugTrackingEnabled: true,
          isDebug: true,
        ),
        holder: holder,
        onInitialized: () async {
          onInitializedCalled = true;
        },
        initMixpanel: (
          token, {
          required trackAutomaticEvents,
          superProperties,
          serverURL,
        }) async {
          expect(token, 'token_abc');
          expect(trackAutomaticEvents, isFalse);
          expect(serverURL, 'https://api-eu.mixpanel.com');
          expect(superProperties?['platform'], isNotNull);
          return mockClient;
        },
      );

      expect(holder.client, same(mockClient));
      expect(onInitializedCalled, isTrue);

      final timedOutHolder = MixpanelAnalyticsHolder();

      await AnalyticsBootstrap.initialize(
        config: const AnalyticsConfig(
          mixpanelToken: 'token_abc',
          mixpanelServerUrl: null,
          isDebugTrackingEnabled: true,
          isDebug: true,
        ),
        holder: timedOutHolder,
        timeout: const Duration(milliseconds: 10),
        initMixpanel: (
          token, {
          required trackAutomaticEvents,
          superProperties,
          serverURL,
        }) async {
          await Completer<void>().future;
          return mockClient;
        },
      );

      expect(timedOutHolder.client, isNull);
    });
  });

  group('AnalyticsRouteObserver', () {
    test('tracks named PageRoute pushes and pops through AnalyticsService', () {
      final recording = _RecordingAnalyticsService();
      final observer = AnalyticsRouteObserver(analytics: recording);

      final homeRoute = MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/'),
        builder: (_) => const SizedBox(),
      );
      final detailsRoute = MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/details'),
        builder: (_) => const SizedBox(),
      );
      final unnamedRoute = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
      );

      observer.didPush(homeRoute, null);
      observer.didPush(detailsRoute, homeRoute);
      observer.didPush(unnamedRoute, detailsRoute);
      observer.didPop(detailsRoute, homeRoute);

      expect(recording.calls, [
        'track:${AnalyticsEvents.screenViewed}:{screen_name: /}',
        'track:${AnalyticsEvents.screenViewed}:{screen_name: /details}',
        'track:${AnalyticsEvents.screenViewed}:{screen_name: /}',
      ]);
    });

    testWidgets('real navigation pushAuthScreen emits /auth screen_viewed',
        (tester) async {
      final recording = _RecordingAnalyticsService();
      final navigatorKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            analyticsServiceProvider.overrideWithValue(recording),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [
              AnalyticsRouteObserver(analytics: recording),
            ],
            home: const SizedBox(),
          ),
        ),
      );

      unawaited(pushAuthScreen(navigatorKey.currentState!));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        recording.calls,
        containsAllInOrder([
          'track:${AnalyticsEvents.screenViewed}:{screen_name: /}',
          'track:${AnalyticsEvents.screenViewed}:{screen_name: /auth}',
        ]),
      );
    });
  });

  group('AboutScreen sign-out ordering', () {
    test('tracks sign_out_completed, bounds flush timeout, resets, and re-registers without subscription_tier',
        () async {
      final recording = _RecordingAnalyticsService(hangFlush: true);
      var signedOut = false;

      await AboutScreen.handleSignOut(
        analytics: recording,
        preferences: const AppPreferences(
          currencyCode: 'EUR',
          themeMode: ThemeMode.dark,
        ),
        flushTimeout: const Duration(milliseconds: 10),
        signOut: () async {
          signedOut = true;
        },
      );

      expect(signedOut, isTrue);
      expect(recording.calls.length, 3);
      expect(
        recording.calls[0],
        'track:${AnalyticsEvents.signOutCompleted}:{}',
      );
      expect(recording.calls[1], 'reset');
      expect(recording.calls[2], contains('currency_code: EUR'));
      expect(recording.calls[2], contains('theme_mode: dark'));
      expect(recording.calls[2], isNot(contains('subscription_tier')));
    });
  });

  group('ExportEntriesController analytics', () {
    testWidgets('tracks entries_exported only when share is not dismissed',
        (tester) async {
      final recording = _RecordingAnalyticsService();
      final formatter = CurrencyFormatter(
        locale: const Locale('en', 'US'),
        currencyFormatter: NumberFormat.simpleCurrency(locale: 'en_US'),
      );

      late BuildContext capturedContext;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      await ExportEntriesController(
        currencyFormatter: formatter,
        analyticsService: recording,
        shareFiles: (files, {fileNameOverrides}) async =>
            const ShareResult('', ShareResultStatus.dismissed),
      ).exportCsv(capturedContext, const []);
      await tester.pump();

      await ExportEntriesController(
        currencyFormatter: formatter,
        analyticsService: recording,
        shareFiles: (files, {fileNameOverrides}) async =>
            const ShareResult('', ShareResultStatus.unavailable),
      ).exportCsv(capturedContext, const []);
      await tester.pump();

      expect(recording.calls, isEmpty);

      await ExportEntriesController(
        currencyFormatter: formatter,
        analyticsService: recording,
        shareFiles: (files, {fileNameOverrides}) async =>
            const ShareResult('app', ShareResultStatus.success),
      ).exportCsv(capturedContext, const []);
      await tester.pump();

      expect(recording.calls, [
        'track:${AnalyticsEvents.entriesExported}:{export_format: csv, entry_count: 0}',
      ]);
    });
  });

  group('OnboardingScreen analytics', () {
    testWidgets('tracks onboarding_skipped when Skip is tapped',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final recording = _RecordingAnalyticsService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            analyticsServiceProvider.overrideWithValue(recording),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingScreen(),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        recording.calls,
        contains('track:${AnalyticsEvents.onboardingSkipped}:{}'),
      );
    });

    testWidgets('tracks paywall and onboarding_completed on Continue',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final recording = _RecordingAnalyticsService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            analyticsServiceProvider.overrideWithValue(recording),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OnboardingScreen(
              onPresentPaywall: () async => PaywallResult.cancelled,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        recording.calls,
        containsAllInOrder([
          'track:${AnalyticsEvents.paywallPresented}:{source: onboarding}',
          'track:${AnalyticsEvents.paywallResult}:{source: onboarding, result: cancelled}',
          'track:${AnalyticsEvents.onboardingCompleted}:{}',
        ]),
      );
    });
  });
}
