import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/controllers/entry_capture_controller.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/screens/about_screen.dart';
import 'package:super_simple_accountant/screens/all_entries_screen.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/state/selected_month_notifier.dart';
import 'package:super_simple_accountant/widgets/home/grouped_entries_list.dart';
import 'package:super_simple_accountant/widgets/home/home_capture_actions.dart';
import 'package:super_simple_accountant/widgets/home/monthly_summary_card.dart';
import 'package:super_simple_accountant/widgets/syncing_entries_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final monthNotifier = ref.read(selectedMonthProvider.notifier);
    final captureController = EntryCaptureController(
      context: context,
      ref: ref,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.appTitle,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey('open_settings_button'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.l10n.settingsNavLabel,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(name: '/settings'),
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _HomeDashboardBody(
        selectedMonth: selectedMonth,
        onPreviousMonth: monthNotifier.goToPreviousMonth,
        onNextMonth: monthNotifier.goToNextMonth,
        canGoNext: monthNotifier.canGoNext(),
        onScanReceipt: captureController.startReceiptScan,
        onAddEntry: captureController.openManualEntry,
        onViewAllEntries: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/all_entries'),
              builder: (_) => const AllEntriesScreen(),
            ),
          );
        },
      ),
    );
  }
}

class _HomeDashboardBody extends ConsumerWidget {
  final DateTime selectedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final bool canGoNext;
  final VoidCallback onScanReceipt;
  final VoidCallback onAddEntry;
  final VoidCallback onViewAllEntries;

  const _HomeDashboardBody({
    required this.selectedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.canGoNext,
    required this.onScanReceipt,
    required this.onAddEntry,
    required this.onViewAllEntries,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesStateModel = ref.watch(entriesStateProvider);

    if (entriesStateModel.widgetState == WidgetState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final notifier = ref.read(entriesStateProvider.notifier);
    final monthEntries = notifier.entriesForMonth(selectedMonth);
    final summary = notifier.monthlySummary(selectedMonth);
    final currencyFormatter = ref.watch(currencyFormatterProvider)!;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
          children: [
            const SyncingEntriesWidget(),
            MonthlySummaryCard(
              selectedMonth: selectedMonth,
              summary: summary,
              currencyFormatter: currencyFormatter,
              onPreviousMonth: onPreviousMonth,
              onNextMonth: onNextMonth,
              canGoNext: canGoNext,
            ),
            const SizedBox(height: 12),
            HomeCaptureActions(
              onScanReceipt: onScanReceipt,
              onManualEntry: onAddEntry,
            ),
            const SizedBox(height: 20),
            GroupedEntriesList(
              entries: monthEntries,
              onAddFirstEntry: onAddEntry,
              onViewAllEntries:
                  entriesStateModel.entries.isNotEmpty ? onViewAllEntries : null,
            ),
          ],
        ),
      ),
    );
  }
}
