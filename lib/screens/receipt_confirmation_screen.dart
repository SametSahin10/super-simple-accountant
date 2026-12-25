import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/receipt/receipt_analysis_result.dart';
import 'package:super_simple_accountant/repositories/file_storage_repository.dart';
import 'package:super_simple_accountant/services/review_prompt_service.dart';
import 'package:super_simple_accountant/services/review_prompt_types.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/state/selected_month_notifier.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/widgets/category_chips.dart';
import 'package:uuid/uuid.dart';

class ReceiptConfirmationScreen extends ConsumerStatefulWidget {
  final ReceiptAnalysisResult receiptAnalysisResult;
  final String imagePath;
  final Uint8List imageInBytes;

  const ReceiptConfirmationScreen({
    super.key,
    required this.receiptAnalysisResult,
    required this.imagePath,
    required this.imageInBytes,
  });

  @override
  ConsumerState<ReceiptConfirmationScreen> createState() =>
      _ReceiptConfirmationScreenState();
}

class _ReceiptConfirmationScreenState
    extends ConsumerState<ReceiptConfirmationScreen> {
  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late Category _selectedCategory;
  late DateTime _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final analysis = widget.receiptAnalysisResult;

    _amountController = TextEditingController(
      text: analysis.total.toStringAsFixed(2),
    );
    _merchantController = TextEditingController(
      text: analysis.merchant,
    );
    _selectedDate = analysis.date;

    // Pre-select the AI-detected category from defaultCategories by ID.
    _selectedCategory = defaultCategories.firstWhere(
      (cat) => cat.id == analysis.category.id,
      orElse: () => defaultCategories.last,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final currencyFormatter = ref.watch(currencyFormatterProvider);
    final currencySymbol = currencyFormatter?.symbol ?? '\$';
    final items = widget.receiptAnalysisResult.items;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.confirmReceiptTitle)),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  _ReceiptImagePreview(
                    imageBytes: widget.imageInBytes,
                    imagePath: widget.imagePath,
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    key: const ValueKey('receipt_amount_field'),
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: AppTheme.tabularAmountStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: colors.expense,
                    ),
                    decoration: InputDecoration(
                      labelText: context.l10n.totalAmountLabel,
                      prefixText: '$currencySymbol ',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const ValueKey('receipt_merchant_field'),
                    controller: _merchantController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: context.l10n.merchantLabel,
                    ),
                  ),
                  const SizedBox(height: 18),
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
                  const SizedBox(height: 16),
                  _ReceiptDateRow(
                    selectedDate: _selectedDate,
                    onTap: _pickDate,
                  ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _ReceiptLineItemsTile(
                      items: items,
                      formatPrice: (price) =>
                          currencyFormatter?.format(price) ??
                          price.toStringAsFixed(2),
                    ),
                  ],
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
                constraints: const BoxConstraints(maxWidth: 560),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('confirm_receipt_button'),
                    onPressed: _isSaving ? null : _saveEntry,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      _isSaving
                          ? context.l10n.savingLabel
                          : context.l10n.saveReceipt,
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

  Future<void> _saveEntry() async {
    final normalized = _amountController.text.trim().replaceAll(',', '.');
    final parsedAmount = double.tryParse(normalized);

    if (parsedAmount == null || parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.invalidAmountError)),
      );
      return;
    }

    setState(() => _isSaving = true);

    final currentUser = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser
        : null;
    final userId = currentUser?.uid;
    final isPlus = ref.read(entitlementProvider) == Entitlement.plus;
    final canUploadImage =
        currentUser != null && !currentUser.isAnonymous && isPlus;

    String? imageUrl;

    if (canUploadImage && widget.imageInBytes.isNotEmpty) {
      try {
        imageUrl = await FileStorageRepository().uploadFile(
          userId: currentUser.uid,
          file: widget.imageInBytes,
        );
      } catch (_) {
        // Local save proceeds immediately even if cloud image upload fails.
      }
    }

    final merchant = _merchantController.text.trim().isNotEmpty
        ? _merchantController.text.trim()
        : 'Receipt';

    final entry = Entry(
      id: const Uuid().v4(),
      userId: userId,
      amount: -parsedAmount.abs(),
      createdAt: _selectedDate,
      description: merchant,
      category: _selectedCategory,
      source: EntrySource.receipt(
        imagePath: widget.imagePath,
        imageUrl: imageUrl,
        merchantName: merchant,
      ),
    );

    ref.read(entriesStateProvider.notifier).addEntry(entry);

    final totalEntryCount = ref.read(entriesStateProvider).entries.length;

    unawaited(
      ref.read(reviewPromptServiceProvider).evaluateAndRequestReview(
            totalEntryCount: totalEntryCount,
            source: ReviewPromptSource.receipt,
          ),
    );

    unawaited(
      ref.read(analyticsServiceProvider).track(
            AnalyticsEvents.receiptEntrySaved,
          ),
    );

    if (!mounted) return;

    showSavedToDifferentMonthSnackBar(
      context: context,
      ref: ref,
      savedDate: entry.createdAt,
    );
    Navigator.of(context).pop();
  }
}

class _ReceiptImagePreview extends StatelessWidget {
  final Uint8List imageBytes;
  final String imagePath;

  const _ReceiptImagePreview({
    required this.imageBytes,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: colors.subtleSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: imageBytes.isNotEmpty
            ? Image.memory(imageBytes, fit: BoxFit.cover)
            : (imagePath.isNotEmpty && File(imagePath).existsSync())
                ? Image.file(File(imagePath), fit: BoxFit.cover)
                : Icon(
                    Icons.receipt_long_rounded,
                    size: 48,
                    color: colors.textSecondary,
                  ),
      ),
    );
  }
}

class _ReceiptDateRow extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onTap;

  const _ReceiptDateRow({
    required this.selectedDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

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
              style: TextStyle(color: colors.textSecondary),
            ),
            const Spacer(),
            Text(
              DateFormat(
                'EEE, MMM d, yyyy',
                Localizations.localeOf(context).toString(),
              ).format(selectedDate),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptLineItemsTile extends StatelessWidget {
  final List<ReceiptItem> items;
  final String Function(double price) formatPrice;

  const _ReceiptLineItemsTile({
    required this.items,
    required this.formatPrice,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: ExpansionTile(
        shape: const Border(),
        title: Text(
          context.l10n.lineItemsCount(items.length),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        children: items.map((item) {
          return ListTile(
            dense: true,
            title: Text(item.name),
            trailing: Text(
              formatPrice(item.price),
              style: AppTheme.tabularAmountStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
