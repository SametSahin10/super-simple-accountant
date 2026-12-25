import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/services/review_prompt_service.dart';
import 'package:super_simple_accountant/services/review_prompt_types.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_colors.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:uuid/uuid.dart';

class VoiceConfirmationSheet extends ConsumerStatefulWidget {
  final VoiceParseResult result;

  const VoiceConfirmationSheet({super.key, required this.result});

  @override
  ConsumerState<VoiceConfirmationSheet> createState() =>
      _VoiceConfirmationSheetState();
}

class _VoiceConfirmationSheetState
    extends ConsumerState<VoiceConfirmationSheet> {
  late final List<_EditableVoiceDraft> _drafts;

  @override
  void initState() {
    super.initState();
    _drafts = widget.result.entries
        .map((parsed) => _EditableVoiceDraft.fromParsed(parsed))
        .toList();
  }

  @override
  void dispose() {
    for (final draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final currencySymbol =
        ref.watch(currencyFormatterProvider)?.symbol ?? '\$';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.94,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _drafts.length == 1
                            ? context.l10n.reviewVoiceEntrySingle
                            : context.l10n.reviewVoiceEntriesCount(_drafts.length),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (widget.result.transcript.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '"${widget.result.transcript}"',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: _drafts.isEmpty
                      ? Center(
                          child: Text(
                            context.l10n.noEntriesToSave,
                            style: TextStyle(color: colors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          itemCount: _drafts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _EditableVoiceEntryCard(
                              key: ValueKey('voice_draft_card_$index'),
                              index: index,
                              draft: _drafts[index],
                              currencySymbol: currencySymbol,
                              onChanged: () => setState(() {}),
                              onPickCategory: () => _pickCategory(index),
                              onPickDate: () => _pickDate(index),
                              onRemove: () => _removeDraft(index),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('save_all_voice_entries_button'),
                      onPressed: _drafts.isEmpty ? null : _saveAllEntries,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _drafts.length <= 1
                            ? context.l10n.saveEntry
                            : context.l10n.saveAllCount(_drafts.length),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _removeDraft(int index) {
    setState(() {
      final removed = _drafts.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickCategory(int index) async {
    final selected = await showModalBottomSheet<Category>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: defaultCategories.map((category) {
              return ListTile(
                leading: Icon(
                  categoryIcons[category.id] ?? Icons.category_rounded,
                  color: AppColors.categoryAccent(category.id),
                ),
                title: Text(getTranslatedCategoryName(context, category.id)),
                onTap: () => Navigator.of(sheetContext).pop(category),
              );
            }).toList(),
          ),
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() => _drafts[index].categoryId = selected.id);
  }

  Future<void> _pickDate(int index) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _drafts[index].date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked == null || !mounted) return;

    final existing = _drafts[index].date;

    setState(() {
      _drafts[index].date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        existing.hour,
        existing.minute,
      );
    });
  }

  void _saveAllEntries() {
    final notifier = ref.read(entriesStateProvider.notifier);
    final userId = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.uid
        : null;

    var savedCount = 0;

    for (final draft in _drafts) {
      final normalized =
          draft.amountController.text.trim().replaceAll(',', '.');
      final parsedAmount = double.tryParse(normalized);

      if (parsedAmount == null || parsedAmount <= 0) continue;

      final signedAmount =
          draft.isExpense ? -parsedAmount.abs() : parsedAmount.abs();

      final category = defaultCategories.firstWhere(
        (cat) => cat.id == draft.categoryId,
        orElse: () => defaultCategories.last,
      );

      final entry = Entry(
        id: const Uuid().v4(),
        userId: userId,
        amount: signedAmount,
        description: draft.descriptionController.text.trim(),
        category: category,
        createdAt: draft.date,
        source: EntrySource.voice(transcript: widget.result.transcript),
      );

      notifier.addEntry(entry);
      savedCount += 1;
    }

    if (savedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.invalidAmountError)),
      );
      return;
    }

    final totalEntryCount = ref.read(entriesStateProvider).entries.length;

    unawaited(
      ref.read(reviewPromptServiceProvider).evaluateAndRequestReview(
            totalEntryCount: totalEntryCount,
            source: ReviewPromptSource.voice,
          ),
    );

    Navigator.of(context).pop(savedCount);
  }
}

class _EditableVoiceDraft {
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  bool isExpense;
  int categoryId;
  DateTime date;

  _EditableVoiceDraft({
    required this.amountController,
    required this.descriptionController,
    required this.isExpense,
    required this.categoryId,
    required this.date,
  });

  factory _EditableVoiceDraft.fromParsed(ParsedVoiceEntry parsed) {
    final formattedAmount = parsed.amount == parsed.amount.roundToDouble()
        ? parsed.amount.toInt().toString()
        : parsed.amount.toStringAsFixed(2);

    return _EditableVoiceDraft(
      amountController: TextEditingController(text: formattedAmount),
      descriptionController: TextEditingController(text: parsed.description),
      isExpense: parsed.isExpense,
      categoryId: parsed.categoryId,
      date: parsed.date,
    );
  }

  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
  }
}

class _EditableVoiceEntryCard extends StatelessWidget {
  final int index;
  final _EditableVoiceDraft draft;
  final String currencySymbol;
  final VoidCallback onChanged;
  final VoidCallback onPickCategory;
  final VoidCallback onPickDate;
  final VoidCallback onRemove;

  const _EditableVoiceEntryCard({
    super.key,
    required this.index,
    required this.draft,
    required this.currencySymbol,
    required this.onChanged,
    required this.onPickCategory,
    required this.onPickDate,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final categoryLabel = getTranslatedCategoryName(context, draft.categoryId);
    final categoryIcon =
        categoryIcons[draft.categoryId] ?? Icons.category_rounded;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ChoiceChip(
                label: Text(context.l10n.expenseLabel),
                selected: draft.isExpense,
                onSelected: (_) {
                  draft.isExpense = true;
                  onChanged();
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(context.l10n.incomeLabel),
                selected: !draft.isExpense,
                onSelected: (_) {
                  draft.isExpense = false;
                  onChanged();
                },
              ),
              const Spacer(),
              IconButton(
                key: ValueKey('remove_voice_draft_$index'),
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: colors.textSecondary,
                ),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: TextField(
                  key: ValueKey('voice_amount_field_$index'),
                  controller: draft.amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: AppTheme.tabularAmountStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: draft.isExpense ? colors.expense : colors.income,
                  ),
                  decoration: InputDecoration(
                    labelText: context.l10n.amountTextFieldHint,
                    prefixText: '$currencySymbol ',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: TextField(
                  key: ValueKey('voice_description_field_$index'),
                  controller: draft.descriptionController,
                  decoration: InputDecoration(
                    labelText: context.l10n.descriptionTextFieldHint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                avatar: Icon(
                  categoryIcon,
                  size: 16,
                  color: AppColors.categoryAccent(draft.categoryId),
                ),
                label: Text(categoryLabel),
                onPressed: onPickCategory,
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_today_rounded, size: 15),
                label: Text(
                  DateFormat(
                    'MMM d',
                    Localizations.localeOf(context).toString(),
                  ).format(draft.date),
                ),
                onPressed: onPickDate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
