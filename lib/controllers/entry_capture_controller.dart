import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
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
import 'package:super_simple_accountant/services/voice_entry_service.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/selected_month_notifier.dart';
import 'package:super_simple_accountant/widgets/bottom_sheets/choose_image_source_bottom_sheet.dart';
import 'package:super_simple_accountant/widgets/voice/voice_capture_sheet.dart';
import 'package:super_simple_accountant/widgets/voice/voice_confirmation_sheet.dart';

class EntryCaptureController {
  final BuildContext context;
  final WidgetRef ref;

  const EntryCaptureController({required this.context, required this.ref});

  void openManualEntry({bool trackEvent = true}) {
    if (trackEvent) {
      unawaited(
        ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.addEntryButtonPressed,
            ),
      );
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/add_entry'),
        builder: (_) => const AddEntryScreen(),
      ),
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
      openManualEntry(trackEvent: false);
      return;
    }

    if (outcome.quotaExceeded) {
      final unlocked = await _presentPaywallAndRefresh();

      if (!unlocked || !context.mounted) return;

      if (outcome.result != null) {
        await _handleVoiceResult(outcome.result!);
        return;
      }

      if (outcome.pendingAudioBytes != null) {
        await _retryPendingVoice(outcome.pendingAudioBytes!);
      }

      return;
    }

    final result = outcome.result;

    if (result == null) return;

    await _handleVoiceResult(result);
  }

  Future<void> _handleVoiceResult(VoiceParseResult result) async {
    if (result.entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.voiceNoAmountsDetected)),
      );
      return;
    }

    await _confirmVoiceEntries(result);
  }

  Future<void> _retryPendingVoice(Uint8List audioBytes) async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final voiceParseFailedText = context.l10n.voiceNoAmountsDetected;
    final currencyCode = ref.read(appPreferencesProvider).currencyCode;
    var dialogVisible = false;

    try {
      context.showProgressDialog(text: context.l10n.voiceAnalyzing);
      dialogVisible = true;

      final retryResult = await VoiceEntryService().parseVoiceRecording(
        audioBytes: audioBytes,
        mimeType: 'audio/mp4',
        isPlus: true,
        defaultCurrency: currencyCode,
      );

      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
        dialogVisible = false;
      }

      if (!context.mounted) return;

      await _handleVoiceResult(retryResult);
    } catch (_) {
      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
      }

      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(voiceParseFailedText)),
      );
    }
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

    unawaited(
      ref.read(analyticsServiceProvider).track(
            AnalyticsEvents.scanReceiptButtonPressed,
          ),
    );

    if (!context.mounted) return;

    var dialogVisible = false;
    XFile? image;
    Uint8List? compressedImage;

    try {
      final imageSource = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (_) => const ChooseImageSourceBottomSheet(),
      );

      if (imageSource == null) return;

      final scanner = ReceiptScannerService();
      image = await scanner.captureReceipt(imageSource);

      if (image == null || !context.mounted) return;

      final fileBytes = await File(image.path).readAsBytes();
      compressedImage = await ImageCompressorService().compressFile(fileBytes);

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

      if (receiptData.previewGated) {
        await ref.read(aiQuotaProvider.notifier).markQuotaExhausted();
        final unlocked = await _presentPaywallAndRefresh();

        if (!unlocked || !context.mounted) return;
      }

      if (receiptData.remainingFreeActions != null && !receiptData.previewGated) {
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
          settings: const RouteSettings(name: '/receipt_confirmation'),
          builder: (_) => ReceiptConfirmationScreen(
            receiptAnalysisResult: receiptData,
            imagePath: image!.path,
            imageInBytes: compressedImage!,
          ),
        ),
      );
    } on AiQuotaExceededException {
      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
      }

      await ref.read(aiQuotaProvider.notifier).markQuotaExhausted();
      final unlocked = await _presentPaywallAndRefresh();

      if (unlocked &&
          context.mounted &&
          compressedImage != null &&
          image != null) {
        await _retryReceiptScan(
          navigator: navigator,
          scaffoldMessenger: scaffoldMessenger,
          receiptAnalyzeFailedText: receiptAnalyzeFailedText,
          receiptScanErrorText: receiptScanErrorText,
          imagePath: image.path,
          compressedImage: compressedImage,
        );
      }
    } catch (_) {
      if (dialogVisible && navigator.canPop()) {
        navigator.pop();
      }

      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(receiptScanErrorText)),
      );
    }
  }

  Future<void> _retryReceiptScan({
    required NavigatorState navigator,
    required ScaffoldMessengerState scaffoldMessenger,
    required String receiptAnalyzeFailedText,
    required String receiptScanErrorText,
    required String imagePath,
    required Uint8List compressedImage,
  }) async {
    var dialogVisible = false;

    try {
      context.showProgressDialog(text: context.l10n.analyzingReceipt);
      dialogVisible = true;

      final receiptData = await ReceiptScannerService().processReceipt(
        compressedImage,
        isPlus: true,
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

      if (!context.mounted) return;

      navigator.push(
        MaterialPageRoute(
          settings: const RouteSettings(name: '/receipt_confirmation'),
          builder: (_) => ReceiptConfirmationScreen(
            receiptAnalysisResult: receiptData,
            imagePath: imagePath,
            imageInBytes: compressedImage,
          ),
        ),
      );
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

    unawaited(
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.voiceEntriesSaved,
        properties: {AnalyticsParameters.entryCount: savedCount},
      ),
    );

    final selectedMonth = ref.read(selectedMonthProvider);
    final firstDate =
        result.entries.isNotEmpty ? result.entries.first.date : null;
    final isDifferentMonth = firstDate != null &&
        (firstDate.year != selectedMonth.year ||
            firstDate.month != selectedMonth.month);

    if (isDifferentMonth) {
      final monthNotifier = ref.read(selectedMonthProvider.notifier);
      final localeTag = Localizations.localeOf(context).toString();
      final monthLabel = DateFormat.yMMMM(localeTag).format(firstDate);
      final message = savedCount == 1
          ? context.l10n.savedToMonthMessage(monthLabel)
          : context.l10n.savedVoiceEntriesCount(savedCount);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: context.l10n.viewAction,
            onPressed: () => monthNotifier.selectMonth(firstDate),
          ),
        ),
      );
      return;
    }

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

  Future<bool> _presentPaywallAndRefresh() async {
    final analytics = ref.read(analyticsServiceProvider);
    unawaited(
      analytics.track(
        AnalyticsEvents.paywallPresented,
        properties: {AnalyticsParameters.source: 'ai_quota'},
      ),
    );

    try {
      final paywallResult = await RevenueCatUI.presentPaywall(
        displayCloseButton: true,
      );
      unawaited(
        analytics.track(
          AnalyticsEvents.paywallResult,
          properties: {
            AnalyticsParameters.source: 'ai_quota',
            AnalyticsParameters.result: paywallResult.name,
          },
        ),
      );

      final unlocked = paywallResult == PaywallResult.purchased ||
          paywallResult == PaywallResult.restored;

      if (unlocked) {
        await ref.read(entitlementProvider.notifier).refreshEntitlement();
      }

      return unlocked;
    } catch (_) {
      unawaited(
        analytics.track(
          AnalyticsEvents.paywallResult,
          properties: {
            AnalyticsParameters.source: 'ai_quota',
            AnalyticsParameters.result: 'error',
          },
        ),
      );
      rethrow;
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
