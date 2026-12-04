import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:super_simple_accountant/assets.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/app_preferences.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/onboarding_notifier.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  final Future<PaywallResult> Function()? onPresentPaywall;

  const OnboardingScreen({super.key, this.onPresentPaywall});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _PageDots(currentPage: _currentPage, count: 3),
                      TextButton(
                        key: const ValueKey('onboarding_skip_button'),
                        onPressed: _completeOnboarding,
                        child: Text(
                          context.l10n.onboardingSkip,
                          style: TextStyle(color: colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    children: const [
                      _HeroFeaturePage(),
                      _CurrencyPickerPage(),
                      _TrialOfferPage(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: _currentPage < 2
                      ? SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            key: const ValueKey('onboarding_continue_button'),
                            onPressed: _nextPage,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              context.l10n.onboardingNext,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton(
                              key: const ValueKey(
                                'onboarding_start_free_button',
                              ),
                              onPressed: _completeOnboarding,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                context.l10n.onboardingStartFree,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              key: const ValueKey(
                                'onboarding_explore_plus_button',
                              ),
                              onPressed: _explorePlus,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                context.l10n.onboardingExplorePlus,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingProvider.notifier).completeOnboarding();
  }

  Future<void> _explorePlus() async {
    final presentPaywall =
        widget.onPresentPaywall ?? () => RevenueCatUI.presentPaywall();
    final result = await presentPaywall();

    if (result == PaywallResult.purchased || result == PaywallResult.restored) {
      await ref.read(entitlementProvider.notifier).refreshEntitlement();
    }

    await _completeOnboarding();
  }
}

class _PageDots extends StatelessWidget {
  final int currentPage;
  final int count;

  const _PageDots({required this.currentPage, required this.count});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final colors = context.appColors;

    return Row(
      children: List.generate(count, (index) {
        final active = index == currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 6),
          width: active ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? primary : colors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _HeroFeaturePage extends StatelessWidget {
  const _HeroFeaturePage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(Assets.appIconRounded, width: 48, height: 48),
            ),
            const SizedBox(width: 12),
            Text(
              context.l10n.appTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.onboardingHeroTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.l10n.onboardingHeroSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        _FeatureHighlightCard(
          icon: Icons.mic_rounded,
          title: context.l10n.onboardingFeatureVoiceTitle,
          subtitle: context.l10n.onboardingFeatureVoiceSubtitle,
        ),
        const SizedBox(height: 12),
        _FeatureHighlightCard(
          icon: Icons.document_scanner_outlined,
          title: context.l10n.onboardingFeatureReceiptTitle,
          subtitle: context.l10n.onboardingFeatureReceiptSubtitle,
        ),
        const SizedBox(height: 12),
        _FeatureHighlightCard(
          icon: Icons.bolt_rounded,
          title: context.l10n.onboardingFeatureManualTitle,
          subtitle: context.l10n.onboardingFeatureManualSubtitle,
        ),
      ],
    );
  }
}

class _FeatureHighlightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureHighlightCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyPickerPage extends ConsumerWidget {
  const _CurrencyPickerPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final selectedCode = ref.watch(appPreferencesProvider).currencyCode;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        Text(
          context.l10n.onboardingCurrencyTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.onboardingCurrencySubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ChoiceChip(
              key: const ValueKey('onboarding_currency_auto'),
              label: Text(context.l10n.currencyAutoLabel),
              selected: selectedCode == null,
              onSelected: (_) {
                ref.read(appPreferencesProvider.notifier).setCurrencyCode(null);
              },
            ),
            for (final option in supportedCurrencies)
              ChoiceChip(
                key: ValueKey('onboarding_currency_${option.code}'),
                label: Text('${option.symbol} ${option.code}'),
                selected: selectedCode == option.code,
                onSelected: (_) {
                  ref
                      .read(appPreferencesProvider.notifier)
                      .setCurrencyCode(option.code);
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _TrialOfferPage extends StatelessWidget {
  const _TrialOfferPage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.auto_awesome_rounded, color: primary, size: 28),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          context.l10n.onboardingTrialTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.onboardingTrialSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        _TrialBulletRow(text: context.l10n.onboardingTrialBullet1),
        const SizedBox(height: 12),
        _TrialBulletRow(text: context.l10n.onboardingTrialBullet2),
        const SizedBox(height: 12),
        _TrialBulletRow(text: context.l10n.onboardingTrialBullet3),
      ],
    );
  }
}

class _TrialBulletRow extends StatelessWidget {
  final String text;

  const _TrialBulletRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
