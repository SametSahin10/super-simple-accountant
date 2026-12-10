import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:super_simple_accountant/analytics/analytics_config.dart';
import 'package:super_simple_accountant/analytics/analytics_environment.dart';
import 'package:super_simple_accountant/analytics/analytics_types.dart';
import 'package:super_simple_accountant/analytics/mixpanel_analytics_holder.dart';

class AnalyticsBootstrap {
  static Future<void> initialize({
    required AnalyticsConfig config,
    required MixpanelAnalyticsHolder holder,
    Duration timeout = const Duration(seconds: 5),
    Map<String, Object>? superProperties,
    Future<void> Function()? onInitialized,
    MixpanelInitFn? initMixpanel,
  }) async {
    if (!config.isMixpanelEnabled) {
      holder.markUnavailable();
      return;
    }

    final initFn = initMixpanel ?? _defaultInitMixpanel;

    try {
      final client = await initFn(
        config.mixpanelToken,
        trackAutomaticEvents: false,
        superProperties: superProperties ?? buildBaselineSuperProperties(),
        serverURL: config.mixpanelServerUrl,
      ).timeout(timeout);

      await holder.attach(client);

      if (onInitialized != null) {
        await onInitialized();
      }
    } on TimeoutException {
      holder.markUnavailable();
      debugPrint(
        'Mixpanel initialization timed out after ${timeout.inSeconds}s.',
      );
    } catch (error) {
      holder.markUnavailable();
      debugPrint('Mixpanel initialization failed: $error');
    }
  }

  static Future<Mixpanel> _defaultInitMixpanel(
    String token, {
    required bool trackAutomaticEvents,
    Map<String, dynamic>? superProperties,
    String? serverURL,
  }) {
    return Mixpanel.init(
      token,
      trackAutomaticEvents: trackAutomaticEvents,
      superProperties: superProperties,
      serverURL: serverURL,
    );
  }
}
