class AiQuotaExceededException implements Exception {
  final String message;

  const AiQuotaExceededException([
    this.message = 'Free AI trial limit reached.',
  ]);

  @override
  String toString() => message;
}

class ParsedVoiceEntry {
  final double amount;
  final bool isExpense;
  final String description;
  final int categoryId;
  final DateTime date;

  const ParsedVoiceEntry({
    required this.amount,
    required this.isExpense,
    required this.description,
    required this.categoryId,
    required this.date,
  });

  factory ParsedVoiceEntry.fromMap(Map<String, dynamic> map) {
    final rawAmount = (map['amount'] as num?)?.toDouble() ?? 0.0;
    final rawType = map['type']?.toString().toLowerCase();
    final rawCategoryId = (map['categoryId'] as num?)?.toInt() ?? 7;

    final categoryId =
        (rawCategoryId >= 1 && rawCategoryId <= 7) ? rawCategoryId : 7;

    final rawDescription = map['description']?.toString().trim() ?? '';
    final description = rawDescription.isNotEmpty ? rawDescription : 'Voice entry';

    final parsedDate = _parseDate(map['date']?.toString());

    return ParsedVoiceEntry(
      amount: rawAmount.abs(),
      isExpense: rawType != 'income',
      description: description,
      categoryId: categoryId,
      date: parsedDate,
    );
  }

  static DateTime _parseDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) {
      return DateTime.now();
    }

    final parsed = DateTime.tryParse(rawDate.trim());

    if (parsed == null) {
      return DateTime.now();
    }

    final now = DateTime.now();

    return DateTime(parsed.year, parsed.month, parsed.day, now.hour, now.minute);
  }
}

class VoiceParseResult {
  final String transcript;
  final List<ParsedVoiceEntry> entries;
  final int? remainingFreeActions;
  final bool previewGated;

  const VoiceParseResult({
    required this.transcript,
    required this.entries,
    this.remainingFreeActions,
    this.previewGated = false,
  });

  factory VoiceParseResult.fromMap(Map<String, dynamic> map) {
    final transcript = map['transcript']?.toString().trim() ?? '';
    final rawList = map['entries'] as List<dynamic>? ?? const [];

    final entries = rawList
        .whereType<Map>()
        .map((item) => ParsedVoiceEntry.fromMap(Map<String, dynamic>.from(item)))
        .where((entry) => entry.amount > 0)
        .toList();

    final quotaMap = map['quota'];
    int? remaining;
    var previewGated = false;

    if (quotaMap is Map) {
      final rawRemaining = quotaMap['remaining'];

      if (rawRemaining is num) {
        remaining = rawRemaining.toInt();
      }

      previewGated = quotaMap['previewGated'] == true;
    }

    return VoiceParseResult(
      transcript: transcript,
      entries: entries,
      remainingFreeActions: remaining,
      previewGated: previewGated,
    );
  }
}
