import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/formatters.dart';

class BudgetStatusCard extends StatelessWidget {
  const BudgetStatusCard({
    super.key,
    required this.spent,
    required this.budget,
    this.minHeight = 380,
  });
  final double spent;
  final double budget;
  final double minHeight;
  @override
  Widget build(BuildContext context) {
    final hasBudget = budget > 0;
    final usage = hasBudget
        ? (spent / budget).clamp(0.0, double.infinity)
        : 0.0;
    final progressColor = usage >= 1
        ? const Color(0xFFFF727E)
        : usage >= .8
        ? const Color(0xFFFFC16E)
        : const Color(0xFFE8D9FF);
    final remaining = budget - spent;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB29AFF), Color(0xFF8144EB), Color(0xFF5324B7)],
          stops: [0, .5, 1],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(DateTime.now()),
                style: const TextStyle(
                  color: Color(0xFFF2E9FF),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Spent this month',
                style: TextStyle(color: Color(0xFFF2E9FF), fontSize: 14),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  CurrencyFormatter.format(spent),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -1.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (hasBudget)
            Wrap(
              spacing: 28,
              runSpacing: 20,
              children: [
                _BudgetFigure(
                  label: remaining >= 0 ? 'Remaining' : 'over budget',
                  amount: remaining.abs(),
                ),
                _BudgetFigure(label: 'Monthly limit', amount: budget),
              ],
            )
          else
            const Text(
              'No monthly budget set',
              style: TextStyle(color: Color(0xFFF2E9FF), fontSize: 16),
            ),
          const SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: usage.clamp(0.0, 1.0)),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: progressColor,
                  backgroundColor: Colors.black.withValues(alpha: .18),
                  semanticsLabel: hasBudget
                      ? 'Monthly budget used'
                      : 'No monthly budget set',
                  semanticsValue: hasBudget
                      ? '${(usage.clamp(0.0, 1.0) * 100).round()}'
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                hasBudget
                    ? '${(usage * 100).round()}% of monthly budget used'
                    : 'Budget progress unavailable',
                style: const TextStyle(color: Color(0xFFF2E9FF), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetFigure extends StatelessWidget {
  const _BudgetFigure({required this.label, required this.amount});
  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: Color(0xFFF2E9FF), fontSize: 14),
      ),
      const SizedBox(height: 6),
      Text(
        CurrencyFormatter.format(amount),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w400,
        ),
      ),
    ],
  );
}
