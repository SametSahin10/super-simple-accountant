import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/firebase_options.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/app_preferences.dart';
import 'package:super_simple_accountant/repositories/auth/auth_repository.dart';
import 'package:super_simple_accountant/revenue_cat_config.dart';
import 'package:super_simple_accountant/screens/main_screen.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: 'environment/.env');
  await configureDependencies();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  await FirebaseAppCheck.instance.activate(
    androidProvider: kDebugMode
        ? AndroidProvider.debug
        : AndroidProvider.playIntegrity,
    appleProvider: kDebugMode
        ? AppleProvider.debug
        : AppleProvider.deviceCheck,
  );

  if (kDebugMode) {
    FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
  }

  final mixpanelHolder = MixpanelAnalyticsHolder();
  final analyticsService = CompositeAnalyticsService([
    MixpanelAnalyticsSink(mixpanelHolder),
    FirebaseAnalyticsSink(),
  ]);
  final baselineProperties = buildBaselineSuperProperties(
    languageCode: PlatformDispatcher.instance.locale.languageCode,
  );

  final userId = await AuthRepository().signIn();
  await configureRevenueCat(userId: userId);

  await analyticsService.registerSuperProperties(baselineProperties);

  if (userId != null && userId.isNotEmpty) {
    await analyticsService.identify(userId);
  }

  final analyticsConfig = AnalyticsConfig.fromEnvironment(env: dotenv.env);
  unawaited(
    AnalyticsBootstrap.initialize(
      config: analyticsConfig,
      holder: mixpanelHolder,
      superProperties: baselineProperties,
      onInitialized: () async {
        final mixpanelSink = MixpanelAnalyticsSink(mixpanelHolder);
        await mixpanelSink.registerSuperProperties(baselineProperties);

        final currentUid = FirebaseAuth.instance.currentUser?.uid;

        if (currentUid != null && currentUid.isNotEmpty) {
          await mixpanelSink.identify(currentUid);
        }
      },
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        mixpanelAnalyticsHolderProvider.overrideWithValue(mixpanelHolder),
        analyticsServiceProvider.overrideWithValue(analyticsService),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  String? _lastSyncedTier;
  String? _lastSyncedCurrency;
  String? _lastSyncedTheme;
  String? _lastObservedUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_syncInitialContextProperties);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(ref.read(analyticsServiceProvider).flush());
    }
  }

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(appPreferencesProvider);
    final analytics = ref.read(analyticsServiceProvider);

    ref.listen<AsyncValue<User?>>(userStreamProvider, (previous, next) {
      final uid = next.value?.uid;

      if (uid != _lastObservedUserId) {
        _lastObservedUserId = uid;
        _lastSyncedTier = null;
      }
    });

    ref.listen<Entitlement>(entitlementProvider, (previous, next) {
      unawaited(_syncEntitlementProperties(next));
    });

    ref.listen<AppPreferences>(appPreferencesProvider, (previous, next) {
      unawaited(_syncPreferenceProperties(next));
    });

    return MaterialApp(
      title: 'Super Simple Accountant',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: preferences.themeMode,
      debugShowCheckedModeBanner: false,
      home: const MainScreen(),
      navigatorObservers: [
        AnalyticsRouteObserver(analytics: analytics),
      ],
      builder: (context, child) => _CurrencyScopeBuilder(
        currencyCode: preferences.currencyCode,
        child: child!,
      ),
    );
  }

  Future<void> _syncInitialContextProperties() async {
    if (!mounted) return;

    await _syncEntitlementProperties(ref.read(entitlementProvider));
    await _syncPreferenceProperties(ref.read(appPreferencesProvider));
  }

  Future<void> _syncEntitlementProperties(Entitlement entitlement) async {
    final tier = entitlement.name;

    if (tier == _lastSyncedTier) return;

    _lastSyncedTier = tier;
    final analytics = ref.read(analyticsServiceProvider);
    await _applySharedProperties(
      analytics,
      {AnalyticsParameters.subscriptionTier: tier},
    );
  }

  Future<void> _syncPreferenceProperties(AppPreferences preferences) async {
    final currency = preferences.currencyCode ?? 'auto';
    final theme = preferences.themeMode.name;

    if (currency == _lastSyncedCurrency && theme == _lastSyncedTheme) return;

    _lastSyncedCurrency = currency;
    _lastSyncedTheme = theme;
    final analytics = ref.read(analyticsServiceProvider);
    await _applySharedProperties(
      analytics,
      {
        AnalyticsParameters.currencyCode: currency,
        AnalyticsParameters.themeMode: theme,
      },
    );
  }

  Future<void> _applySharedProperties(
    AnalyticsService analytics,
    Map<String, Object> properties,
  ) async {
    await analytics.registerSuperProperties(properties);
    await analytics.setUserProperties(properties);
  }
}

class _CurrencyScopeBuilder extends StatelessWidget {
  final String? currencyCode;
  final Widget child;

  const _CurrencyScopeBuilder({
    required this.currencyCode,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);

    final formatter = CurrencyFormatter.fromLocale(
      locale: locale,
      currencyCode: currencyCode,
    );

    return ProviderScope(
      overrides: [
        currencyFormatterProvider.overrideWithValue(formatter),
      ],
      child: child,
    );
  }
}
