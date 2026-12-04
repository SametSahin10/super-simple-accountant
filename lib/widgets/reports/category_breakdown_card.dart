import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/category_spend.dart';
import 'package:super_simple_accountant/theme/app_colors.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

class CategoryBreakdownCard extends StatelessWidget {
  final List<CategorySpend> items;
  final CurrencyFormatter currencyFormatter;

  const CategoryBreakdownCard({
    super.key,
    required this.items,
    required this.currencyFormatter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final totalSpend = items.fold(0.0, (sum, item) => sum + item.total);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.categoryBreakdownTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                context.l10n.noExpensesToBreakDown,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textSecondary),
              ),
            )
          else ...[
            SizedBox(
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      centerSpaceRadius: 52,
                      sectionsSpace: 2,
                      sections: items.map((item) {
                        return PieChartSectionData(
                          value: item.total,
                          color: AppColors.categoryAccent(item.category.id),
                          radius: 28,
                          showTitle: false,
                        );
                      }).toList(),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.expensesLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currencyFormatter.format(totalSpend),
                        style: AppTheme.tabularAmountStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var index = 0; index < items.length; index++) ...[
              _RankedCategoryRow(
                item: items[index],
                currencyFormatter: currencyFormatter,
              ),
              if (index < items.length - 1) const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

class _RankedCategoryRow extends StatelessWidget {
  final CategorySpend item;
  final CurrencyFormatter currencyFormatter;

  const _RankedCategoryRow({
    required this.item,
    required this.currencyFormatter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final accent = AppColors.categoryAccent(item.category.id);
    final icon = categoryIcons[item.category.id] ?? Icons.category_rounded;
    final name = getTranslatedCategoryName(context, item.category.id);
    final pctLabel = '${item.percentage.toStringAsFixed(0)}%';

    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              pctLabel,
              style: TextStyle(
                fontSize: 12,
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              currencyFormatter.format(item.total),
              style: AppTheme.tabularAmountStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (item.percentage / 100).clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: colors.subtleSurface,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
      ],
    );
  }
}
