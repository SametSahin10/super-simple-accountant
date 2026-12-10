import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/constants.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/state/selected_month_notifier.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/utility_functions.dart';
import 'package:super_simple_accountant/widgets/category_chips.dart';
import 'package:uuid/uuid.dart';

class AddEntryScreen extends ConsumerStatefulWidget {
  final Entry? existingEntry;

  const AddEntryScreen({super.key, this.existingEntry});

  @override
  ConsumerState<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends ConsumerState<AddEntryScreen> {
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  late DateTime _selectedDate;
  Category? _selectedCategory;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEntry;

    if (existing != null) {
      _selectedDate = existing.createdAt;
      _selectedCategory = existing.category;

      final absAmount = existing.amount.abs();
      final formattedAmount = absAmount == absAmount.roundToDouble()
          ? absAmount.toInt().toString()
          : absAmount.toStringAsFixed(2);

      _amountController = TextEditingController(text: formattedAmount);
      _descriptionController =
          TextEditingController(text: existing.description ?? '');
    } else {
      _selectedDate = DateTime.now();
      _amountController = TextEditingController();
      _descriptionController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final currencySymbol =
        ref.watch(currencyFormatterProvider)?.symbol ?? '\$';

    return GestureDetector(
      key: const ValueKey('add_entry_screen_gesture_detector'),
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing
                ? context.l10n.editEntry
                : context.l10n.manualEntryAction,
          ),
          actions: [
            if (_isEditing)
              IconButton(
                key: const ValueKey('delete_entry_icon_button'),
                icon: Icon(Icons.delete_outline_rounded, color: colors.expense),
                onPressed: _confirmDelete,
              ),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: ListView(
                key: const ValueKey('add_entry_screen_list_view'),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  TextField(
                    key: const ValueKey('amount_text_field'),
                    controller: _amountController,
                    autofocus: !_isEditing,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: AppTheme.tabularAmountStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: context.l10n.amountTextFieldHint,
                      prefixText: '$currencySymbol ',
                      prefixStyle: AppTheme.tabularAmountStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('description_text_field'),
                    controller: _descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: context.l10n.descriptionTextFieldHint,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.categoryLabel,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 10),
                  CategoryChips(
                    selectedCategory: _selectedCategory,
                    onSelected: (category) {
                      setState(() => _selectedCategory = category);
                    },
                  ),
                  const SizedBox(height: 20),
                  _DateSelectorTile(
                    selectedDate: _selectedDate,
                    onTap: _pickDate,
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Align(
                heightFactor: 1,
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: _PlusMinusActionBar(
                    onDecrease: () => _saveEntry(isExpense: true),
                    onIncrease: () => _saveEntry(isExpense: false),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDate.hour,
        _selectedDate.minute,
      );
    });
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showConfirmDeletingEntryDialog(context);

    if (confirmed != true || !mounted) return;

    ref.read(entriesStateProvider.notifier).deleteEntry(widget.existingEntry!);
    Navigator.of(context).pop();
  }

  void _saveEntry({required bool isExpense}) {
    final normalizedText = _amountController.text.trim().replaceAll(',', '.');
    final parsedAmount = double.tryParse(normalizedText);

    if (parsedAmount == null || parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.invalidAmountError)),
      );
      return;
    }

    final signedAmount = isExpense ? -parsedAmount.abs() : parsedAmount.abs();
    final description = _descriptionController.text.trim();

    unawaited(
      ref.read(analyticsServiceProvider).track(
            isExpense
                ? AnalyticsEvents.decreaseAmountButtonPressed
                : AnalyticsEvents.increaseAmountButtonPressed,
          ),
    );

    final notifier = ref.read(entriesStateProvider.notifier);

    if (_isEditing) {
      final updatedEntry = widget.existingEntry!.copyWith(
        amount: signedAmount,
        description: description,
        category: _selectedCategory,
        createdAt: _selectedDate,
      );

      notifier.updateEntry(updatedEntry);
      showSavedToDifferentMonthSnackBar(
        context: context,
        ref: ref,
        savedDate: _selectedDate,
      );
      Navigator.of(context).pop();
      return;
    }

    final currentCount = ref.read(entriesStateProvider).entries.length;
    final askForInAppReview = currentCount == entryThresholdToRequestInAppReview;

    final userId = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.uid
        : null;

    final newEntry = Entry(
      id: const Uuid().v4(),
      userId: userId,
      source: const EntrySource.basic(),
      amount: signedAmount,
      description: description,
      category: _selectedCategory,
      createdAt: _selectedDate,
    );

    notifier.addEntry(newEntry);
    showSavedToDifferentMonthSnackBar(
      context: context,
      ref: ref,
      savedDate: _selectedDate,
    );
    Navigator.of(context).pop();

    if (askForInAppReview) _requestInAppReviewAfterDelay();
  }

  void _requestInAppReviewAfterDelay() {
    Future.delayed(const Duration(seconds: 2), () async {
      final inAppReview = InAppReview.instance;

      if (await inAppReview.isAvailable()) {
        inAppReview.requestReview();
      }
    });
  }
}

class _PlusMinusActionBar extends StatelessWidget {
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _PlusMinusActionBar({
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 56,
            child: FilledButton(
              key: const ValueKey('decrease_amount_button'),
              onPressed: onDecrease,
              style: FilledButton.styleFrom(
                backgroundColor: colors.expense,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Semantics(
                label: context.l10n.expenseLabel,
                child: const Icon(Icons.remove_rounded, size: 30),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 56,
            child: FilledButton(
              key: const ValueKey('increase_amount_button'),
              onPressed: onIncrease,
              style: FilledButton.styleFrom(
                backgroundColor: colors.income,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Semantics(
                label: context.l10n.incomeLabel,
                child: const Icon(Icons.add_rounded, size: 30),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DateSelectorTile extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onTap;

  const _DateSelectorTile({
    required this.selectedDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final formatted = DateFormat('EEE, MMM d, yyyy').format(selectedDate);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 12),
            Text(
              context.l10n.dateLabel,
              style: TextStyle(
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              formatted,
              style: TextStyle(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
