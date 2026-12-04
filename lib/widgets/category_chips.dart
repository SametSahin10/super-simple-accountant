import 'package:flutter/material.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/theme/app_colors.dart';

class CategoryChips extends StatelessWidget {
  final Category? selectedCategory;
  final ValueChanged<Category> onSelected;

  const CategoryChips({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: defaultCategories.map((category) {
        final isSelected = selectedCategory?.id == category.id;
        final accent = AppColors.categoryAccent(category.id);
        final icon = categoryIcons[category.id] ?? Icons.category_rounded;
        final label = getTranslatedCategoryName(context, category.id);

        return FilterChip(
          key: ValueKey('category_chip_${category.id}'),
          selected: isSelected,
          showCheckmark: false,
          avatar: Icon(
            icon,
            size: 16,
            color: isSelected ? theme.colorScheme.primary : accent,
          ),
          label: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? theme.colorScheme.primary
                  : colors.textPrimary,
            ),
          ),
          backgroundColor: colors.card,
          selectedColor: colors.primarySoft,
          side: BorderSide(
            color: isSelected ? theme.colorScheme.primary : colors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (_) => onSelected(category),
        );
      }).toList(),
    );
  }
}
