import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/assets.dart';
import 'package:super_simple_accountant/extensions.dart';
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
  bool _isPresentingPaywall = false;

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
                        onPressed:
                            _isPresentingPaywall ? null : _skipOnboarding,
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
                      _VoiceOnboardingPage(),
                      _ReceiptOnboardingPage(),
                      _DynamicOfferPage(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('onboarding_continue_button'),
                      onPressed: _isPresentingPaywall ? null : _handleContinue,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isPresentingPaywall
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              context.l10n.onboardingNext,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleContinue() async {
    if (_currentPage < 2) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    await _showPaywallAndFinish();
  }

  Future<void> _skipOnboarding() async {
    unawaited(
      ref.read(analyticsServiceProvider).track(
            AnalyticsEvents.onboardingSkipped,
          ),
    );

    await ref.read(onboardingProvider.notifier).completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    unawaited(
      ref.read(analyticsServiceProvider).track(
            AnalyticsEvents.onboardingCompleted,
          ),
    );

    await ref.read(onboardingProvider.notifier).completeOnboarding();
  }

  Future<void> _showPaywallAndFinish() async {
    final analytics = ref.read(analyticsServiceProvider);
    setState(() => _isPresentingPaywall = true);

    try {
      unawaited(
        analytics.track(
          AnalyticsEvents.paywallPresented,
          properties: {AnalyticsParameters.source: 'onboarding'},
        ),
      );

      final presentPaywall = widget.onPresentPaywall ??
          () => RevenueCatUI.presentPaywall(displayCloseButton: true);
      final result = await presentPaywall();

      unawaited(
        analytics.track(
          AnalyticsEvents.paywallResult,
          properties: {
            AnalyticsParameters.source: 'onboarding',
            AnalyticsParameters.result: result.name,
          },
        ),
      );

      if (result == PaywallResult.purchased ||
          result == PaywallResult.restored) {
        await ref.read(entitlementProvider.notifier).refreshEntitlement();
      }
    } catch (_) {
      unawaited(
        analytics.track(
          AnalyticsEvents.paywallResult,
          properties: {
            AnalyticsParameters.source: 'onboarding',
            AnalyticsParameters.result: 'error',
          },
        ),
      );
      // Proceed cleanly even if store billing is unavailable (e.g., emulator).
    } finally {
      if (mounted) {
        setState(() => _isPresentingPaywall = false);
      }

      await _completeOnboarding();
    }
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

class _VoiceOnboardingPage extends StatelessWidget {
  const _VoiceOnboardingPage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    Assets.onboardingVoicePhoto,
                    fit: BoxFit.cover,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.card.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.mic_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                context.l10n.onboardingVoiceSampleQuote,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: colors.textPrimary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            context.l10n.onboardingVoiceTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.onboardingVoiceSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ReceiptOnboardingPage extends StatelessWidget {
  const _ReceiptOnboardingPage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                Assets.onboardingReceiptPhoto,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            context.l10n.onboardingReceiptTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.onboardingReceiptSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DynamicOfferPage extends StatelessWidget {
  const _DynamicOfferPage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(
            child: Center(child: _PulsingAiShowcase()),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.onboardingTrialTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.onboardingTrialSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _PulsingAiShowcase extends StatefulWidget {
  const _PulsingAiShowcase();

  @override
  State<_PulsingAiShowcase> createState() => _PulsingAiShowcaseState();
}

class _PulsingAiShowcaseState extends State<_PulsingAiShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final colors = context.appColors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final wave1 = _controller.value;
        final wave2 = (_controller.value + 0.5) % 1.0;
        final floatOffset = math.sin(_controller.value * 2 * math.pi) * 6;

        return SizedBox(
          width: 240,
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _PulseRing(progress: wave1, color: primary),
              _PulseRing(progress: wave2, color: primary),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              ),
              Positioned(
                top: 26 + floatOffset,
                right: 22,
                child: _FloatingBadge(
                  icon: Icons.mic_rounded,
                  background: colors.card,
                  tint: primary,
                  border: colors.border,
                ),
              ),
              Positioned(
                bottom: 28 - floatOffset,
                left: 20,
                child: _FloatingBadge(
                  icon: Icons.document_scanner_outlined,
                  background: colors.card,
                  tint: primary,
                  border: colors.border,
                ),
              ),
              Positioned(
                bottom: 34 + (floatOffset * 0.7),
                right: 26,
                child: _FloatingBadge(
                  icon: Icons.bar_chart_rounded,
                  background: colors.card,
                  tint: colors.income,
                  border: colors.border,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PulseRing extends StatelessWidget {
  final double progress;
  final Color color;

  const _PulseRing({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    final size = 104 + (progress * 124);
    final opacity = (1.0 - progress) * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: opacity),
          width: 2.5,
        ),
        color: color.withValues(alpha: opacity * 0.35),
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color tint;
  final Color border;

  const _FloatingBadge({
    required this.icon,
    required this.background,
    required this.tint,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: tint, size: 22),
    );
  }
}
