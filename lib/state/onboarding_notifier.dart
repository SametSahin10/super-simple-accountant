import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'onboarding_notifier.g.dart';

@Riverpod(keepAlive: true)
class OnboardingNotifier extends _$OnboardingNotifier {
  static const String completedKey = 'onboarding_completed_v1';

  bool _hasExplicitUpdate = false;

  @override
  bool? build() {
    _loadStatus();
    return null;
  }

  Future<void> _loadStatus() async {
    final prefs = await SharedPreferences.getInstance();

    if (!ref.mounted || _hasExplicitUpdate) return;

    state = prefs.getBool(completedKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    _hasExplicitUpdate = true;
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(completedKey, true);
  }

  Future<void> resetOnboarding() async {
    _hasExplicitUpdate = true;
    state = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(completedKey, false);
  }
}
