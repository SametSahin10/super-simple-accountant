import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/monthly_summary.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';

class MonthlySummaryCard extends StatelessWidget {
  final DateTime selectedMonth;
  final MonthlySummary summary;
  final CurrencyFormatter currencyFormatter;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final bool canGoNext;

  const MonthlySummaryCard({
    super.key,
    required this.selectedMonth,
    required this.summary,
    required this.currencyFormatter,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.canGoNext,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final localeTag = Localizations.localeOf(context).toString();
    final monthLabel = DateFormat('MMMM yyyy', localeTag).format(selectedMonth);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MonthSwitcherHeader(
            monthLabel: monthLabel,
            onPreviousMonth: onPreviousMonth,
            onNextMonth: onNextMonth,
            canGoNext: canGoNext,
          ),
          const SizedBox(height: 14),
          Text(
            context.l10n.netBalance,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              currencyFormatter.format(summary.net),
              textAlign: TextAlign.center,
              style: AppTheme.tabularAmountStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _SummaryMetricTile(
                    label: context.l10n.incomeLabel,
                    amountText: currencyFormatter.format(summary.income),
                    icon: Icons.arrow_downward_rounded,
                    accentColor: colors.income,
                    backgroundColor: colors.incomeSoft,
                  ),
                ),
                VerticalDivider(
                  width: 24,
                  thickness: 1,
                  color: colors.border,
                ),
                Expanded(
                  child: _SummaryMetricTile(
                    label: context.l10n.expensesLabel,
                    amountText: currencyFormatter.format(summary.expenses),
                    icon: Icons.arrow_upward_rounded,
                    accentColor: colors.expense,
                    backgroundColor: colors.expenseSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthSwitcherHeader extends StatelessWidget {
  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final bool canGoNext;

  const _MonthSwitcherHeader({
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.canGoNext,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _MonthArrowButton(
          key: const ValueKey('previous_month_button'),
          icon: Icons.chevron_left_rounded,
          onTap: onPreviousMonth,
        ),
        Text(
          monthLabel,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
        ),
        _MonthArrowButton(
          key: const ValueKey('next_month_button'),
          icon: Icons.chevron_right_rounded,
          onTap: canGoNext ? onNextMonth : null,
        ),
      ],
    );
  }
}

class _MonthArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _MonthArrowButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onTap != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: colors.subtleSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? colors.textPrimary
              : colors.textSecondary.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  final String label;
  final String amountText;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;

  const _SummaryMetricTile({
    required this.label,
    required this.amountText,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amountText,
                    style: AppTheme.tabularAmountStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
