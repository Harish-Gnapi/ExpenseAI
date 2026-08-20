import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../models/goal.dart';
import '../models/category.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/goal_provider.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/transitions.dart';
import '../widgets/notification_widgets.dart';
import 'goals_screen.dart';
import 'groups_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode &&
        const bool.fromEnvironment('DESIGN_PREVIEW', defaultValue: false)) {
      return const _DesignPreviewHome();
    }

    return AutoTransactionListener(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Consumer3<ExpenseProvider, BudgetProvider, GoalProvider>(
            builder: (context, expenses, budgets, goals, _) {
              final totalBudget = budgets.budgets.fold<double>(
                0,
                (sum, budget) => sum + budget.amount,
              );
              final activeGoal =
                  goals.activeGoals.isEmpty ? null : goals.activeGoals.first;

              return RefreshIndicator(
                color: AppColors.primaryStart,
                backgroundColor: AppColors.surfaceCard,
                onRefresh: () async {
                  await Future.wait([
                    expenses.loadData(),
                    budgets.loadBudgets(),
                    goals.load(),
                  ]);
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      sliver: SliverList.list(
                        children: [
                          const _HomeHeader(),
                          const SizedBox(height: 20),
                          Text(
                            DateFormat('MMMM yyyy').format(DateTime.now()),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _MonthlySummary(
                            provider: expenses,
                            totalBudget: totalBudget,
                          ),
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: 'Recent transactions',
                            action: 'View all',
                            onTap: () => Navigator.push(
                              context,
                              sharedAxisRoute(const TransactionsScreen()),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!expenses.hasNotificationPermission)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: NotificationPermissionBanner(),
                        ),
                      ),
                    if (expenses.isLoading)
                      const SliverToBoxAdapter(child: _LedgerLoading())
                    else if (expenses.expenses.isEmpty)
                      SliverToBoxAdapter(
                        child: _EmptyLedger(
                          onSeeAll: () => Navigator.push(
                            context,
                            sharedAxisRoute(const TransactionsScreen()),
                          ),
                        ),
                      )
                    else
                      _TransactionLedger(
                        expenses: expenses.expenses.take(6).toList(),
                        onDelete: expenses.deleteExpense,
                      ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 118),
                      sliver: SliverList.list(
                        children: [
                          if (activeGoal != null)
                            _GoalBand(
                              goal: activeGoal,
                              onTap: () => Navigator.push(
                                context,
                                sharedAxisRoute(const GoalsScreen()),
                              ),
                            )
                          else
                            _StartGoalBand(
                              onTap: () => Navigator.push(
                                context,
                                sharedAxisRoute(const GoalsScreen()),
                              ),
                            ),
                          const SizedBox(height: 14),
                          _SharedExpenseLink(
                            onTap: () => Navigator.push(
                              context,
                              sharedAxisRoute(const GroupsScreen()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DesignPreviewHome extends StatelessWidget {
  const _DesignPreviewHome();

  static final List<Expense> _transactions = [
    Expense(
      id: 'preview-1',
      title: 'Swiggy',
      merchant: 'Swiggy · Koramangala, Bengaluru',
      amount: 536,
      category: ExpenseCategory.food,
      date: DateTime(2025, 4, 18),
      notes: 'Auto-detected from notification',
    ),
    Expense(
      id: 'preview-2',
      title: 'Uber',
      merchant: 'Uber · Whitefield, Bengaluru',
      amount: 700,
      category: ExpenseCategory.transport,
      date: DateTime(2025, 4, 17),
      notes: 'Auto-detected from notification',
    ),
    Expense(
      id: 'preview-3',
      title: 'More Supermarket',
      merchant: 'More Supermarket · Bellandur',
      amount: 423,
      category: ExpenseCategory.shopping,
      date: DateTime(2025, 4, 16),
      notes: 'Auto-detected from notification',
    ),
    Expense(
      id: 'preview-4',
      title: 'BESCOM',
      merchant: 'BESCOM · Electricity',
      amount: 381,
      category: ExpenseCategory.bills,
      date: DateTime(2025, 4, 15),
      notes: 'Auto-detected from notification',
    ),
  ];

  static final FinancialGoal _goal = FinancialGoal(
    id: 'preview-goal',
    userId: 'preview',
    title: 'New laptop',
    targetAmount: 60000,
    currentAmount: 32450,
    deadline: DateTime(2025, 7, 31),
    iconName: 'laptop',
    colorHex: 'FFB86B',
    createdAt: DateTime(2025, 1, 1),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
          children: [
            const _HomeHeader(),
            const SizedBox(height: 18),
            const Text(
              'April 2025',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            _GlassSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Spent this month',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: Text(
                          '₹2,040',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 38,
                            height: 1,
                            letterSpacing: -1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        height: 54,
                        child: CustomPaint(
                          painter: const _TrendPainter(
                            [1750, 1880, 1790, 2190, 2230, 2040],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Text(
                        '15 transactions',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '•',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                      Icon(Icons.verified_rounded,
                          size: 16, color: AppColors.success),
                      SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Auto-capture on',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '↓ 8% vs Mar',
                        style: TextStyle(
                          color: AppColors.primaryStart,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _SectionHeader(
              title: 'Recent transactions',
              action: 'View all',
              onTap: () {},
            ),
            for (var index = 0; index < _transactions.length; index++) ...[
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 2 : 10, bottom: 3),
                child: Text(
                  DateFormatter.formatFull(_transactions[index].date),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _TransactionRow(expense: _transactions[index]),
              if (index < _transactions.length - 1) const Divider(indent: 56),
            ],
            const SizedBox(height: 16),
            _GoalBand(goal: _goal, onTap: () {}),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/icon/expenseai_logo_midnight_cobalt_transparent.png',
          width: 42,
          height: 42,
          semanticLabel: 'ExpenseAI logo',
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'ExpenseAI',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              letterSpacing: -.6,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Shared expenses',
          onPressed: () => Navigator.push(
            context,
            sharedAxisRoute(const GroupsScreen()),
          ),
          icon: const Icon(Icons.people_outline_rounded),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => Navigator.push(
            context,
            sharedAxisRoute(const SettingsScreen()),
          ),
          icon: const Icon(Icons.account_circle_outlined),
        ),
      ],
    );
  }
}

class _MonthlySummary extends StatelessWidget {
  const _MonthlySummary({required this.provider, required this.totalBudget});

  final ExpenseProvider provider;
  final double totalBudget;

  @override
  Widget build(BuildContext context) {
    final trend = provider.monthlyTrend(months: 6);
    final previous = trend.length > 1 ? trend[trend.length - 2].total : 0.0;
    final change = previous <= 0
        ? null
        : ((provider.monthlyTotal - previous) / previous * 100);
    final budgetProgress = totalBudget <= 0
        ? null
        : (provider.monthlyTotal / totalBudget).clamp(0.0, 1.0);

    return _GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spent this month',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  CurrencyFormatter.format(provider.monthlyTotal),
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 38,
                    height: 1,
                    letterSpacing: -1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(
                width: 120,
                height: 54,
                child: CustomPaint(
                  painter: _TrendPainter(trend.map((e) => e.total).toList()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '${provider.expenses.where((e) => e.date.month == DateTime.now().month && e.date.year == DateTime.now().year).length} transactions',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('•', style: TextStyle(color: AppColors.textMuted)),
              ),
              Icon(
                provider.hasNotificationPermission
                    ? Icons.verified_rounded
                    : Icons.notifications_off_outlined,
                size: 16,
                color: provider.hasNotificationPermission
                    ? AppColors.success
                    : AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  provider.hasNotificationPermission
                      ? 'Auto-capture on'
                      : 'Auto-capture off',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: provider.hasNotificationPermission
                        ? AppColors.success
                        : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (change != null)
                Text(
                  '${change <= 0 ? '↓' : '↑'} ${change.abs().round()}% vs last month',
                  style: TextStyle(
                    color: change <= 0
                        ? AppColors.primaryStart
                        : AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          if (budgetProgress != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: budgetProgress,
                minHeight: 5,
                color: budgetProgress > .9
                    ? AppColors.error
                    : AppColors.primaryStart,
                backgroundColor: AppColors.divider,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              letterSpacing: -.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: onTap,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.chevron_right_rounded, size: 19),
          label: Text(action),
        ),
      ],
    );
  }
}

class _TransactionLedger extends StatelessWidget {
  const _TransactionLedger({required this.expenses, required this.onDelete});

  final List<Expense> expenses;
  final Future<void> Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.builder(
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          final expense = expenses[index];
          final showDate =
              index == 0 || !_sameDay(expense.date, expenses[index - 1].date);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showDate)
                Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 4 : 12, bottom: 4),
                  child: Text(
                    DateFormatter.formatFull(expense.date),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              Dismissible(
                key: ValueKey(expense.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(context),
                onDismissed: (_) => onDelete(expense.id),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: AppColors.error.withValues(alpha: .12),
                  child:
                      const Icon(Icons.delete_outline, color: AppColors.error),
                ),
                child: _TransactionRow(expense: expense),
              ),
              if (index < expenses.length - 1)
                const Divider(indent: 56, endIndent: 0),
            ],
          );
        },
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete transaction?'),
            content:
                const Text('This transaction will be removed permanently.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final captured = expense.merchant != null ||
        (expense.notes?.toLowerCase().contains('auto') ?? false);
    return Semantics(
      button: true,
      label:
          '${expense.category.label}, ${CurrencyFormatter.format(expense.amount)}',
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          sharedAxisRoute(const TransactionsScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.divider),
                ),
                child: Icon(
                  expense.category.icon,
                  color: AppColors.primaryStart,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      expense.merchant ?? expense.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (captured) ...[
                      const SizedBox(height: 4),
                      const Row(
                        children: [
                          Icon(Icons.verified_rounded,
                              color: AppColors.success, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Auto-captured',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                CurrencyFormatter.format(expense.amount),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryStart,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalBand extends StatelessWidget {
  const _GoalBand({required this.goal, required this.onTap});

  final FinancialGoal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _GlassSurface(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider),
            ),
            child: const Icon(Icons.savings_outlined,
                color: AppColors.primaryStart),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${CurrencyFormatter.format(goal.currentAmount)} of ${CurrencyFormatter.format(goal.targetAmount)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: goal.progressPercent,
                    minHeight: 6,
                    color: AppColors.accentAlt,
                    backgroundColor: AppColors.divider,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${(goal.progressPercent * 100).round()}%',
            style: const TextStyle(
              color: AppColors.accentAlt,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.primaryStart),
        ],
      ),
    );
  }
}

class _StartGoalBand extends StatelessWidget {
  const _StartGoalBand({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _GlassSurface(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: const Row(
        children: [
          Icon(Icons.track_changes_outlined, color: AppColors.accentAlt),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start a purchase goal',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Turn a future purchase into a clear monthly target.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.primaryStart),
        ],
      ),
    );
  }
}

class _SharedExpenseLink extends StatelessWidget {
  const _SharedExpenseLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.people_outline_rounded,
                color: AppColors.textSecondary, size: 22),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Review shared expenses',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.primaryStart),
          ],
        ),
      ),
    );
  }
}

class _GlassSurface extends StatelessWidget {
  const _GlassSurface({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: dark
              ? AppColors.surfaceCard.withValues(alpha: .78)
              : Colors.white.withValues(alpha: .88),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: dark ? AppColors.surfaceBorder : AppColors.lightBorder,
              width: .9,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class _EmptyLedger extends StatelessWidget {
  const _EmptyLedger({required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined,
              color: AppColors.textMuted, size: 36),
          const SizedBox(height: 12),
          const Text(
            'No transactions yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Your captured and manual expenses will form a clear ledger here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 10),
          TextButton(
              onPressed: onSeeAll, child: const Text('Open transactions')),
        ],
      ),
    );
  }
}

class _LedgerLoading extends StatelessWidget {
  const _LedgerLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 42),
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range =
        (maxValue - minValue).abs() < .001 ? 1.0 : maxValue - minValue;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width
          : i / (values.length - 1) * size.width;
      final y = size.height -
          ((values[i] - minValue) / range * (size.height - 12)) -
          6;
      points.add(Offset(x, y));
    }

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final midpoint = (previous.dx + current.dx) / 2;
      line.cubicTo(
          midpoint, previous.dy, midpoint, current.dy, current.dx, current.dy);
    }

    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x556C8CFF), Color(0x006C8CFF)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.primaryStart
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(points.last, 4, Paint()..color = AppColors.primaryStart);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.values != values;
}
