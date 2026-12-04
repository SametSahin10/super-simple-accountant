import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/constants.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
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

  late bool _isExpense;
  late DateTime _selectedDate;
  Category? _selectedCategory;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEntry;

    if (existing != null) {
      _isExpense = existing.amount.isNegative;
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
      _isExpense = true;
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
          title: Text(_isEditing ? context.l10n.editEntry : context.l10n.addEntry),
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
                  _ExpenseIncomeToggle(
                    isExpense: _isExpense,
                    onChanged: (value) => setState(() => _isExpense = value),
                  ),
                  const SizedBox(height: 20),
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
                      color: _isExpense ? colors.expense : colors.income,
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
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Align(
              heightFactor: 1,
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('save_entry_button'),
                    onPressed: _saveEntry,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _isEditing
                          ? context.l10n.saveChanges
                          : context.l10n.saveEntry,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

  void _saveEntry() {
    final normalizedText = _amountController.text.trim().replaceAll(',', '.');
    final parsedAmount = double.tryParse(normalizedText);

    if (parsedAmount == null || parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.invalidAmountError)),
      );
      return;
    }

    final signedAmount =
        _isExpense ? -parsedAmount.abs() : parsedAmount.abs();
    final description = _descriptionController.text.trim();

    if (Firebase.apps.isNotEmpty) {
      FirebaseAnalytics.instance.logEvent(
        name: _isExpense
            ? AnalyticsEvents.decreaseAmountButtonPressed
            : AnalyticsEvents.increaseAmountButtonPressed,
      );
    }

    final notifier = ref.read(entriesStateProvider.notifier);

    if (_isEditing) {
      final updatedEntry = widget.existingEntry!.copyWith(
        amount: signedAmount,
        description: description,
        category: _selectedCategory,
        createdAt: _selectedDate,
      );

      notifier.updateEntry(updatedEntry);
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

class _ExpenseIncomeToggle extends StatelessWidget {
  final bool isExpense;
  final ValueChanged<bool> onChanged;

  const _ExpenseIncomeToggle({
    required this.isExpense,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.subtleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleSegment(
              key: const ValueKey('expense_toggle_button'),
              label: context.l10n.expenseLabel,
              selected: isExpense,
              selectedColor: colors.expense,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _ToggleSegment(
              key: const ValueKey('income_toggle_button'),
              label: context.l10n.incomeLabel,
              selected: !isExpense,
              selectedColor: colors.income,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _ToggleSegment({
    super.key,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colors.card : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? selectedColor : colors.textSecondary,
          ),
        ),
      ),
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
