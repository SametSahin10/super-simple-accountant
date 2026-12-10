import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

typedef MixpanelOperation = Future<void> Function(Mixpanel client);

class MixpanelAnalyticsHolder {
  static const int maxBufferedOperations = 50;

  Mixpanel? client;
  bool _isUnavailable = false;
  final List<MixpanelOperation> _pendingOperations = [];

  int get pendingOperationCount => _pendingOperations.length;

  Future<void> runOrBuffer(MixpanelOperation operation) async {
    final activeClient = client;

    if (activeClient != null) {
      await operation(activeClient);
      return;
    }

    if (_isUnavailable) return;

    if (_pendingOperations.length >= maxBufferedOperations) {
      _pendingOperations.removeAt(0);
    }

    _pendingOperations.add(operation);
  }

  Future<void> attach(Mixpanel initializedClient) async {
    client = initializedClient;
    _isUnavailable = false;

    final queued = List<MixpanelOperation>.from(_pendingOperations);
    _pendingOperations.clear();

    for (final operation in queued) {
      try {
        await operation(initializedClient);
      } catch (error) {
        debugPrint('Mixpanel buffered operation replay failed: $error');
      }
    }
  }

  void clearPending() {
    _pendingOperations.clear();
  }

  void markUnavailable() {
    _isUnavailable = true;
    _pendingOperations.clear();
  }
}
