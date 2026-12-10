import 'package:flutter/foundation.dart';

String resolveAnalyticsPlatform({
  bool isWeb = kIsWeb,
  TargetPlatform? targetPlatform,
}) {
  if (isWeb) return 'web';

  switch (targetPlatform ?? defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return 'ios';
    case TargetPlatform.android:
      return 'android';
    case TargetPlatform.macOS:
      return 'macos';
    case TargetPlatform.windows:
      return 'windows';
    case TargetPlatform.linux:
      return 'linux';
    case TargetPlatform.fuchsia:
      return 'fuchsia';
  }
}

String resolveAnalyticsEnvironment({
  bool isRelease = kReleaseMode,
  bool isProfile = kProfileMode,
}) {
  if (isRelease) return 'production';

  if (isProfile) return 'profile';

  return 'debug';
}

Map<String, Object> buildBaselineSuperProperties({
  String? languageCode,
  String? currencyCode,
  String? subscriptionTier,
  String? themeMode,
}) {
  final properties = <String, Object>{
    'platform': resolveAnalyticsPlatform(),
    'environment': resolveAnalyticsEnvironment(),
  };

  if (languageCode != null && languageCode.trim().isNotEmpty) {
    properties['language_code'] = languageCode.trim();
  }

  if (currencyCode != null && currencyCode.trim().isNotEmpty) {
    properties['currency_code'] = currencyCode.trim();
  }

  if (subscriptionTier != null && subscriptionTier.trim().isNotEmpty) {
    properties['subscription_tier'] = subscriptionTier.trim();
  }

  if (themeMode != null && themeMode.trim().isNotEmpty) {
    properties['theme_mode'] = themeMode.trim();
  }

  return properties;
}
