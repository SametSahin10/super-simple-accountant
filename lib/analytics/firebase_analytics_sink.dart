import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';

class FirebaseAnalyticsSink implements AnalyticsService {
  static const int _maxEventNameLength = 40;
  static const int _maxEventParamNameLength = 40;
  static const int _maxEventParamCount = 25;
  static const int _maxPropertyNameLength = 24;
  static const int _maxPropertyValueLength = 36;

  final FirebaseAnalytics? _analyticsOverride;
  final bool Function() _isFirebaseInitialized;
  final Map<String, Object?> _defaultParameters = {};

  FirebaseAnalyticsSink({
    FirebaseAnalytics? analytics,
    bool Function()? isFirebaseInitialized,
  })  : _analyticsOverride = analytics,
        _isFirebaseInitialized =
            isFirebaseInitialized ?? (() => Firebase.apps.isNotEmpty);

  FirebaseAnalytics? get _analytics {
    if (_analyticsOverride != null) return _analyticsOverride;

    if (!_isFirebaseInitialized()) return null;

    return FirebaseAnalytics.instance;
  }

  @override
  Future<void> track(
    String eventName, {
    Map<String, Object?>? properties,
  }) async {
    final analytics = _analytics;

    if (analytics == null) return;

    final sanitizedName = _sanitizeIdentifier(eventName, _maxEventNameLength);

    if (sanitizedName.isEmpty) return;

    try {
      final sanitized = _sanitizeEventParameters(properties);

      await analytics.logEvent(
        name: sanitizedName,
        parameters: sanitized == null || sanitized.isEmpty ? null : sanitized,
      );
    } catch (error) {
      debugPrint('Firebase track failed for $sanitizedName: $error');
    }
  }

  @override
  Future<void> identify(String userId) async {
    final analytics = _analytics;
    final trimmedUserId = userId.trim();

    if (analytics == null || trimmedUserId.isEmpty) return;

    try {
      await analytics.setUserId(id: trimmedUserId);
    } catch (error) {
      debugPrint('Firebase identify failed: $error');
    }
  }

  @override
  Future<void> registerSuperProperties(Map<String, Object?> properties) async {
    final analytics = _analytics;

    if (analytics == null) return;

    final sanitized = _sanitizeEventParameters(properties);

    if (sanitized == null || sanitized.isEmpty) return;

    _defaultParameters.addAll(sanitized);

    try {
      await analytics.setDefaultEventParameters(
        Map<String, Object?>.from(_defaultParameters),
      );
    } catch (error) {
      debugPrint('Firebase registerSuperProperties failed: $error');
    }
  }

  @override
  Future<void> setUserProperties(Map<String, Object?> properties) async {
    final analytics = _analytics;

    if (analytics == null) return;

    for (final entry in properties.entries) {
      if (entry.value == null) continue;

      final name = _sanitizeIdentifier(entry.key, _maxPropertyNameLength);

      if (name.isEmpty) continue;

      final value = _sanitizeUserPropertyValue(entry.value!);

      try {
        await analytics.setUserProperty(name: name, value: value);
      } catch (error) {
        debugPrint('Firebase setUserProperty failed for $name: $error');
      }
    }
  }

  /// Firebase Analytics batches and dispatches events natively on app
  /// lifecycle transitions, so no explicit client-side flush call is needed.
  @override
  Future<void> flush() async {}

  @override
  Future<void> reset() async {
    _defaultParameters.clear();

    final analytics = _analytics;

    if (analytics == null) return;

    try {
      await analytics.resetAnalyticsData();
    } catch (error) {
      debugPrint('Firebase resetAnalyticsData failed: $error');
    }

    try {
      await analytics.setDefaultEventParameters(null);
    } catch (error) {
      debugPrint('Firebase clear default event parameters failed: $error');
    }
  }

  Map<String, Object>? _sanitizeEventParameters(
    Map<String, Object?>? properties,
  ) {
    if (properties == null) return null;

    final sanitized = <String, Object>{};

    for (final entry in properties.entries) {
      if (sanitized.length >= _maxEventParamCount) break;

      final value = entry.value;

      if (value == null) continue;

      final key = _sanitizeIdentifier(entry.key, _maxEventParamNameLength);

      if (key.isEmpty) continue;

      if (value is String || value is num) {
        sanitized[key] = value;
      } else if (value is bool) {
        sanitized[key] = value ? 'true' : 'false';
      } else {
        sanitized[key] = value.toString();
      }
    }

    return sanitized;
  }

  String _sanitizeIdentifier(String rawName, int maxLength) {
    var normalized = rawName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]'), '_');

    if (normalized.isEmpty) return '';

    if (RegExp(r'^[0-9_]').hasMatch(normalized)) {
      normalized = 'p_$normalized';
    }

    if (normalized.length <= maxLength) return normalized;

    return normalized.substring(0, maxLength);
  }

  String _sanitizeUserPropertyValue(Object rawValue) {
    final text = rawValue.toString();

    if (text.length <= _maxPropertyValueLength) return text;

    return text.substring(0, _maxPropertyValueLength);
  }
}
