import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/screens/onboarding_screen.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/onboarding_notifier.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

void main() {
  group('OnboardingNotifier', () {
    test('persists onboarding completion in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Let _loadStatus complete.
      container.read(onboardingProvider);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(onboardingProvider), isFalse);

      await container.read(onboardingProvider.notifier).completeOnboarding();
      expect(container.read(onboardingProvider), isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(OnboardingNotifier.completedKey), isTrue);
    });
  });

  group('OnboardingScreen', () {
    testWidgets('steps through all 3 pages, picks currency, and starts free',
        (tester) async {
      SharedPreferences.setMockInitialValues({});

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Talk or snap.\nBudget tracked.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('Pick your currency'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboarding_currency_EUR')));
      await tester.pump();
      expect(container.read(appPreferencesProvider).currencyCode, 'EUR');

      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('Start free with 5 AI logs'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('onboarding_start_free_button')),
      );
      await tester.pumpAndSettle();

      expect(container.read(onboardingProvider), isTrue);
    });

    testWidgets('Skip completes onboarding immediately from page 1',
        (tester) async {
      SharedPreferences.setMockInitialValues({});

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
      await tester.pumpAndSettle();

      expect(container.read(onboardingProvider), isTrue);
    });
  });
}
