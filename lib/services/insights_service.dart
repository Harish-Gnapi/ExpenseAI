import '../models/expense.dart';
import '../models/category.dart';

// ─── Insight models ──────────────────────────────────────────────────────────

enum InsightType { warning, suggestion, positive, info }

class InsightItem {
  final String icon;
  final String title;
  final String description;
  final double savingsAmount;
  final InsightType type;

  InsightItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.savingsAmount,
    required this.type,
  });
}

// ─── Analytics helpers ────────────────────────────────────────────────────────

/// Pure analytics computed from local expense data — no extra DB calls.
class InsightsService {
  /// Spending per category for [month]/[year].
  static Map<ExpenseCategory, double> categoryBreakdown(
    List<Expense> expenses, {
    int? month,
    int? year,
  }) {
    final now = DateTime.now();
    final m = month ?? now.month;
    final y = year ?? now.year;
    final result = <ExpenseCategory, double>{};
    for (final e in expenses) {
      if (e.date.month == m && e.date.year == y) {
        result[e.category] = (result[e.category] ?? 0) + e.amount;
      }
    }
    return result;
  }

  /// Total spending per calendar month for the last [months] months.
  static List<({DateTime month, double total})> monthlyTrend(
    List<Expense> expenses, {
    int months = 6,
  }) {
    final now = DateTime.now();
    return List.generate(months, (i) {
      int m = now.month - (months - 1 - i);
      int y = now.year;
      while (m <= 0) {
        m += 12;
        y -= 1;
      }
      final total = expenses
          .where((e) => e.date.month == m && e.date.year == y)
          .fold(0.0, (s, e) => s + e.amount);
      return (month: DateTime(y, m), total: total);
    });
  }

  /// Average daily spend this month.
  static double dailyAverage(double monthlyTotal) {
    final days = DateTime.now().day;
    return days > 0 ? monthlyTotal / days : 0;
  }

  /// Category with highest spending this month.
  static MapEntry<ExpenseCategory, double>? topCategory(
    Map<ExpenseCategory, double> breakdown,
  ) {
    if (breakdown.isEmpty) return null;
    return breakdown.entries.reduce((a, b) => a.value > b.value ? a : b);
  }

  /// Generate text-based insight cards from expense data.
  static List<InsightItem> generateInsights({
    required List<Expense> expenses,
    required double monthlyTotal,
    required Map<ExpenseCategory, double> breakdown,
    required double dailyAvg,
  }) {
    final now = DateTime.now();
    final insights = <InsightItem>[];

    // ── Spending pace ─────────────────────────────────────────────────────
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final projectedTotal = dailyAvg * daysInMonth;
    final lastMonthTotal = expenses
        .where((e) => e.date.month == now.month - 1 && e.date.year == now.year)
        .fold(0.0, (s, e) => s + e.amount);

    if (projectedTotal > monthlyTotal * 1.2 && monthlyTotal > 0) {
      insights.add(
        InsightItem(
          icon: '📈',
          title: 'Spending Pace Alert',
          description:
              'At your current rate you\'ll spend roughly ₹${projectedTotal.toStringAsFixed(0)} '
              'this month — ${((projectedTotal - monthlyTotal) / monthlyTotal * 100).toStringAsFixed(0)}% '
              'more than what you\'ve spent so far.',
          savingsAmount: 0,
          type: InsightType.warning,
        ),
      );
    }

    // ── Compare to last month ─────────────────────────────────────────────
    if (lastMonthTotal > 0) {
      final diff = monthlyTotal - lastMonthTotal;
      final pct = (diff.abs() / lastMonthTotal * 100).toStringAsFixed(0);
      if (diff < 0) {
        insights.add(
          InsightItem(
            icon: '🎯',
            title: 'Great Progress!',
            description:
                'You\'ve spent $pct% less than last month so far. '
                'Keep it up — you\'re trending in the right direction.',
            savingsAmount: diff.abs(),
            type: InsightType.positive,
          ),
        );
      } else if (diff > lastMonthTotal * 0.2) {
        insights.add(
          InsightItem(
            icon: '⚠️',
            title: 'Higher Than Last Month',
            description:
                'You\'re spending $pct% more than the same period last month. '
                'Review your top categories to find where you can cut back.',
            savingsAmount: 0,
            type: InsightType.warning,
          ),
        );
      }
    }

    // ── Top category tip ──────────────────────────────────────────────────
    final top = topCategory(breakdown);
    if (top != null && monthlyTotal > 0) {
      final pct = (top.value / monthlyTotal * 100).toStringAsFixed(0);
      insights.add(
        InsightItem(
          icon: _categoryIcon(top.key),
          title: '${top.key.label} is Your Top Spend',
          description:
              'You\'ve spent ₹${top.value.toStringAsFixed(0)} on ${top.key.label} '
              'this month — $pct% of your total spending.',
          savingsAmount: 0,
          type: top.value / monthlyTotal > 0.5
              ? InsightType.warning
              : InsightType.info,
        ),
      );
    }

    // ── Subscription count ────────────────────────────────────────────────
    final subCount = _countMerchantRecurrences(expenses);
    if (subCount > 0) {
      insights.add(
        InsightItem(
          icon: '🔄',
          title: 'Recurring Payments Detected',
          description:
              '$subCount merchant${subCount > 1 ? 's appear' : ' appears'} '
              'to charge you every month. Check the Subscriptions section '
              'to review them.',
          savingsAmount: 0,
          type: InsightType.info,
        ),
      );
    }

    // ── Daily average ─────────────────────────────────────────────────────
    if (dailyAvg > 0) {
      insights.add(
        InsightItem(
          icon: '📅',
          title: 'Daily Spending Average',
          description:
              'You\'re spending an average of ₹${dailyAvg.toStringAsFixed(0)} per day '
              'this month. Over a full year that\'s '
              '₹${(dailyAvg * 365).toStringAsFixed(0)}.',
          savingsAmount: 0,
          type: InsightType.info,
        ),
      );
    }

    return insights;
  }

  static int _countMerchantRecurrences(List<Expense> expenses) {
    final monthSets = <String, Set<String>>{};
    for (final e in expenses) {
      final merchant = (e.merchant ?? e.title).trim().toLowerCase();
      final key = '$merchant|${e.amount.toStringAsFixed(2)}';
      monthSets.putIfAbsent(key, () => {});
      monthSets[key]!.add('${e.date.year}-${e.date.month}');
    }
    return monthSets.values.where((s) => s.length >= 2).length;
  }

  static String _categoryIcon(ExpenseCategory cat) {
    switch (cat) {
      case ExpenseCategory.food:
        return '🍕';
      case ExpenseCategory.transport:
        return '🚗';
      case ExpenseCategory.entertainment:
        return '🎬';
      case ExpenseCategory.shopping:
        return '🛍️';
      case ExpenseCategory.bills:
        return '💡';
      case ExpenseCategory.health:
        return '💊';
      case ExpenseCategory.education:
        return '📚';
      case ExpenseCategory.uncategorized:
      case ExpenseCategory.other:
        return '📦';
      case ExpenseCategory.income:
        return '💰';
    }
  }
}
