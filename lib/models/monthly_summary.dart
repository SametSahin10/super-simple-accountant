class MonthlySummary {
  final double income;
  final double expenses;

  const MonthlySummary({
    required this.income,
    required this.expenses,
  });

  double get net => income - expenses;
}
