import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/extensions.dart';

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, DateTime>(
  SelectedMonthNotifier.new,
);

class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void selectMonth(DateTime date) {
    state = DateTime(date.year, date.month);
  }

  void goToPreviousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void goToNextMonth() {
    if (!canGoNext()) return;

    state = DateTime(state.year, state.month + 1);
  }

  bool canGoNext() {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    return state.isBefore(currentMonth);
  }
}

void showSavedToDifferentMonthSnackBar({
  required BuildContext context,
  required WidgetRef ref,
  required DateTime savedDate,
}) {
  final currentMonth = ref.read(selectedMonthProvider);
  final isSameMonth = savedDate.year == currentMonth.year &&
      savedDate.month == currentMonth.month;

  if (isSameMonth) return;

  final monthNotifier = ref.read(selectedMonthProvider.notifier);
  final localeTag = Localizations.localeOf(context).toString();
  final monthLabel = DateFormat.yMMMM(localeTag).format(savedDate);
  final messenger = ScaffoldMessenger.of(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.l10n.savedToMonthMessage(monthLabel)),
        action: SnackBarAction(
          label: context.l10n.viewAction,
          onPressed: () => monthNotifier.selectMonth(savedDate),
        ),
      ),
    );
}
