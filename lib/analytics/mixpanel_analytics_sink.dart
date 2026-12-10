import 'package:flutter/foundation.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics/mixpanel_analytics_holder.dart';

class MixpanelAnalyticsSink implements AnalyticsService {
  final MixpanelAnalyticsHolder _holder;

  const MixpanelAnalyticsSink(this._holder);

  @override
  Future<void> track(
    String eventName, {
    Map<String, Object?>? properties,
  }) async {
    final cleaned = _cleanProperties(properties);

    await _holder.runOrBuffer((client) async {
      try {
        await client.track(
          eventName,
          properties: cleaned == null || cleaned.isEmpty ? null : cleaned,
        );
      } catch (error) {
        debugPrint('Mixpanel track failed for $eventName: $error');
      }
    });
  }

  @override
  Future<void> identify(String userId) async {
    final trimmedUserId = userId.trim();

    if (trimmedUserId.isEmpty) return;

    await _holder.runOrBuffer((client) async {
      try {
        await client.identify(trimmedUserId);
      } catch (error) {
        debugPrint('Mixpanel identify failed: $error');
      }
    });
  }

  @override
  Future<void> registerSuperProperties(Map<String, Object?> properties) async {
    final cleaned = _cleanProperties(properties);

    if (cleaned == null || cleaned.isEmpty) return;

    await _holder.runOrBuffer((client) async {
      try {
        await client.registerSuperProperties(cleaned);
      } catch (error) {
        debugPrint('Mixpanel registerSuperProperties failed: $error');
      }
    });
  }

  @override
  Future<void> setUserProperties(Map<String, Object?> properties) async {
    final cleaned = _cleanProperties(properties);

    if (cleaned == null || cleaned.isEmpty) return;

    await _holder.runOrBuffer((client) async {
      final people = client.getPeople();

      for (final entry in cleaned.entries) {
        try {
          people.set(entry.key, entry.value);
        } catch (error) {
          debugPrint(
            'Mixpanel setUserProperties failed for ${entry.key}: $error',
          );
        }
      }
    });
  }

  @override
  Future<void> flush() async {
    final client = _holder.client;

    if (client == null) return;

    try {
      await client.flush();
    } catch (error) {
      debugPrint('Mixpanel flush failed: $error');
    }
  }

  @override
  Future<void> reset() async {
    _holder.clearPending();
    final client = _holder.client;

    if (client == null) return;

    try {
      await client.reset();
    } catch (error) {
      debugPrint('Mixpanel reset failed: $error');
    }
  }

  Map<String, dynamic>? _cleanProperties(Map<String, Object?>? properties) {
    if (properties == null) return null;

    final cleaned = <String, dynamic>{};

    for (final entry in properties.entries) {
      if (entry.value != null) {
        cleaned[entry.key] = entry.value;
      }
    }

    return cleaned;
  }
}
