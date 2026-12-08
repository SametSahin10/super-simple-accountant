import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/firebase_options.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/repositories/auth/auth_repository.dart';
import 'package:super_simple_accountant/revenue_cat_config.dart';
import 'package:super_simple_accountant/screens/main_screen.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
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

  final userId = await AuthRepository().signIn();
  await configureRevenueCat(userId: userId);

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(appPreferencesProvider);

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
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      builder: (context, child) => _CurrencyScopeBuilder(
        currencyCode: preferences.currencyCode,
        child: child!,
      ),
    );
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
