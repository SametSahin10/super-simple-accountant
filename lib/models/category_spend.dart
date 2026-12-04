import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';

class CategorySpend {
  final Category category;
  final double total;
  final double percentage;

  const CategorySpend({
    required this.category,
    required this.total,
    required this.percentage,
  });
}

List<CategorySpend> buildCategoryBreakdown(List<Entry> entries) {
  final totalsByCategoryId = <int, double>{};
  var grandTotal = 0.0;

  for (final entry in entries) {
    if (!entry.amount.isNegative) continue;

    final absAmount = entry.amount.abs();
    final categoryId = entry.category?.id ?? 7;

    totalsByCategoryId[categoryId] =
        (totalsByCategoryId[categoryId] ?? 0.0) + absAmount;
    grandTotal += absAmount;
  }

  if (grandTotal <= 0) return const [];

  final list = totalsByCategoryId.entries.map((item) {
    final category = defaultCategories.firstWhere(
      (cat) => cat.id == item.key,
      orElse: () => defaultCategories.last,
    );

    return CategorySpend(
      category: category,
      total: item.value,
      percentage: (item.value / grandTotal) * 100,
    );
  }).toList();

  list.sort((a, b) => b.total.compareTo(a.total));
  return list;
}
