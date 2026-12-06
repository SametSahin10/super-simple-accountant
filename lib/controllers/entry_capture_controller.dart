import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry_capture_action.dart';
import 'package:super_simple_accountant/models/voice_capture_outcome.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/screens/add_entry_screen.dart';
import 'package:super_simple_accountant/screens/receipt_confirmation_screen.dart';
import 'package:super_simple_accountant/services/image_compressor_service.dart';
import 'package:super_simple_accountant/services/receipt_scanner_service.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/widgets/bottom_sheets/choose_image_source_bottom_sheet.dart';
import 'package:super_simple_accountant/widgets/voice/voice_capture_sheet.dart';
import 'package:super_simple_accountant/widgets/voice/voice_confirmation_sheet.dart';

class EntryCaptureController {
  final BuildContext context;
  final WidgetRef ref;

  const EntryCaptureController({required this.context, required this.ref});

  void openManualEntry() {
    if (Firebase.apps.isNotEmpty) {
      FirebaseAnalytics.instance.logEvent(
        name: AnalyticsEvents.addEntryButtonPressed,
      );
    }

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEntryScreen()),
    );
  }

  Future<void> startVoiceCapture() async {
    final outcome = await showModalBottomSheet<VoiceCaptureOutcome>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => const VoiceCaptureSheet(),
    );

    if (!context.mounted || outcome == null) return;

    if (outcome.switchToAction == EntryCaptureAction.scanReceipt) {
      await startReceiptScan();
      return;
    }

    if (outcome.switchToAction == EntryCaptureAction.manualEntry) {
      openManualEntry();
      return;
    }

    if (outcome.quotaExceeded) {
      await _presentPaywallAndRefresh();
      return;
    }

    final result = outcome.result;

    if (result == null) return;

    if (result.entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.voiceNoAmountsDetected)),
      );
      return;
    }

    await _confirmVoiceEntries(result);
  }

  Future<void> showQuickCaptureMenu() async {
    final action = await showModalBottomSheet<EntryCaptureAction>(
      context: context,
      builder: (sheetContext) => const _QuickCaptureMenuSheet(),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case EntryCaptureAction.voice:
        await startVoiceCapture();
      case EntryCaptureAction.scanReceipt:
        await startReceiptScan();
      case EntryCaptureAction.manualEntry:
        openManualEntry();
    }
  }

  Future<void> startReceiptScan() async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final receiptAnalyzeFailedText = context.l10n.receiptAnalyzeFailed;
    final receiptScanErrorText = context.l10n.receiptScanError;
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
        builder: (_) => const ChooseImageSourceBottomSheet(),
      );

      if (imageSource == null) return;

      final scanner = ReceiptScannerService();
      final image = await scanner.captureReceipt(imageSource);

      if (image == null || !context.mounted) return;

      final fileBytes = await File(image.path).readAsBytes();
      final compressedImage =
          await ImageCompressorService().compressFile(fileBytes);

      if (!context.mounted) return;

      context.showProgressDialog(text: context.l10n.analyzingReceipt);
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
          SnackBar(content: Text(receiptAnalyzeFailedText)),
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
      await _presentPaywallAndRefresh();
    } catch (_) {
      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
      }

      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(receiptScanErrorText)),
      );
    }
  }

  Future<void> _confirmVoiceEntries(VoiceParseResult result) async {
    final savedCount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => VoiceConfirmationSheet(result: result),
    );

    if (!context.mounted || savedCount == null || savedCount == 0) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          savedCount == 1
              ? context.l10n.savedVoiceEntrySingle
              : context.l10n.savedVoiceEntriesCount(savedCount),
        ),
      ),
    );
  }

  Future<void> _presentPaywallAndRefresh() async {
    final paywallResult = await RevenueCatUI.presentPaywall();
    final unlocked = paywallResult == PaywallResult.purchased ||
        paywallResult == PaywallResult.restored;

    if (unlocked) {
      await ref.read(entitlementProvider.notifier).refreshEntitlement();
    }
  }
}

class _QuickCaptureMenuSheet extends StatelessWidget {
  const _QuickCaptureMenuSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                context.l10n.captureOptionsTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primarySoft,
                child: Icon(Icons.mic_rounded, color: primary),
              ),
              title: Text(context.l10n.voiceToEntryTitle),
              subtitle: Text(context.l10n.onboardingFeatureVoiceSubtitle),
              onTap: () => Navigator.of(context).pop(EntryCaptureAction.voice),
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.subtleSurface,
                child: Icon(
                  Icons.document_scanner_outlined,
                  color: colors.textPrimary,
                ),
              ),
              title: Text(context.l10n.scanReceiptTitle),
              subtitle: Text(context.l10n.onboardingFeatureReceiptSubtitle),
              onTap: () =>
                  Navigator.of(context).pop(EntryCaptureAction.scanReceipt),
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.subtleSurface,
                child: Icon(Icons.edit_outlined, color: colors.textPrimary),
              ),
              title: Text(context.l10n.addEntry),
              subtitle: Text(context.l10n.onboardingFeatureManualSubtitle),
              onTap: () =>
                  Navigator.of(context).pop(EntryCaptureAction.manualEntry),
            ),
          ],
        ),
      ),
    );
  }
}
