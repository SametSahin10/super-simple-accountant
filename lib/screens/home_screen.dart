import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/controllers/entry_capture_controller.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/screens/about_screen.dart';
import 'package:super_simple_accountant/screens/all_entries_screen.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/widgets/home/grouped_entries_list.dart';
import 'package:super_simple_accountant/widgets/home/monthly_summary_card.dart';
import 'package:super_simple_accountant/widgets/syncing_entries_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final entitlement = ref.watch(entitlementProvider);
    final entriesState = ref.watch(entriesStateProvider);
    final colors = context.appColors;
    final captureController = EntryCaptureController(
      context: context,
      ref: ref,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                context.l10n.appTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (entitlement == Entitlement.plus) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PLUS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (entriesState.entries.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.list_alt_rounded),
              tooltip: context.l10n.allEntries,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AllEntriesScreen(),
                  ),
                );
              },
            ),
          IconButton(
            key: const ValueKey('open_settings_button'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.l10n.settingsNavLabel,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: _HomeDashboardBody(
        selectedMonth: _selectedMonth,
        onPreviousMonth: _goToPreviousMonth,
        onNextMonth: _goToNextMonth,
        canGoNext: _canGoNextMonth(),
        onAddEntry: captureController.openManualEntry,
      ),
    );
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    if (!_canGoNextMonth()) return;

    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  bool _canGoNextMonth() {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    return _selectedMonth.isBefore(currentMonth);
  }
}

class _HomeDashboardBody extends ConsumerWidget {
  final DateTime selectedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final bool canGoNext;
  final VoidCallback onAddEntry;

  const _HomeDashboardBody({
    required this.selectedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.canGoNext,
    required this.onAddEntry,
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
            const SizedBox(height: 20),
            GroupedEntriesList(
              entries: monthEntries,
              onAddFirstEntry: onAddEntry,
            ),
          ],
        ),
      ),
    );
  }
}
