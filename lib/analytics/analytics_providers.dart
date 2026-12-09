import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics/composite_analytics_service.dart';
import 'package:super_simple_accountant/analytics/firebase_analytics_sink.dart';
import 'package:super_simple_accountant/analytics/mixpanel_analytics_holder.dart';
import 'package:super_simple_accountant/analytics/mixpanel_analytics_sink.dart';

final mixpanelAnalyticsHolderProvider = Provider<MixpanelAnalyticsHolder>(
  (ref) => MixpanelAnalyticsHolder(),
);

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final holder = ref.watch(mixpanelAnalyticsHolderProvider);

  return CompositeAnalyticsService([
    MixpanelAnalyticsSink(holder),
    FirebaseAnalyticsSink(),
  ]);
});
