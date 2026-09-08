import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';
import '../models/category.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cs.outline.withOpacity(0.12)),
            ),
            child: Icon(Icons.arrow_back_ios_new_rounded,
                color: cs.onSurface.withOpacity(0.6), size: 14),
          ),
          onPressed: () {
            HapticFeedback.selectionClick();
            Navigator.pop(context);
          },
        ),
        title: Text('Monthly Budgets',
            style: TextStyle(
                color: cs.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3)),
      ),
      body: Consumer2<BudgetProvider, ExpenseProvider>(
        builder: (context, budgetProvider, expenseProvider, _) {
          final spending = expenseProvider.categoryBreakdown;
          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              // ── Info banner ────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryStart.withOpacity(0.12),
                      AppColors.primaryEnd.withOpacity(0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.primaryStart.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.primaryStart, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Set one monthly limit, then use categories as optional guardrails.',
                        style: TextStyle(
                            color: cs.onSurface.withOpacity(0.7),
                            fontSize: 13,
                            height: 1.4,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),

              _OverallBudgetCard(
                budgetAmount: budgetProvider.totalMonthlyBudget,
                spentAmount: expenseProvider.monthlyTotal,
                onEdit: () => _showOverallBudgetDialog(
                  context,
                  budgetProvider,
                  budgetProvider.totalMonthlyBudget,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'CATEGORY LIMITS',
                style: AppTextStyles.labelCaps.copyWith(
                  color: cs.onSurface.withValues(alpha: .48),
                ),
              ),
              const SizedBox(height: 10),

              // ── Category budget cards ─────────────────────────────────
              ...ExpenseCategory.values
                  .where((cat) => cat != ExpenseCategory.income)
                  .map((cat) {
                final budget = budgetProvider.getBudgetAmount(cat.name);
                final spent = spending[cat] ?? 0.0;
                return _BudgetCategoryCard(
                  category: cat,
                  budgetAmount: budget,
                  spentAmount: spent,
                  onEdit: () =>
                      _showBudgetDialog(context, budgetProvider, cat, budget),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showOverallBudgetDialog(
    BuildContext context,
    BudgetProvider provider,
    double currentBudget,
  ) async {
    final ctrl = TextEditingController(
      text: currentBudget > 0 ? currentBudget.toStringAsFixed(0) : '',
    );
    String? error;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Monthly spending limit'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Limit',
              prefixText: '${AppStrings.currency} ',
              errorText: error,
              helperText: 'Used for your Home progress and spending pace.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final amount = double.tryParse(
                        ctrl.text.trim().replaceAll(',', ''),
                      );
                      if (amount == null || amount <= 0) {
                        setDialogState(
                          () => error = 'Enter an amount greater than zero.',
                        );
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        error = null;
                      });
                      final saved = await provider.setOverallBudget(amount);
                      if (!dialogContext.mounted) return;
                      if (saved) {
                        Navigator.pop(dialogContext);
                      } else {
                        setDialogState(() {
                          saving = false;
                          error = 'Could not save. Check your connection.';
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save limit'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  void _showBudgetDialog(
    BuildContext context,
    BudgetProvider provider,
    ExpenseCategory category,
    double currentBudget,
  ) {
    final cs = Theme.of(context).colorScheme;
    final ctrl = TextEditingController(
        text: currentBudget > 0 ? currentBudget.toStringAsFixed(0) : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(category.icon, color: category.color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(category.label,
                  style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set monthly budget limit',
                style: TextStyle(
                    color: cs.onSurface.withOpacity(0.6),
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: '₹ ',
                prefixStyle: TextStyle(
                    color: AppColors.primaryStart,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
                hintText: '0',
                hintStyle: TextStyle(
                    color: cs.onSurface.withOpacity(0.3),
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          Row(
            children: [
              if (currentBudget > 0)
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      provider.removeBudget(category.name);
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.accent.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Remove',
                        style: TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              if (currentBudget > 0) const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: TextButton.styleFrom(
                    backgroundColor: cs.onSurface.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Cancel',
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.6),
                          fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () {
                    final val = double.tryParse(ctrl.text.trim());
                    if (val != null && val > 0) {
                      provider.setBudget(category: category.name, amount: val);
                    }
                    Navigator.pop(ctx);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primaryStart.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Save',
                      style: TextStyle(
                          color: AppColors.primaryStart,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverallBudgetCard extends StatelessWidget {
  const _OverallBudgetCard({
    required this.budgetAmount,
    required this.spentAmount,
    required this.onEdit,
  });

  final double budgetAmount;
  final double spentAmount;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final configured = budgetAmount > 0;
    final progress =
        configured ? (spentAmount / budgetAmount).clamp(0.0, 1.0) : 0.0;
    final remaining = (budgetAmount - spentAmount).clamp(0.0, double.infinity);
    final over = configured && spentAmount > budgetAmount;
    final statusColor = over ? AppColors.error : AppColors.primaryStart;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outline.withValues(alpha: .55)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: statusColor,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly spending limit',
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          configured
                              ? '${CurrencyFormatter.format(remaining)} remaining'
                              : 'Set a clear limit for the month',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.edit_outlined,
                      color: cs.onSurfaceVariant, size: 19),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                configured ? CurrencyFormatter.format(budgetAmount) : 'Not set',
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 28,
                  height: 1,
                  letterSpacing: -.7,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (configured) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    color: statusColor,
                    backgroundColor: cs.outlineVariant,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${CurrencyFormatter.format(spentAmount)} spent',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      over
                          ? '${CurrencyFormatter.format(spentAmount - budgetAmount)} over'
                          : '${(progress * 100).round()}% used',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetCategoryCard extends StatelessWidget {
  final ExpenseCategory category;
  final double budgetAmount;
  final double spentAmount;
  final VoidCallback onEdit;

  const _BudgetCategoryCard({
    required this.category,
    required this.budgetAmount,
    required this.spentAmount,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasBudget = budgetAmount > 0;
    final progress =
        hasBudget ? (spentAmount / budgetAmount).clamp(0.0, 1.0) : 0.0;
    final isOverBudget = hasBudget && spentAmount > budgetAmount;
    final barColor = isOverBudget ? AppColors.accent : category.color;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onEdit();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOverBudget
                ? AppColors.accent.withOpacity(0.4)
                : cs.outline.withOpacity(0.12),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: category.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(category.icon, color: category.color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.label,
                          style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      hasBudget
                          ? Text(
                              isOverBudget
                                  ? '${CurrencyFormatter.format(spentAmount - budgetAmount)} over budget'
                                  : '${CurrencyFormatter.format(budgetAmount - spentAmount)} remaining',
                              style: TextStyle(
                                  color: isOverBudget
                                      ? AppColors.accent
                                      : cs.onSurface.withOpacity(0.45),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600),
                            )
                          : Text('No budget set',
                              style: TextStyle(
                                  color: cs.onSurface.withOpacity(0.35),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(spentAmount),
                      style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w900),
                    ),
                    if (hasBudget)
                      Text(
                        'of ${CurrencyFormatter.format(budgetAmount)}',
                        style: TextStyle(
                            color: cs.onSurface.withOpacity(0.4),
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
                Icon(Icons.edit_rounded,
                    size: 16, color: cs.onSurface.withOpacity(0.3)),
              ],
            ),
            if (hasBudget) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  children: [
                    Container(height: 5, color: cs.onSurface.withOpacity(0.08)),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        height: 5,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}% used',
                    style: TextStyle(
                        color: isOverBudget
                            ? AppColors.accent
                            : cs.onSurface.withOpacity(0.4),
                        fontSize: 10,
                        fontWeight: FontWeight.w600),
                  ),
                  if (isOverBudget)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('OVER BUDGET',
                          style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
