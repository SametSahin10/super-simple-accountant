import 'package:flutter/material.dart';

/// Emerald Ledger color palette for Light and Dark modes.
class AppColors {
  AppColors._();

  // Light Mode — Royal Purple primary + neutral ledger surfaces
  static const Color canvasLight = Color(0xFFF7F8FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFF0EEF8);
  static const Color borderLight = Color(0xFFE5E7F0);
  static const Color primaryLight = Color(0xFF6344E8);
  static const Color primarySoftLight = Color(0xFFEEEAFE);
  static const Color textPrimaryLight = Color(0xFF101828);
  static const Color textSecondaryLight = Color(0xFF667085);
  static const Color incomeLight = Color(0xFF0E9F6E);
  static const Color incomeSoftLight = Color(0xFFE7F7F1);
  static const Color expenseLight = Color(0xFFE05252);
  static const Color expenseSoftLight = Color(0xFFFDECEC);

  // Dark Mode
  static const Color canvasDark = Color(0xFF0D1117);
  static const Color surfaceDark = Color(0xFF161B22);
  static const Color surfaceSubtleDark = Color(0xFF1E1D2C);
  static const Color borderDark = Color(0xFF2B2D42);
  static const Color primaryDark = Color(0xFF8B74FF);
  static const Color primarySoftDark = Color(0xFF231B42);
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color incomeDark = Color(0xFF22C58B);
  static const Color incomeSoftDark = Color(0xFF102E24);
  static const Color expenseDark = Color(0xFFF87171);
  static const Color expenseSoftDark = Color(0xFF33191B);

  static Color categoryAccent(int? categoryId) {
    switch (categoryId) {
      case 1:
        return const Color(0xFFEA580C); // Food & Drinks
      case 2:
        return const Color(0xFF2563EB); // Shopping
      case 3:
        return const Color(0xFF0891B2); // Transport
      case 4:
        return const Color(0xFF7C3AED); // Home
      case 5:
        return const Color(0xFFDB2777); // Entertainment
      case 6:
        return const Color(0xFF059669); // Health
      case 7:
      default:
        return const Color(0xFF64748B); // Other
    }
  }
}

class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color canvas;
  final Color card;
  final Color subtleSurface;
  final Color border;
  final Color primarySoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;

  const AppSemanticColors({
    required this.canvas,
    required this.card,
    required this.subtleSurface,
    required this.border,
    required this.primarySoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
  });

  static const light = AppSemanticColors(
    canvas: AppColors.canvasLight,
    card: AppColors.surfaceLight,
    subtleSurface: AppColors.surfaceSubtleLight,
    border: AppColors.borderLight,
    primarySoft: AppColors.primarySoftLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    income: AppColors.incomeLight,
    incomeSoft: AppColors.incomeSoftLight,
    expense: AppColors.expenseLight,
    expenseSoft: AppColors.expenseSoftLight,
  );

  static const dark = AppSemanticColors(
    canvas: AppColors.canvasDark,
    card: AppColors.surfaceDark,
    subtleSurface: AppColors.surfaceSubtleDark,
    border: AppColors.borderDark,
    primarySoft: AppColors.primarySoftDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    income: AppColors.incomeDark,
    incomeSoft: AppColors.incomeSoftDark,
    expense: AppColors.expenseDark,
    expenseSoft: AppColors.expenseSoftDark,
  );

  @override
  AppSemanticColors copyWith({
    Color? canvas,
    Color? card,
    Color? subtleSurface,
    Color? border,
    Color? primarySoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? income,
    Color? incomeSoft,
    Color? expense,
    Color? expenseSoft,
  }) {
    return AppSemanticColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      border: border ?? this.border,
      primarySoft: primarySoft ?? this.primarySoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      income: income ?? this.income,
      incomeSoft: incomeSoft ?? this.incomeSoft,
      expense: expense ?? this.expense,
      expenseSoft: expenseSoft ?? this.expenseSoft,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;

    return AppSemanticColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      income: Color.lerp(income, other.income, t)!,
      incomeSoft: Color.lerp(incomeSoft, other.incomeSoft, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseSoft: Color.lerp(expenseSoft, other.expenseSoft, t)!,
    );
  }
}
