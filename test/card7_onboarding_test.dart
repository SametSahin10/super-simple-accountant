import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/screens/onboarding_screen.dart';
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
    testWidgets('steps through 3 visual pages and opens paywall on Continue',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      var paywallPresented = false;

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OnboardingScreen(
              onPresentPaywall: () async {
                paywallPresented = true;
                return PaywallResult.cancelled;
              },
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Just say what you spent.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Snap a receipt, done.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Start tracking in seconds.'), findsOneWidget);
      expect(find.text('Start Free'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('onboarding_continue_button')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(paywallPresented, isTrue);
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

      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(container.read(onboardingProvider), isTrue);
    });
  });
}
