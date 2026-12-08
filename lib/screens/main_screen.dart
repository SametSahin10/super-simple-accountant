import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/controllers/entry_capture_controller.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/screens/home_screen.dart';
import 'package:super_simple_accountant/screens/onboarding_screen.dart';
import 'package:super_simple_accountant/screens/reports_screen.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/onboarding_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/widgets/main_bottom_bar.dart';
import 'package:super_simple_accountant/widgets/main_voice_fab.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userAsyncValue = ref.watch(userStreamProvider);
    final onboardingCompleted = ref.watch(onboardingProvider);
    final entriesState = ref.watch(entriesStateProvider);

    if (userAsyncValue.isLoading || onboardingCompleted == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userAsyncValue.hasError) {
      return const Scaffold(
        body: Center(child: Text('An error occurred.')),
      );
    }

    if (!onboardingCompleted && entriesState.entries.isEmpty) {
      return const OnboardingScreen();
    }

    const screens = [
      HomeScreen(),
      ReportsScreen(),
    ];

    final captureController = EntryCaptureController(
      context: context,
      ref: ref,
    );

    return Scaffold(
      extendBody: true,
      body: screens[_selectedIndex],
      floatingActionButton: MainVoiceFab(
        label: context.l10n.voiceAction,
        onTap: captureController.startVoiceCapture,
        onLongPress: captureController.showQuickCaptureMenu,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: MainBottomBar(
        selectedIndex: _selectedIndex,
        onTabSelected: _onDestinationSelected,
      ),
    );
  }

  void _onDestinationSelected(int index) {
    _logBottomNavBarItemTap(index);
    setState(() => _selectedIndex = index);
  }

  void _logBottomNavBarItemTap(int index) {
    if (Firebase.apps.isEmpty) return;

    final tabNames = ['home', 'reports'];
    final bottomTabName =
        (index >= 0 && index < tabNames.length) ? tabNames[index] : 'unknown';

    FirebaseAnalytics.instance.logEvent(
      name: AnalyticsEvents.bottomNavigationBarItemTapped,
      parameters: {
        AnalyticsParameters.bottomTabName: bottomTabName,
      },
    );
  }
}
