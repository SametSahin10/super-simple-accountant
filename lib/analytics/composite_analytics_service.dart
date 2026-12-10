import 'package:flutter/foundation.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';

class CompositeAnalyticsService implements AnalyticsService {
  final List<AnalyticsService> _sinks;

  const CompositeAnalyticsService(this._sinks);

  @override
  Future<void> track(
    String eventName, {
    Map<String, Object?>? properties,
  }) async {
    await _fanOut(
      'track($eventName)',
      (sink) => sink.track(eventName, properties: properties),
    );
  }

  @override
  Future<void> identify(String userId) async {
    await _fanOut('identify', (sink) => sink.identify(userId));
  }

  @override
  Future<void> registerSuperProperties(Map<String, Object?> properties) async {
    await _fanOut(
      'registerSuperProperties',
      (sink) => sink.registerSuperProperties(properties),
    );
  }

  @override
  Future<void> setUserProperties(Map<String, Object?> properties) async {
    await _fanOut(
      'setUserProperties',
      (sink) => sink.setUserProperties(properties),
    );
  }

  @override
  Future<void> flush() async {
    await _fanOut('flush', (sink) => sink.flush());
  }

  @override
  Future<void> reset() async {
    await _fanOut('reset', (sink) => sink.reset());
  }

  Future<void> _fanOut(
    String operation,
    Future<void> Function(AnalyticsService sink) action,
  ) async {
    for (final sink in _sinks) {
      try {
        await action(sink);
      } catch (error) {
        debugPrint('Analytics sink failed during $operation: $error');
      }
    }
  }
}
