import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/constants.dart';
import 'package:super_simple_accountant/services/review_prompt_types.dart';

class PlatformInAppReviewGateway implements InAppReviewGateway {
  const PlatformInAppReviewGateway();

  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();
}

class ReviewPromptService {
  static const lastRequestedAtKey = 'review_prompt_last_requested_at_ms';
  static const defaultPromptDelay = Duration(seconds: 2);
  static const defaultCooldown = Duration(days: 90);

  final InAppReviewGateway _gateway;
  final Future<SharedPreferences> Function() _loadPreferences;
  final AnalyticsService _analyticsService;
  final DateTime Function() _clock;
  final Duration _promptDelay;
  final Duration _cooldown;

  ReviewPromptService({
    required InAppReviewGateway gateway,
    required AnalyticsService analyticsService,
    Future<SharedPreferences> Function()? loadPreferences,
    DateTime Function()? clock,
    Duration promptDelay = defaultPromptDelay,
    Duration cooldown = defaultCooldown,
  })  : _gateway = gateway,
        _analyticsService = analyticsService,
        _loadPreferences = loadPreferences ?? SharedPreferences.getInstance,
        _clock = clock ?? DateTime.now,
        _promptDelay = promptDelay,
        _cooldown = cooldown;

  Future<ReviewPromptEvaluationOutcome> evaluateAndRequestReview({
    required int totalEntryCount,
    required ReviewPromptSource source,
  }) async {
    if (totalEntryCount < entryThresholdToRequestInAppReview) {
      return _recordOutcome(
        outcome: ReviewPromptEvaluationOutcome.thresholdNotMet,
        source: source,
        totalEntryCount: totalEntryCount,
      );
    }

    final preferences = await _loadPreferences();
    final isSuppressedByCooldown = _isWithinCooldown(preferences);

    if (isSuppressedByCooldown) {
      return _recordOutcome(
        outcome: ReviewPromptEvaluationOutcome.cooldownActive,
        source: source,
        totalEntryCount: totalEntryCount,
      );
    }

    if (_promptDelay > Duration.zero) {
      await Future<void>.delayed(_promptDelay);
    }

    return _requestReviewFromGateway(
      preferences: preferences,
      source: source,
      totalEntryCount: totalEntryCount,
    );
  }

  bool _isWithinCooldown(SharedPreferences preferences) {
    final lastRequestedAtMs = preferences.getInt(lastRequestedAtKey);

    if (lastRequestedAtMs == null) {
      return false;
    }

    final elapsedMs = _clock().millisecondsSinceEpoch - lastRequestedAtMs;
    return elapsedMs < _cooldown.inMilliseconds;
  }

  Future<ReviewPromptEvaluationOutcome> _requestReviewFromGateway({
    required SharedPreferences preferences,
    required ReviewPromptSource source,
    required int totalEntryCount,
  }) async {
    ReviewPromptEvaluationOutcome outcome;

    try {
      final isReviewAvailable = await _gateway.isAvailable();

      if (!isReviewAvailable) {
        outcome = ReviewPromptEvaluationOutcome.unavailable;
      } else {
        await _gateway.requestReview();
        await preferences.setInt(
          lastRequestedAtKey,
          _clock().millisecondsSinceEpoch,
        );
        outcome = ReviewPromptEvaluationOutcome.requested;
      }
    } catch (_) {
      outcome = ReviewPromptEvaluationOutcome.error;
    }

    return _recordOutcome(
      outcome: outcome,
      source: source,
      totalEntryCount: totalEntryCount,
    );
  }

  Future<ReviewPromptEvaluationOutcome> _recordOutcome({
    required ReviewPromptEvaluationOutcome outcome,
    required ReviewPromptSource source,
    required int totalEntryCount,
  }) async {
    await _analyticsService.track(
      AnalyticsEvents.reviewPromptEvaluated,
      properties: {
        AnalyticsParameters.source: source.analyticsValue,
        AnalyticsParameters.result: outcome.analyticsValue,
        AnalyticsParameters.entryCount: totalEntryCount,
      },
    );

    return outcome;
  }
}

final reviewPromptServiceProvider = Provider<ReviewPromptService>((ref) {
  return ReviewPromptService(
    gateway: const PlatformInAppReviewGateway(),
    analyticsService: ref.watch(analyticsServiceProvider),
  );
});
