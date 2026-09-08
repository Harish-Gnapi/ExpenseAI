import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/transitions.dart';
import '../widgets/budget_status_card.dart';
import '../widgets/expense_sync_banner.dart';
import '../widgets/notification_widgets.dart';
import 'transactions_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => AutoTransactionListener(
    child: Consumer2<ExpenseProvider, BudgetProvider>(
      builder: (context, expenses, budgets, _) => RefreshIndicator(
        onRefresh: () async {
          await Future.wait([expenses.loadData(), budgets.loadBudgets()]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            BudgetStatusCard(
              spent: expenses.monthlyTotal,
              budget: budgets.totalMonthlyBudget,
              minHeight: (MediaQuery.sizeOf(context).height * .57).clamp(
                380.0,
                500.0,
              ),
            ),
            if (expenses.isSyncing ||
                expenses.pendingSyncCount > 0 ||
                expenses.loadError != null) ...[
              const SizedBox(height: 14),
              ExpenseSyncBanner(provider: expenses),
            ],
            if (expenses.expensesNeedingReview.isNotEmpty) ...[
              const SizedBox(height: 14),
              _ReviewQueueCard(
                count: expenses.expensesNeedingReview.length,
                onTap: () => Navigator.push(
                  context,
                  sharedAxisRoute(
                    const TransactionsScreen(showReviewQueue: true),
                  ),
                ),
              ),
            ],
            if (!expenses.hasNotificationPermission) ...[
              const SizedBox(height: 14),
              const NotificationPermissionBanner(),
            ],
          ],
        ),
      ),
    ),
  );
}

class _ReviewQueueCard extends StatelessWidget {
  const _ReviewQueueCard({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.warning.withValues(alpha: .22)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count ${count == 1 ? 'transaction needs' : 'transactions need'} review',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Confirm the merchant or category',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.warning,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
