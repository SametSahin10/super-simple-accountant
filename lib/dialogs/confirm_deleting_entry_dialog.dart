import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/extensions.dart';

class ConfirmDeletingEntryDialog extends ConsumerWidget {
  const ConfirmDeletingEntryDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.read(analyticsServiceProvider);

    return AlertDialog(
      title: Text(context.l10n.deleteEntryDialogTitle),
      content: Text(
        context.l10n.deleteEntryDialogContent,
        style: const TextStyle(fontSize: 16),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            unawaited(analytics.track(AnalyticsEvents.cancelDeletingEntryDialog));
            Navigator.of(context).pop(false);
          },
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () {
            unawaited(analytics.track(AnalyticsEvents.confirmDeletingEntryDialog));
            Navigator.of(context).pop(true);
          },
          child: Text(context.l10n.deleteEntry),
        ),
      ],
    );
  }
}
