import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/screens/add_entry_screen.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_colors.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/utility_functions.dart';

class EntryListTile extends ConsumerWidget {
  final Entry entry;

  const EntryListTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final hasDescription =
        entry.description != null && entry.description!.trim().isNotEmpty;

    final titleText =
        hasDescription ? entry.description!.trim() : context.l10n.noDescription;

    final currencyFormatter = ref.watch(currencyFormatterProvider);
    final formattedValue = currencyFormatter!.format(entry.amount.abs());
    final amountText =
        entry.amount.isNegative ? '-$formattedValue' : '+$formattedValue';

    final categoryId = entry.category?.id ?? 7;
    final categoryAccent = AppColors.categoryAccent(categoryId);
    final categoryIcon = categoryIcons[categoryId] ?? Icons.category_rounded;
    final categoryLabel = entry.category != null
        ? getTranslatedCategoryName(context, categoryId)
        : context.l10n.categoryOther;

    final localeTag = Localizations.localeOf(context).toString();
    final timeLabel = DateFormat.jm(localeTag).format(entry.createdAt);

    return Dismissible(
      key: ValueKey(entry.id ?? entry.createdAt.toIso8601String()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.expense,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) => showConfirmDeletingEntryDialog(context),
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          ref.read(entriesStateProvider.notifier).deleteEntry(entry);
        }
      },
      child: InkWell(
        onTap: () => _openEditEntry(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: categoryAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(categoryIcon, color: categoryAccent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$categoryLabel · $timeLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amountText,
                style: AppTheme.tabularAmountStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: entry.amount.isNegative ? colors.expense : colors.income,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditEntry(BuildContext context, WidgetRef ref) {
    unawaited(
      ref.read(analyticsServiceProvider).track(
            AnalyticsEvents.entryListTileTapped,
          ),
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/edit_entry'),
        builder: (_) => AddEntryScreen(existingEntry: entry),
      ),
    );
  }
}
