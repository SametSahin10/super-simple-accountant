import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/assets.dart';
import 'package:super_simple_accountant/colors.dart';
import 'package:super_simple_accountant/screens/add_entry_screen.dart';

class AddEntryFab extends ConsumerWidget {
  const AddEntryFab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      color: primaryColor,
      onPressed: () {
        unawaited(
          ref.read(analyticsServiceProvider).track(
                AnalyticsEvents.addEntryButtonPressed,
              ),
        );

        pushAddEntryScreen(context);
      },
      icon: Image.asset(Assets.fountainPen, scale: 3.8),
    );
  }
}

void pushAddEntryScreen(BuildContext context) async {
  Navigator.push(
    context,
    MaterialPageRoute(
      settings: const RouteSettings(name: '/add_entry'),
      builder: (_) => const AddEntryScreen(),
    ),
  );
}
