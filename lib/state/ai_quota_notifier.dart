import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'ai_quota_notifier.g.dart';

@Riverpod(keepAlive: true)
class AiQuotaNotifier extends _$AiQuotaNotifier {
  static const int defaultFreeLimit = 5;
  static const String remainingKey = 'remaining_free_ai_actions_v1';

  @override
  int build() {
    _loadSavedQuota();
    return defaultFreeLimit;
  }

  Future<void> _loadSavedQuota() async {
    final prefs = await SharedPreferences.getInstance();

    if (!ref.mounted) return;

    final saved = prefs.getInt(remainingKey);

    if (saved != null) {
      state = saved.clamp(0, defaultFreeLimit);
    }
  }

  Future<void> setRemaining(int remaining) async {
    final normalized = remaining.clamp(0, defaultFreeLimit);
    state = normalized;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(remainingKey, normalized);
  }

  Future<void> markQuotaExhausted() => setRemaining(0);
}
