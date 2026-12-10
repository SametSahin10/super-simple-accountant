import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:super_simple_accountant/analytics/analytics_environment.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/assets.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/app_preferences.dart';
import 'package:super_simple_accountant/navigation.dart';
import 'package:super_simple_accountant/screens/attributions_screen.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(appPreferencesProvider);
    final entitlement = ref.watch(entitlementProvider);
    final remainingFreeAi = ref.watch(aiQuotaProvider);
    final userAsync = ref.watch(userStreamProvider);
    final user = userAsync.value;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsNavLabel)),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final version = snapshot.hasData ? snapshot.data!.version : '';

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _BrandHeaderCard(
                    appName: context.l10n.app_name,
                    version: version,
                    isPlus: entitlement == Entitlement.plus,
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(label: context.l10n.preferencesSection),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    children: [
                      ListTile(
                        key: const ValueKey('currency_setting_tile'),
                        leading: const Icon(Icons.payments_outlined),
                        title: Text(context.l10n.currencyLabel),
                        subtitle:
                            Text(_currencyDisplayLabel(context, preferences)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showCurrencyPicker(context, ref, preferences),
                      ),
                      Divider(height: 1, indent: 56, color: colors.border),
                      ListTile(
                        key: const ValueKey('theme_setting_tile'),
                        leading: const Icon(Icons.palette_outlined),
                        title: Text(context.l10n.appearanceLabel),
                        subtitle: Text(
                          _themeDisplayLabel(context, preferences.themeMode),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showThemePicker(context, ref, preferences),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(label: context.l10n.accountAndPlusSection),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.workspace_premium_outlined),
                        title: Text(context.l10n.plusTitle),
                        subtitle: Text(
                          entitlement == Entitlement.plus
                              ? context.l10n.plusActiveSubtitle
                              : '${context.l10n.plusInactiveSubtitle}\n${context.l10n.plusFreeQuotaSubtitle(remainingFreeAi, AiQuotaNotifier.defaultFreeLimit)}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _openPaywall(ref),
                      ),
                      Divider(height: 1, indent: 56, color: colors.border),
                      ListTile(
                        leading: const Icon(Icons.cloud_done_outlined),
                        title: Text(context.l10n.cloudSyncAccountTitle),
                        subtitle: Text(
                          (user != null && !user.isAnonymous)
                              ? (user.email ?? context.l10n.cloudSyncSignedIn)
                              : context.l10n.cloudSyncOptionalSubtitle,
                        ),
                        trailing: (user != null && !user.isAnonymous)
                            ? TextButton(
                                onPressed: () => handleSignOut(
                                  analytics: ref.read(analyticsServiceProvider),
                                  preferences: preferences,
                                ),
                                child: Text(context.l10n.signOutLabel),
                              )
                            : const Icon(Icons.chevron_right_rounded),
                        onTap: (user != null && !user.isAnonymous)
                            ? null
                            : () => pushAuthScreen(Navigator.of(context)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(label: context.l10n.about_screen_title),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: Text(context.l10n.contact_title),
                        subtitle: Text(context.l10n.contact_subtitle),
                        onTap: () {
                          _logEvent(ref, AnalyticsEvents.aboutScreenEmailTapped);
                          launchUrl(Uri.parse('mailto:contact@apricuslabs.dev'));
                        },
                      ),
                      Divider(height: 1, indent: 56, color: colors.border),
                      ListTile(
                        leading: const Icon(Icons.alternate_email_rounded),
                        title: Text(context.l10n.twitter_title),
                        subtitle: Text(context.l10n.twitter_handle),
                        onTap: () {
                          _logEvent(ref, AnalyticsEvents.aboutScreenTwitterTapped);
                          launchUrl(Uri.parse('https://twitter.com/accountantapp'));
                        },
                      ),
                      Divider(height: 1, indent: 56, color: colors.border),
                      ListTile(
                        leading: const Icon(Icons.photo_camera_outlined),
                        title: Text(context.l10n.instagram_title),
                        subtitle: Text(context.l10n.instagram_handle),
                        onTap: () {
                          _logEvent(ref, AnalyticsEvents.aboutScreenInstagramTapped);
                          launchUrl(
                            Uri.parse('https://instagram.com/supersimpleaccountant'),
                          );
                        },
                      ),
                      Divider(height: 1, indent: 56, color: colors.border),
                      ListTile(
                        leading: const Icon(Icons.attribution_outlined),
                        title: Text(context.l10n.attributions_title),
                        subtitle: Text(context.l10n.attributions_subtitle),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              settings: const RouteSettings(
                                name: '/attributions',
                              ),
                              builder: (_) => const AttributionsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      _logEvent(ref, AnalyticsEvents.aboutScreenWebsiteTapped);
                      launchUrl(Uri.parse('https://simpleaccountant.app'));
                    },
                    child: Text(
                      'simpleaccountant.app · ${context.l10n.copyright_text.replaceAll('\n', ' ')}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _currencyDisplayLabel(
    BuildContext context,
    AppPreferences preferences,
  ) {
    if (preferences.currencyCode == null) {
      return context.l10n.currencyAutoLabel;
    }

    for (final option in supportedCurrencies) {
      if (option.code == preferences.currencyCode) {
        return option.label;
      }
    }

    return preferences.currencyCode!;
  }

  String _themeDisplayLabel(BuildContext context, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return context.l10n.themeLight;
      case ThemeMode.dark:
        return context.l10n.themeDark;
      case ThemeMode.system:
        return context.l10n.themeSystem;
    }
  }

  Future<void> _openPaywall(WidgetRef ref) async {
    final analytics = ref.read(analyticsServiceProvider);
    unawaited(
      analytics.track(
        AnalyticsEvents.paywallPresented,
        properties: {AnalyticsParameters.source: 'settings'},
      ),
    );

    try {
      final result = await RevenueCatUI.presentPaywall(displayCloseButton: true);
      unawaited(
        analytics.track(
          AnalyticsEvents.paywallResult,
          properties: {
            AnalyticsParameters.source: 'settings',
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
            AnalyticsParameters.source: 'settings',
            AnalyticsParameters.result: 'error',
          },
        ),
      );
      rethrow;
    }
  }

  void _logEvent(
    WidgetRef ref,
    String eventName, {
    Map<String, Object?>? properties,
  }) {
    unawaited(
      ref.read(analyticsServiceProvider).track(
            eventName,
            properties: properties,
          ),
    );
  }

  static Future<void> handleSignOut({
    required AnalyticsService analytics,
    required AppPreferences preferences,
    Future<void> Function()? signOut,
    Duration flushTimeout = const Duration(seconds: 2),
  }) async {
    await analytics.track(AnalyticsEvents.signOutCompleted);
    await analytics.flush().timeout(
      flushTimeout,
      onTimeout: () {},
    );
    await analytics.reset();
    await analytics.registerSuperProperties(
      buildBaselineSuperProperties(
        languageCode: PlatformDispatcher.instance.locale.languageCode,
        currencyCode: preferences.currencyCode ?? 'auto',
        themeMode: preferences.themeMode.name,
      ),
    );
    await (signOut ?? FirebaseAuth.instance.signOut)();
  }

  Future<void> _showCurrencyPicker(
    BuildContext context,
    WidgetRef ref,
    AppPreferences preferences,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  context.l10n.selectCurrencyTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ListTile(
                title: Text(context.l10n.currencyAutoLabel),
                trailing: preferences.currencyCode == null
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () {
                  ref
                      .read(appPreferencesProvider.notifier)
                      .setCurrencyCode(null);
                  _logEvent(
                    ref,
                    AnalyticsEvents.currencyChanged,
                    properties: {AnalyticsParameters.currencyCode: 'auto'},
                  );
                  Navigator.of(sheetContext).pop();
                },
              ),
              for (final option in supportedCurrencies)
                ListTile(
                  leading: Text(
                    option.symbol,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  title: Text(option.label),
                  trailing: preferences.currencyCode == option.code
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setCurrencyCode(option.code);
                    _logEvent(
                      ref,
                      AnalyticsEvents.currencyChanged,
                      properties: {
                        AnalyticsParameters.currencyCode: option.code,
                      },
                    );
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    AppPreferences preferences,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  context.l10n.appearanceLabel,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final mode in ThemeMode.values)
                ListTile(
                  title: Text(_themeDisplayLabel(context, mode)),
                  trailing: preferences.themeMode == mode
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setThemeMode(mode);
                    _logEvent(
                      ref,
                      AnalyticsEvents.themeChanged,
                      properties: {AnalyticsParameters.themeMode: mode.name},
                    );
                    Navigator.of(sheetContext).pop();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _BrandHeaderCard extends StatelessWidget {
  final String appName;
  final String version;
  final bool isPlus;

  const _BrandHeaderCard({
    required this.appName,
    required this.version,
    required this.isPlus,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              Assets.appIconRounded,
              width: 52,
              height: 52,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  version.isNotEmpty
                      ? 'Version $version${isPlus ? ' · Plus' : ''}'
                      : (isPlus ? 'Plus' : 'Free'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: context.appColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(children: children),
      ),
    );
  }
}
