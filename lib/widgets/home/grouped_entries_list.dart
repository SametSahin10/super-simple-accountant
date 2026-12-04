import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/widgets/entry_list_tile.dart';

class GroupedEntriesList extends StatelessWidget {
  final List<Entry> entries;
  final VoidCallback onAddFirstEntry;

  const GroupedEntriesList({
    super.key,
    required this.entries,
    required this.onAddFirstEntry,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return _EmptyMonthState(onAddFirstEntry: onAddFirstEntry);
    }

    final groupedEntries = _groupEntriesByDate(entries);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groupedEntries.entries) ...[
          _DateSectionHeader(label: _formatSectionDate(context, group.key)),
          const SizedBox(height: 8),
          _GroupedEntriesCard(entries: group.value),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Map<DateTime, List<Entry>> _groupEntriesByDate(List<Entry> source) {
    final grouped = <DateTime, List<Entry>>{};

    for (final entry in source) {
      final dateKey = DateTime(
        entry.createdAt.year,
        entry.createdAt.month,
        entry.createdAt.day,
      );

      grouped.putIfAbsent(dateKey, () => []).add(entry);
    }

    return grouped;
  }

  String _formatSectionDate(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) return context.l10n.todayLabel;

    if (date == yesterday) return context.l10n.yesterdayLabel;

    final localeTag = Localizations.localeOf(context).toString();

    return DateFormat('EEE, MMM d', localeTag).format(date);
  }
}

class _DateSectionHeader extends StatelessWidget {
  final String label;

  const _DateSectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _GroupedEntriesCard extends StatelessWidget {
  final List<Entry> entries;

  const _GroupedEntriesCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            for (var index = 0; index < entries.length; index++) ...[
              EntryListTile(entry: entries[index]),
              if (index < entries.length - 1)
                Divider(height: 1, indent: 64, color: colors.border),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyMonthState extends StatelessWidget {
  final VoidCallback onAddFirstEntry;

  const _EmptyMonthState({required this.onAddFirstEntry});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            context.l10n.noEntriesThisMonth,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.noEntriesThisMonthHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAddFirstEntry,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(context.l10n.addEntry),
          ),
        ],
      ),
    );
  }
}
