import 'package:json_annotation/json_annotation.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/models/category.dart';

part 'receipt_analysis_result.g.dart';

@JsonSerializable(createToJson: false)
class ReceiptAnalysisResult {
  final String merchant;
  final String location;

  @JsonKey(
    name: 'date',
    fromJson: _dateFromJson,
  )
  final DateTime date;

  final Category category;
  final String currencyCode;
  final List<ReceiptItem> items;
  final double total;

  @JsonKey(includeFromJson: false)
  final int? remainingFreeActions;

  @JsonKey(includeFromJson: false)
  final bool previewGated;

  const ReceiptAnalysisResult({
    required this.merchant,
    required this.location,
    required this.currencyCode,
    required this.items,
    required this.total,
    required this.date,
    required this.category,
    this.remainingFreeActions,
    this.previewGated = false,
  });

  factory ReceiptAnalysisResult.fromJson(Map<String, dynamic> json) =>
      _$ReceiptAnalysisResultFromJson(json);

  factory ReceiptAnalysisResult.fromDynamicMap(Map<String, dynamic> map) {
    final merchant = (map['merchant']?.toString().trim() ?? '').isNotEmpty
        ? map['merchant'].toString().trim()
        : 'Receipt';

    final location = map['location']?.toString().trim() ?? '';
    final currencyCode =
        (map['currencyCode']?.toString().trim() ?? '').isNotEmpty
            ? map['currencyCode'].toString().trim()
            : 'USD';

    final rawCategory = map['category'];
    var categoryId = 7;

    if (rawCategory is Map && rawCategory['id'] is num) {
      categoryId = (rawCategory['id'] as num).toInt();
    }

    final category = defaultCategories.firstWhere(
      (cat) => cat.id == categoryId,
      orElse: () => defaultCategories.last,
    );

    final rawItems = map['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((item) {
          final itemMap = Map<String, dynamic>.from(item);

          return ReceiptItem(
            name: itemMap['name']?.toString().trim() ?? 'Item',
            price: (itemMap['price'] as num?)?.toDouble() ?? 0.0,
          );
        })
        .where((item) => item.name.isNotEmpty)
        .toList();

    final total = (map['total'] as num?)?.toDouble() ?? 0.0;
    final date = _dateFromJson(map['date']);

    int? remainingFreeActions;
    var previewGated = false;
    final quota = map['quota'];

    if (quota is Map) {
      if (quota['remaining'] is num) {
        remainingFreeActions = (quota['remaining'] as num).toInt();
      }

      previewGated = quota['previewGated'] == true;
    }

    return ReceiptAnalysisResult(
      merchant: merchant,
      location: location,
      currencyCode: currencyCode,
      items: items,
      total: total.abs(),
      date: date,
      category: category,
      remainingFreeActions: remainingFreeActions,
      previewGated: previewGated,
    );
  }

  static DateTime _dateFromJson(dynamic rawDate) {
    if (rawDate is int) {
      return DateTime.fromMillisecondsSinceEpoch(rawDate);
    }

    if (rawDate is String && rawDate.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(rawDate.trim());

      if (parsed != null) {
        final now = DateTime.now();

        return DateTime(
          parsed.year,
          parsed.month,
          parsed.day,
          now.hour,
          now.minute,
        );
      }
    }

    return DateTime.now();
  }
}

@JsonSerializable(createToJson: false)
class ReceiptItem {
  final String name;
  final double price;

  const ReceiptItem({
    required this.name,
    required this.price,
  });

  factory ReceiptItem.fromJson(Map<String, dynamic> json) =>
      _$ReceiptItemFromJson(json);
}
