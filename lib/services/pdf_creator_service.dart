import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:super_simple_accountant/assets.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/models/entry.dart';

class PdfCreatorService {
  final CurrencyFormatter currencyFormatter;

  const PdfCreatorService({required this.currencyFormatter});

  Future<Uint8List> createPdf(List<Entry> entries) async {
    final pdf = await _generatePdf(entries);
    return pdf.save();
  }

  Future<pw.Document> _generatePdf(List<Entry> entries) async {
    final pdf = pw.Document();
    final appIcon = kIsWeb ? null : await _tryLoadAppIcon();

    final sortedEntries = List<Entry>.from(entries)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    var income = 0.0;
    var expenses = 0.0;

    for (final entry in sortedEntries) {
      if (entry.amount >= 0) {
        income += entry.amount;
      } else {
        expenses += entry.amount.abs();
      }
    }

    final netAmount = income - expenses;
    final generatedDate = DateFormat('MMM d, yyyy').format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildPageHeader(appIcon, generatedDate),
        footer: (context) => _buildPageFooter(context),
        build: (context) => [
          _buildSummaryRow(income, expenses, netAmount),
          pw.SizedBox(height: 18),
          _buildEntriesTable(sortedEntries),
        ],
      ),
    );

    return pdf;
  }

  Future<pw.MemoryImage?> _tryLoadAppIcon() async {
    try {
      final bytes =
          (await rootBundle.load(Assets.appIconRounded)).buffer.asUint8List();
      return pw.MemoryImage(bytes);
    } catch (_) {
      return null;
    }
  }

  pw.Widget _buildPageHeader(pw.MemoryImage? appIcon, String generatedDate) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColors.grey300, width: 1),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              if (appIcon != null) ...[
                pw.ClipRRect(
                  horizontalRadius: 6,
                  verticalRadius: 6,
                  child: pw.Image(appIcon, width: 28, height: 28),
                ),
                pw.SizedBox(width: 10),
              ],
              pw.Text(
                'Super Simple Accountant',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#0F8B6D'),
                ),
              ),
            ],
          ),
          pw.Text(
            'Statement - $generatedDate',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryRow(double income, double expenses, double net) {
    return pw.Row(
      children: [
        pw.Expanded(
          child: _buildSummaryBox(
            label: 'Income',
            value: currencyFormatter.format(
              income,
              replaceTurkishCurrencySymbol: false,
            ),
            valueColor: PdfColor.fromHex('#0E9F6E'),
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: _buildSummaryBox(
            label: 'Expenses',
            value: currencyFormatter.format(
              expenses,
              replaceTurkishCurrencySymbol: false,
            ),
            valueColor: PdfColor.fromHex('#E05252'),
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: _buildSummaryBox(
            label: 'Net Balance',
            value: currencyFormatter.format(
              net,
              replaceTurkishCurrencySymbol: false,
            ),
            valueColor: PdfColors.black,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildSummaryBox({
    required String label,
    required String value,
    required PdfColor valueColor,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F7F8FA'),
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildEntriesTable(List<Entry> entries) {
    final headers = ['Date', 'Category', 'Description', 'Amount'];
    final data = entries.map((entry) {
      final dateStr = DateFormat('yyyy-MM-dd').format(entry.createdAt);
      final categoryStr = entry.category?.name ?? 'Other';
      final desc = (entry.description ?? '').trim().isNotEmpty
          ? entry.description!.trim()
          : 'No description';

      final sign = entry.amount.isNegative ? '' : '+';
      final formatted = currencyFormatter.format(
        entry.amount,
        replaceTurkishCurrencySymbol: false,
      );

      return [dateStr, categoryStr, desc, '$sign$formatted'];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#0F8B6D'),
      ),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      oddRowDecoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F7F8FA'),
      ),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.centerRight,
      },
    );
  }

  pw.Widget _buildPageFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.UrlLink(
            destination: 'https://simpleaccountant.app',
            child: pw.Text(
              'simpleaccountant.app',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }
}
