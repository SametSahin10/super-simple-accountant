enum ReviewPromptSource {
  manual('manual'),
  voice('voice'),
  receipt('receipt');

  final String analyticsValue;

  const ReviewPromptSource(this.analyticsValue);
}

enum ReviewPromptEvaluationOutcome {
  requested('requested'),
  thresholdNotMet('threshold_not_met'),
  cooldownActive('cooldown_active'),
  unavailable('unavailable'),
  error('error');

  final String analyticsValue;

  const ReviewPromptEvaluationOutcome(this.analyticsValue);
}

abstract interface class InAppReviewGateway {
  Future<bool> isAvailable();

  Future<void> requestReview();
}
