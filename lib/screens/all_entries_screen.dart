import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_simple_accountant/controllers/export_entries_controller.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/widgets/entry_list_tile.dart';

class AllEntriesScreen extends ConsumerWidget {
  const AllEntriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesStateModel = ref.watch(entriesStateProvider);
    final copyOfAllEntries = List<Entry>.from(entriesStateModel.entries)
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));

    final currencyFormatter = ref.watch(currencyFormatterProvider)!;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.allEntries),
        actions: [
          if (copyOfAllEntries.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: context.l10n.exportEntries,
              onPressed: () {
                ExportEntriesController(currencyFormatter: currencyFormatter)
                    .showExportFormatSheet(context, copyOfAllEntries);
              },
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: copyOfAllEntries.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.no_entries_found,
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: copyOfAllEntries.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, indent: 64, color: colors.border),
                  itemBuilder: (context, index) =>
                      EntryListTile(entry: copyOfAllEntries[index]),
                ),
        ),
      ),
    );
  }
}
