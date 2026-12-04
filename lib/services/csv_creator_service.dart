import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:super_simple_accountant/models/entry.dart';

class CsvCreatorService {
  const CsvCreatorService();

  String createCsvString(List<Entry> entries) {
    final sorted = List<Entry>.from(entries)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final buffer = StringBuffer()
      ..writeln('Date,Type,Category,Description,Amount');

    for (final entry in sorted) {
      final date = DateFormat('yyyy-MM-dd HH:mm').format(entry.createdAt);
      final type = entry.amount.isNegative ? 'Expense' : 'Income';
      final category = entry.category?.name ?? 'Other';
      final description = (entry.description ?? '').trim();
      final amount = entry.amount.toStringAsFixed(2);

      buffer.writeln(
        [
          _escapeCsv(date),
          _escapeCsv(type),
          _escapeCsv(category),
          _escapeCsv(description),
          _escapeCsv(amount),
        ].join(','),
      );
    }

    return buffer.toString();
  }

  Uint8List createCsvBytes(List<Entry> entries) {
    final content = '\uFEFF${createCsvString(entries)}';
    return Uint8List.fromList(utf8.encode(content));
  }

  String _escapeCsv(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');

    if (!needsQuotes) return value;

    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
