import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/widgets/entry_list_tile.dart';

class GroupedEntriesList extends StatelessWidget {
  final List<Entry> entries;
  final VoidCallback onAddFirstEntry;
  final VoidCallback? onViewAllEntries;

  const GroupedEntriesList({
    super.key,
    required this.entries,
    required this.onAddFirstEntry,
    this.onViewAllEntries,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const _EmptyMonthState();
    }

    final groupedEntries = _groupEntriesByDate(entries).entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < groupedEntries.length; index++) ...[
          _DateSectionHeader(
            label: _formatSectionDate(context, groupedEntries[index].key),
            onViewAllEntries: index == 0 ? onViewAllEntries : null,
          ),
          const SizedBox(height: 8),
          _GroupedEntriesCard(entries: groupedEntries[index].value),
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
  final VoidCallback? onViewAllEntries;

  const _DateSectionHeader({
    required this.label,
    this.onViewAllEntries,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          if (onViewAllEntries != null)
            InkWell(
              key: const ValueKey('view_all_entries_button'),
              borderRadius: BorderRadius.circular(8),
              onTap: onViewAllEntries,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.allEntries,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: primaryColor,
                    ),
                  ],
                ),
              ),
            ),
        ],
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
  const _EmptyMonthState();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            color: colors.textSecondary.withValues(alpha: 0.7),
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.noEntriesShort,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
