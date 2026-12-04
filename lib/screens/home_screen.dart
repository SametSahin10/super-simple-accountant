import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/screens/add_entry_screen.dart';
import 'package:super_simple_accountant/screens/all_entries_screen.dart';
import 'package:super_simple_accountant/screens/receipt_confirmation_screen.dart';
import 'package:super_simple_accountant/services/image_compressor_service.dart';
import 'package:super_simple_accountant/services/receipt_scanner_service.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/widgets/bottom_sheets/choose_image_source_bottom_sheet.dart';
import 'package:super_simple_accountant/widgets/home/grouped_entries_list.dart';
import 'package:super_simple_accountant/widgets/home/monthly_summary_card.dart';
import 'package:super_simple_accountant/widgets/home/quick_capture_dock.dart';
import 'package:super_simple_accountant/widgets/syncing_entries_widget.dart';
import 'package:super_simple_accountant/widgets/voice/voice_capture_sheet.dart';
import 'package:super_simple_accountant/widgets/voice/voice_confirmation_sheet.dart';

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
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AllEntriesScreen(),
                  ),
                );
              },
              child: Text(context.l10n.allEntries),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _HomeDashboardBody(
              selectedMonth: _selectedMonth,
              onPreviousMonth: _goToPreviousMonth,
              onNextMonth: _goToNextMonth,
              canGoNext: _canGoToNextMonth(),
              onAddEntry: _openManualEntry,
            ),
          ),
          QuickCaptureDock(
            onVoiceTap: _handleVoiceCapture,
            onScanTap: () => _handleReceiptScan(context),
            onManualAddTap: _openManualEntry,
          ),
        ],
      ),
    );
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    if (!_canGoToNextMonth()) return;

    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  bool _canGoToNextMonth() {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    return _selectedMonth.isBefore(currentMonth);
  }

  void _openManualEntry() {
    if (Firebase.apps.isNotEmpty) {
      FirebaseAnalytics.instance.logEvent(
        name: AnalyticsEvents.addEntryButtonPressed,
      );
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddEntryScreen(),
      ),
    );
  }

  Future<void> _handleVoiceCapture() async {
    final outcome = await showModalBottomSheet<VoiceCaptureOutcome>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => const VoiceCaptureSheet(),
    );

    if (!mounted || outcome == null) return;

    if (outcome.quotaExceeded) {
      final paywallResult = await RevenueCatUI.presentPaywall();

      final unlocked = paywallResult == PaywallResult.purchased ||
          paywallResult == PaywallResult.restored;

      if (unlocked) {
        await ref.read(entitlementProvider.notifier).refreshEntitlement();
      }

      return;
    }

    final result = outcome.result;

    if (result == null) return;

    if (result.entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No amounts were detected. Try saying e.g. "12 dollars for lunch".',
          ),
        ),
      );
      return;
    }

    final savedCount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => VoiceConfirmationSheet(result: result),
    );

    if (!mounted || savedCount == null || savedCount == 0) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          savedCount == 1
              ? 'Saved 1 voice entry.'
              : 'Saved $savedCount voice entries.',
        ),
      ),
    );
  }

  Future<void> _handleReceiptScan(BuildContext context) async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final isPlus = ref.read(entitlementProvider) == Entitlement.plus;

    if (Firebase.apps.isNotEmpty) {
      FirebaseAnalytics.instance.logEvent(
        name: AnalyticsEvents.scanReceiptButtonPressed,
      );
    }

    if (!context.mounted) return;

    var dialogVisible = false;

    try {
      final imageSource = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => const ChooseImageSourceBottomSheet(),
      );

      if (imageSource == null) return;

      final scanner = ReceiptScannerService();
      final image = await scanner.captureReceipt(imageSource);

      if (image == null || !context.mounted) return;

      final fileBytes = await File(image.path).readAsBytes();
      final compressedImage =
          await ImageCompressorService().compressFile(fileBytes);

      if (!context.mounted) return;

      context.showProgressDialog(text: 'Analyzing receipt...');
      dialogVisible = true;

      final receiptData = await scanner.processReceipt(
        compressedImage,
        isPlus: isPlus,
      );

      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
        dialogVisible = false;
      }

      if (receiptData == null) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Could not read receipt clearly. Please try a brighter photo.',
            ),
          ),
        );
        return;
      }

      if (receiptData.remainingFreeActions != null) {
        await ref
            .read(aiQuotaProvider.notifier)
            .setRemaining(receiptData.remainingFreeActions!);
      }

      if (!context.mounted) {
        FirebaseCrashlytics.instance.recordError(
          Exception(
            'Receipt analyzed but context was unmounted before confirmation.',
          ),
          StackTrace.current,
        );
        return;
      }

      navigator.push(
        MaterialPageRoute(
          builder: (_) => ReceiptConfirmationScreen(
            receiptAnalysisResult: receiptData,
            imagePath: image.path,
            imageInBytes: compressedImage,
          ),
        ),
      );
    } on AiQuotaExceededException {
      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
      }

      await ref.read(aiQuotaProvider.notifier).markQuotaExhausted();

      final paywallResult = await RevenueCatUI.presentPaywall();
      final unlocked = paywallResult == PaywallResult.purchased ||
          paywallResult == PaywallResult.restored;

      if (unlocked) {
        await ref.read(entitlementProvider.notifier).refreshEntitlement();
      }
    } catch (err) {
      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
      }

      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to scan receipt. Please try again.'),
        ),
      );
    }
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
