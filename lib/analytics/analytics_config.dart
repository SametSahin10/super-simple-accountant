import 'package:flutter/foundation.dart';

class AnalyticsConfig {
  final String mixpanelToken;
  final String? mixpanelServerUrl;
  final bool isDebugTrackingEnabled;
  final bool isMixpanelDisabled;
  final bool isDebug;

  const AnalyticsConfig({
    required this.mixpanelToken,
    required this.mixpanelServerUrl,
    required this.isDebugTrackingEnabled,
    this.isMixpanelDisabled = false,
    required this.isDebug,
  });

  /// Reads Mixpanel configuration with `--dart-define` taking precedence
  /// over values loaded from `environment/.env`.
  factory AnalyticsConfig.fromEnvironment({
    Map<String, String> env = const {},
    bool isDebug = kDebugMode,
  }) {
    const defineToken = String.fromEnvironment('MIXPANEL_TOKEN');
    final token = defineToken.isNotEmpty
        ? defineToken.trim()
        : (env['MIXPANEL_TOKEN'] ?? '').trim();

    const defineServerUrl = String.fromEnvironment('MIXPANEL_SERVER_URL');
    final rawServerUrl = defineServerUrl.isNotEmpty
        ? defineServerUrl.trim()
        : (env['MIXPANEL_SERVER_URL'] ?? '').trim();
    final serverUrl = rawServerUrl.isEmpty ? null : rawServerUrl;

    const defineDebugTracking = bool.fromEnvironment('MIXPANEL_DEBUG_TRACKING');
    final envDebugTracking =
        (env['MIXPANEL_DEBUG_TRACKING'] ?? '').trim().toLowerCase() == 'true';

    const defineDisabled = bool.fromEnvironment('MIXPANEL_DISABLED');
    final envDisabled =
        (env['MIXPANEL_DISABLED'] ?? '').trim().toLowerCase() == 'true';

    return AnalyticsConfig(
      mixpanelToken: token,
      mixpanelServerUrl: serverUrl,
      isDebugTrackingEnabled: defineDebugTracking || envDebugTracking,
      isMixpanelDisabled: defineDisabled || envDisabled,
      isDebug: isDebug,
    );
  }

  bool get isMixpanelEnabled =>
      !isMixpanelDisabled &&
      mixpanelToken.isNotEmpty &&
      (!isDebug || isDebugTrackingEnabled);
}
