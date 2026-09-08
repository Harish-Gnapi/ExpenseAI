import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Category enum representing the types of expenses
enum ExpenseCategory {
  food(
    label: 'Food & Dining',
    icon: Icons.restaurant_rounded,
    color: AppColors.food,
  ),
  transport(
    label: 'Transport',
    icon: Icons.directions_car_rounded,
    color: AppColors.transport,
  ),
  entertainment(
    label: 'Entertainment',
    icon: Icons.movie_rounded,
    color: AppColors.entertainment,
  ),
  shopping(
    label: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    color: AppColors.shopping,
  ),
  bills(
    label: 'Bills & Utilities',
    icon: Icons.receipt_long_rounded,
    color: AppColors.bills,
  ),
  health(
    label: 'Health',
    icon: Icons.favorite_rounded,
    color: AppColors.health,
  ),
  education(
    label: 'Education',
    icon: Icons.school_rounded,
    color: AppColors.education,
  ),
  other(
    label: 'Other',
    icon: Icons.more_horiz_rounded,
    color: AppColors.other,
  ),
  uncategorized(
    label: 'Uncategorized',
    icon: Icons.help_outline_rounded,
    color: AppColors.textMuted,
  ),
  income(
    label: 'Income',
    icon: Icons.add_chart_rounded,
    color: AppColors.success,
  );

  const ExpenseCategory({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  /// Create from a string (e.g., from JSON)
  static ExpenseCategory fromString(String value) {
    return ExpenseCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}
