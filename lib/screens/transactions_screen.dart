import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';

import '../utils/formatters.dart';
import '../widgets/expense_card.dart';
import '../widgets/expense_sync_banner.dart';
import '../utils/transitions.dart';
import 'edit_expense_screen.dart';
import 'insights_screen.dart';

enum _Filter { all, review, today, week, month }

enum _Sort { dateDesc, dateAsc, amountDesc, amountAsc }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, this.showReviewQueue = false});

  final bool showReviewQueue;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _search = '';
  late _Filter _filter;
  _Sort _sort = _Sort.dateDesc;
  ExpenseSource? _source;
  String _type = 'All';
  bool _reviewOnly = false;

  @override
  void initState() {
    super.initState();
    _filter = _Filter.all;
    _reviewOnly = widget.showReviewQueue;
  }

  List<Expense> _applyFilter(List<Expense> expenses) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Parse smart search token once
    final smartSearch = _parseSmartSearch(_search);

    return expenses.where((e) {
      // ── Smart search ────────────────────────────────────────────────────
      if (!smartSearch(e)) return false;
      if (_reviewOnly && e.reviewStatus != ExpenseReviewStatus.needsReview)
        return false;
      if (_source != null && e.source != _source) return false;
      if (_type == 'Income' && e.category.name != 'income') return false;
      if (_type == 'Expense' && e.category.name == 'income') return false;

      // ── Time filter ─────────────────────────────────────────────────────
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      switch (_filter) {
        case _Filter.review:
          return e.reviewStatus == ExpenseReviewStatus.needsReview;
        case _Filter.today:
          return d == today;
        case _Filter.week:
          return today.difference(d).inDays >= 0 &&
              today.difference(d).inDays < 7;
        case _Filter.month:
          return e.date.year == now.year && e.date.month == now.month;
        case _Filter.all:
          return true;
      }
    }).toList();
  }

  /// Returns a predicate that applies the smart search query [query] to an expense.
  ///
  /// Supported tokens:
  ///   `>500`        amount greater than 500
  ///   `<200`        amount less than 200
  ///   `=500`        amount exactly 500 (±1 tolerance)
  ///   `food`        matches title, merchant, or category label
  bool Function(Expense) _parseSmartSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) return (_) => true;

    // Amount comparisons: >500, <200, =300
    if (q.startsWith('>') || q.startsWith('<') || q.startsWith('=')) {
      final op = q[0];
      final num = double.tryParse(q.substring(1).trim());
      if (num != null) {
        return (e) {
          switch (op) {
            case '>':
              return e.amount > num;
            case '<':
              return e.amount < num;
            case '=':
              return (e.amount - num).abs() < 1;
            default:
              return true;
          }
        };
      }
    }

    // Text search: title, merchant, category label, notes
    final lower = q.toLowerCase();
    return (e) {
      if (e.title.toLowerCase().contains(lower)) return true;
      if (e.merchant?.toLowerCase().contains(lower) == true) return true;
      if (e.category.label.toLowerCase().contains(lower)) return true;
      if (e.notes?.toLowerCase().contains(lower) == true) return true;
      return false;
    };
  }

  List<Expense> _applySort(List<Expense> expenses) {
    final list = List<Expense>.from(expenses);
    switch (_sort) {
      case _Sort.dateDesc:
        list.sort((a, b) => b.date.compareTo(a.date));
      case _Sort.dateAsc:
        list.sort((a, b) => a.date.compareTo(b.date));
      case _Sort.amountDesc:
        list.sort((a, b) => b.amount.compareTo(a.amount));
      case _Sort.amountAsc:
        list.sort((a, b) => a.amount.compareTo(b.amount));
    }
    return list;
  }

  String _filterLabel(_Filter f) {
    switch (f) {
      case _Filter.all:
        return 'All';
      case _Filter.review:
        return 'Needs review';
      case _Filter.today:
        return 'Today';
      case _Filter.week:
        return 'This Week';
      case _Filter.month:
        return 'This Month';
    }
  }

  void _openEdit(BuildContext context, Expense expense) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditExpenseScreen(expense: expense)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer<ExpenseProvider>(
          builder: (context, provider, _) {
            final sorted = _applySort(_applyFilter(provider.expenses));
            final grouped = <String, List<Expense>>{};
            for (final expense in sorted) {
              grouped
                  .putIfAbsent(
                    DateFormat('MMMM, yyyy').format(expense.date),
                    () => [],
                  )
                  .add(expense);
            }
            return CustomScrollView(
              key: const PageStorageKey('transactions-scroll'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Activity',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        if (Navigator.canPop(context))
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close_rounded),
                          ),
                      ],
                    ),
                  ),
                ),
                if (provider.isSyncing ||
                    provider.pendingSyncCount > 0 ||
                    provider.loadError != null)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverToBoxAdapter(
                      child: ExpenseSyncBanner(provider: provider),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(40),
                            child: TextField(
                              onChanged: (value) =>
                                  setState(() => _search = value),
                              style: TextStyle(
                                color: cs.onSurface,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search transactions',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  size: 21,
                                  color: cs.onSurfaceVariant,
                                ),
                                filled: true,
                                fillColor: cs.surface,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(40),
                                  borderSide: BorderSide(color: cs.primary),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PopupMenuButton<_Sort>(
                          tooltip: 'Sort transactions',
                          initialValue: _sort,
                          onSelected: (value) => setState(() => _sort = value),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: _Sort.dateDesc,
                              child: Text('Newest first'),
                            ),
                            PopupMenuItem(
                              value: _Sort.dateAsc,
                              child: Text('Oldest first'),
                            ),
                            PopupMenuItem(
                              value: _Sort.amountDesc,
                              child: Text('Highest amount'),
                            ),
                            PopupMenuItem(
                              value: _Sort.amountAsc,
                              child: Text('Lowest amount'),
                            ),
                          ],
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: cs.surface,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.tune_rounded, size: 21),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Row(
                      children: [
                        _menu<_Filter>(
                          label: _reviewOnly ? 'Needs review' : 'Status',
                          selected: _reviewOnly,
                          options: const {
                            _Filter.all: 'All statuses',
                            _Filter.review: 'Needs review',
                          },
                          onChanged: (v) =>
                              setState(() => _reviewOnly = v == _Filter.review),
                        ),
                        _menu<_Filter>(
                          label:
                              _filter == _Filter.all ||
                                  _filter == _Filter.review
                              ? 'Date'
                              : _filterLabel(_filter),
                          selected:
                              _filter != _Filter.all &&
                              _filter != _Filter.review,
                          options: const {
                            _Filter.all: 'All dates',
                            _Filter.today: 'Today',
                            _Filter.week: 'This week',
                            _Filter.month: 'This month',
                          },
                          onChanged: (v) => setState(() => _filter = v),
                        ),
                        _menu<String>(
                          label: _source == null ? 'Source' : _source!.name,
                          selected: _source != null,
                          options: const {
                            'all': 'All sources',
                            'manual': 'Manual',
                            'notification': 'Automatic',
                            'receipt': 'Receipt',
                          },
                          onChanged: (v) => setState(
                            () => _source = v == 'all'
                                ? null
                                : ExpenseSource.values.byName(v),
                          ),
                        ),
                        _menu<String>(
                          label: _type == 'All' ? 'Type' : _type,
                          selected: _type != 'All',
                          options: const {
                            'All': 'All types',
                            'Income': 'Income',
                            'Expense': 'Expense',
                          },
                          onChanged: (v) => setState(() => _type = v),
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.isLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (sorted.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 60, 32, 40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 34,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            provider.expenses.isEmpty
                                ? 'Your activity starts here'
                                : 'No matching transactions',
                            style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 21,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.expenses.isEmpty
                                ? 'Add an expense to see your spending, all in one place.'
                                : 'Try another search or adjust your filters.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverList.list(
                    children: grouped.entries
                        .map(
                          (group) => Padding(
                            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    0,
                                    8,
                                    8,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      spacing: 12,
                                      runSpacing: 6,
                                      children: [
                                        Text(
                                          group.key,
                                          style: TextStyle(
                                            color: cs.onSurface,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                        Text(
                                          'Net ${CurrencyFormatter.format(group.value.fold<double>(0, (sum, e) => sum + (e.category.name == 'income' ? e.amount : -e.amount)))} INR',
                                          style: TextStyle(
                                            color: cs.onSurfaceVariant,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                ...group.value.map(
                                  (expense) => Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: ExpenseCard(
                                      expense: expense,
                                      onDelete: () =>
                                          provider.deleteExpense(expense.id),
                                      onTap: () => _openEdit(context, expense),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        sharedAxisRoute(const InsightsScreen()),
                      ),
                      icon: const Icon(Icons.insights_outlined, size: 18),
                      label: const Text('Spending insights'),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _menu<T>({
    required String label,
    required bool selected,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: PopupMenuButton<T>(
        tooltip: label,
        onSelected: onChanged,
        itemBuilder: (_) => options.entries
            .map((e) => PopupMenuItem<T>(value: e.key, child: Text(e.value)))
            .toList(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surface,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected ? cs.primary : cs.onSurface,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: selected ? cs.primary : cs.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
