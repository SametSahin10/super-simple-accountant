import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:super_simple_accountant/analytics/analytics_service.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/services/csv_creator_service.dart';
import 'package:super_simple_accountant/services/pdf_creator_service.dart';
import 'package:universal_html/html.dart' as html;

enum ExportFormat { pdf, csv }

class ExportEntriesController {
  final CurrencyFormatter currencyFormatter;
  final AnalyticsService? analyticsService;
  final Future<ShareResult> Function(
    List<XFile> files, {
    List<String>? fileNameOverrides,
  })? shareFiles;

  const ExportEntriesController({
    required this.currencyFormatter,
    this.analyticsService,
    this.shareFiles,
  });

  Future<void> showExportFormatSheet(
    BuildContext context,
    List<Entry> entries,
  ) async {
    final format = await showModalBottomSheet<ExportFormat>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Text(
                    context.l10n.exportFormatTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(context.l10n.exportPdfTitle),
                  subtitle: Text(context.l10n.exportPdfSubtitle),
                  onTap: () => Navigator.of(sheetContext).pop(ExportFormat.pdf),
                ),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(context.l10n.exportCsvTitle),
                  subtitle: Text(context.l10n.exportCsvSubtitle),
                  onTap: () => Navigator.of(sheetContext).pop(ExportFormat.csv),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (format == null || !context.mounted) return;

    if (format == ExportFormat.pdf) {
      await exportPdf(context, entries);
    } else {
      await exportCsv(context, entries);
    }
  }

  Future<void> onExport(BuildContext context, List<Entry> entries) =>
      exportPdf(context, entries);

  Future<void> exportPdf(BuildContext context, List<Entry> entries) async {
    await _runExport(
      context: context,
      extension: 'pdf',
      mimeType: 'application/pdf',
      entryCount: entries.length,
      buildBytes: () =>
          PdfCreatorService(currencyFormatter: currencyFormatter)
              .createPdf(entries),
    );
  }

  Future<void> exportCsv(BuildContext context, List<Entry> entries) async {
    await _runExport(
      context: context,
      extension: 'csv',
      mimeType: 'text/csv',
      entryCount: entries.length,
      buildBytes: () async => const CsvCreatorService().createCsvBytes(entries),
    );
  }

  Future<void> _runExport({
    required BuildContext context,
    required String extension,
    required String mimeType,
    required int entryCount,
    required Future<Uint8List> Function() buildBytes,
  }) async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final errorText = context.l10n.exportEntriesError;

    context.showProgressDialog(text: context.l10n.exportingEntries);

    try {
      final bytes = await buildBytes();
      final dateSlug = DateTime.now().toIso8601String().split('T')[0];
      final fileName = 'entries_$dateSlug.$extension';

      var exported = true;

      if (kIsWeb) {
        _handleWebExport(bytes, fileName, mimeType);
      } else {
        final file = XFile.fromData(bytes, name: fileName, mimeType: mimeType);
        final shareFn = shareFiles ??
            (files, {fileNameOverrides}) => Share.shareXFiles(
                  files,
                  fileNameOverrides: fileNameOverrides,
                );
        final shareResult = await shareFn(
          [file],
          fileNameOverrides: [fileName],
        );
        exported = shareResult.status != ShareResultStatus.dismissed;
      }

      if (exported && analyticsService != null) {
        unawaited(
          analyticsService!.track(
            AnalyticsEvents.entriesExported,
            properties: {
              AnalyticsParameters.exportFormat: extension,
              AnalyticsParameters.entryCount: entryCount,
            },
          ),
        );
      }

      if (navigator.canPop()) {
        navigator.pop();
      }
    } catch (error) {
      debugPrint('Error exporting $extension: $error');

      if (navigator.canPop()) {
        navigator.pop();
      }

      scaffoldMessenger.showSnackBar(SnackBar(content: Text(errorText)));
    }
  }

  void _handleWebExport(Uint8List bytes, String fileName, String mimeType) {
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement()
      ..href = url
      ..download = fileName;
    anchor.click();
    html.Url.revokeObjectUrl(url);
  }
}
