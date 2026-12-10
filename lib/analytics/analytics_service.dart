abstract interface class AnalyticsService {
  Future<void> track(String eventName, {Map<String, Object?>? properties});

  Future<void> identify(String userId);

  Future<void> registerSuperProperties(Map<String, Object?> properties);

  Future<void> setUserProperties(Map<String, Object?> properties);

  Future<void> flush();

  Future<void> reset();
}
