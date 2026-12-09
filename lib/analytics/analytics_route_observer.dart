import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics_events.dart';

class AnalyticsRouteObserver extends NavigatorObserver {
  final AnalyticsService _analytics;

  AnalyticsRouteObserver({required AnalyticsService analytics})
      : _analytics = analytics;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _trackRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    if (newRoute != null) {
      _trackRoute(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);

    if (previousRoute != null) {
      _trackRoute(previousRoute);
    }
  }

  void _trackRoute(Route<dynamic> route) {
    if (route is! PageRoute) return;

    final screenName = route.settings.name?.trim();

    if (screenName == null || screenName.isEmpty) return;

    unawaited(
      _analytics.track(
        AnalyticsEvents.screenViewed,
        properties: {AnalyticsParameters.screenName: screenName},
      ),
    );
  }
}
