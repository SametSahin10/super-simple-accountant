import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/controllers/export_entries_controller.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category_spend.dart';
import 'package:super_simple_accountant/screens/about_screen.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/widgets/reports/category_breakdown_card.dart';
import 'package:super_simple_accountant/widgets/reports/income_expense_trend_card.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesStateModel = ref.watch(entriesStateProvider);

    if (entriesStateModel.widgetState == WidgetState.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final entries = entriesStateModel.entries;
    final currencyFormatter = ref.watch(currencyFormatterProvider)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.reports_screen_title),
        actions: [
          if (entries.isNotEmpty)
            IconButton(
              key: const ValueKey('reports_export_button'),
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: context.l10n.exportEntries,
              onPressed: () {
                ExportEntriesController(
                  currencyFormatter: currencyFormatter,
                  analyticsService: ref.read(analyticsServiceProvider),
                ).showExportFormatSheet(context, entries);
              },
            ),
          IconButton(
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
      body: entries.isEmpty
          ? _EmptyReportsState(message: context.l10n.no_entries_found)
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                  children: [
                    IncomeExpenseTrendCard(
                      entries: entries,
                      currencyFormatter: currencyFormatter,
                    ),
                    const SizedBox(height: 16),
                    CategoryBreakdownCard(
                      items: buildCategoryBreakdown(entries),
                      currencyFormatter: currencyFormatter,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _EmptyReportsState extends StatelessWidget {
  final String message;

  const _EmptyReportsState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/animations/sleeping_cat.json',
              width: 240,
            ),
            const SizedBox(height: 24),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
