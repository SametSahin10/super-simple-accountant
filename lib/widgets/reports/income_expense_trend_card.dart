import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

enum ChartGrouping { daily, weekly, monthly }

class _TrendBucket {
  final String label;
  double income = 0;
  double expense = 0;

  _TrendBucket(this.label);
}

class IncomeExpenseTrendCard extends StatefulWidget {
  final List<Entry> entries;
  final CurrencyFormatter currencyFormatter;

  const IncomeExpenseTrendCard({
    super.key,
    required this.entries,
    required this.currencyFormatter,
  });

  @override
  State<IncomeExpenseTrendCard> createState() => _IncomeExpenseTrendCardState();
}

class _IncomeExpenseTrendCardState extends State<IncomeExpenseTrendCard> {
  ChartGrouping _grouping = ChartGrouping.daily;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final buckets = _buildBuckets(context);
    final totalIncome = buckets.fold(0.0, (sum, b) => sum + b.income);
    final totalExpense = buckets.fold(0.0, (sum, b) => sum + b.expense);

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.incomeVsExpensesTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              _LegendRow(
                incomeColor: colors.income,
                expenseColor: colors.expense,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _GroupingSelector(
            grouping: _grouping,
            onChanged: (next) => setState(() => _grouping = next),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CompactTotalChip(
                  label: context.l10n.incomeLabel,
                  value: widget.currencyFormatter.format(totalIncome),
                  color: colors.income,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactTotalChip(
                  label: context.l10n.expensesLabel,
                  value: widget.currencyFormatter.format(totalExpense),
                  color: colors.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 210,
            child: _TrendBarChart(
              buckets: buckets,
              incomeColor: colors.income,
              expenseColor: colors.expense,
              labelColor: colors.textSecondary,
              gridColor: colors.border,
            ),
          ),
        ],
      ),
    );
  }

  List<_TrendBucket> _buildBuckets(BuildContext context) {
    final now = DateTime.now();
    final localeTag = Localizations.localeOf(context).toString();

    if (_grouping == ChartGrouping.daily) {
      final start = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 6));
      final buckets = List.generate(7, (index) {
        final day = start.add(Duration(days: index));
        return _TrendBucket(DateFormat('EEE', localeTag).format(day));
      });

      for (final entry in widget.entries) {
        final dayOnly = DateTime(
          entry.createdAt.year,
          entry.createdAt.month,
          entry.createdAt.day,
        );
        final diff = dayOnly.difference(start).inDays;

        if (diff >= 0 && diff < 7) {
          _accumulate(buckets[diff], entry.amount);
        }
      }

      return buckets;
    }

    if (_grouping == ChartGrouping.weekly) {
      final today = DateTime(now.year, now.month, now.day);
      final currentWeekStart =
          today.subtract(Duration(days: today.weekday - 1));
      final oldestWeekStart = currentWeekStart.subtract(const Duration(days: 21));

      final buckets = List.generate(4, (index) {
        final weekStart = oldestWeekStart.add(Duration(days: index * 7));
        return _TrendBucket(DateFormat('M/d').format(weekStart));
      });

      for (final entry in widget.entries) {
        final entryDay = DateTime(
          entry.createdAt.year,
          entry.createdAt.month,
          entry.createdAt.day,
        );
        final diffDays = entryDay.difference(oldestWeekStart).inDays;

        if (diffDays >= 0 && diffDays < 28) {
          final bucketIndex = diffDays ~/ 7;
          _accumulate(buckets[bucketIndex], entry.amount);
        }
      }

      return buckets;
    }

    // Monthly (last 6 months)
    final buckets = List.generate(6, (index) {
      final offset = 5 - index;
      final monthDate = DateTime(now.year, now.month - offset);
      return _TrendBucket(DateFormat('MMM', localeTag).format(monthDate));
    });

    final startMonth = DateTime(now.year, now.month - 5);

    for (final entry in widget.entries) {
      final monthDiff = (entry.createdAt.year - startMonth.year) * 12 +
          (entry.createdAt.month - startMonth.month);

      if (monthDiff >= 0 && monthDiff < 6) {
        _accumulate(buckets[monthDiff], entry.amount);
      }
    }

    return buckets;
  }

  void _accumulate(_TrendBucket bucket, double amount) {
    if (amount >= 0) {
      bucket.income += amount;
    } else {
      bucket.expense += amount.abs();
    }
  }
}

class _GroupingSelector extends StatelessWidget {
  final ChartGrouping grouping;
  final ValueChanged<ChartGrouping> onChanged;

  const _GroupingSelector({
    required this.grouping,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ChartGrouping>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: ChartGrouping.daily,
          label: Text(context.l10n.reports_screen_grouping_daily),
        ),
        ButtonSegment(
          value: ChartGrouping.weekly,
          label: Text(context.l10n.reports_screen_grouping_weekly),
        ),
        ButtonSegment(
          value: ChartGrouping.monthly,
          label: Text(context.l10n.reports_screen_grouping_monthly),
        ),
      ],
      selected: {grouping},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color incomeColor;
  final Color expenseColor;

  const _LegendRow({
    required this.incomeColor,
    required this.expenseColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _LegendDot(color: incomeColor, label: context.l10n.incomeLabel),
        const SizedBox(width: 10),
        _LegendDot(color: expenseColor, label: context.l10n.expensesLabel),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.appColors.textSecondary,
                fontSize: 11,
              ),
        ),
      ],
    );
  }
}

class _CompactTotalChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CompactTotalChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.subtleSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.tabularAmountStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendBarChart extends StatelessWidget {
  final List<_TrendBucket> buckets;
  final Color incomeColor;
  final Color expenseColor;
  final Color labelColor;
  final Color gridColor;

  const _TrendBarChart({
    required this.buckets,
    required this.incomeColor,
    required this.expenseColor,
    required this.labelColor,
    required this.gridColor,
  });

  @override
  Widget build(BuildContext context) {
    var maxValue = 0.0;

    for (final bucket in buckets) {
      maxValue = math.max(maxValue, math.max(bucket.income, bucket.expense));
    }

    final chartMaxY = maxValue > 0 ? maxValue * 1.2 : 100.0;

    return BarChart(
      duration: const Duration(milliseconds: 220),
      BarChartData(
        maxY: chartMaxY,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: gridColor,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();

                if (index < 0 || index >= buckets.length) {
                  return const SizedBox.shrink();
                }

                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    buckets[index].label,
                    style: TextStyle(fontSize: 11, color: labelColor),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(buckets.length, (index) {
          final bucket = buckets[index];

          return BarChartGroupData(
            x: index,
            barsSpace: 4,
            barRods: [
              BarChartRodData(
                toY: bucket.income,
                width: 8,
                color: incomeColor,
                borderRadius: BorderRadius.circular(4),
              ),
              BarChartRodData(
                toY: bucket.expense,
                width: 8,
                color: expenseColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }),
      ),
    );
  }
}
