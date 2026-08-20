import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/expense_card.dart';
import 'edit_expense_screen.dart';

enum _Filter { all, today, week, month }

enum _Sort { dateDesc, dateAsc, amountDesc, amountAsc }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _search = '';
  _Filter _filter = _Filter.all;
  _Sort _sort = _Sort.dateDesc;

  List<Expense> _applyFilter(List<Expense> expenses) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Parse smart search token once
    final smartSearch = _parseSmartSearch(_search);

    return expenses.where((e) {
      // ── Smart search ────────────────────────────────────────────────────
      if (!smartSearch(e)) return false;

      // ── Time filter ─────────────────────────────────────────────────────
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      switch (_filter) {
        case _Filter.today:
          return d == today;
        case _Filter.week:
          return today.difference(d).inDays < 7;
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
      MaterialPageRoute(
        builder: (_) => EditExpenseScreen(expense: expense),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          final filtered = _applyFilter(provider.expenses);
          final sorted = _applySort(filtered);
          final grouped = _groupByDate(sorted);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── App bar ────────────────────────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                expandedHeight: 110,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Transactions',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          )),
                      Text(
                        '${sorted.length} entries',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withOpacity(0.4),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Search bar ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: cs.outline.withOpacity(0.2), width: 0.5),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: TextStyle(color: cs.onSurface, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search or filter: >500, food, swiggy...',
                        prefixIcon: Icon(Icons.search_rounded,
                            color: cs.onSurface.withOpacity(0.4), size: 20),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Filter chips + sort ────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _Filter.values.map((f) {
                              final selected = _filter == f;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _filter = f),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.primaryStart
                                          : cs.surface,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.primaryStart
                                            : cs.outline.withOpacity(0.3),
                                        width: selected ? 0 : 0.5,
                                      ),
                                    ),
                                    child: Text(
                                      _filterLabel(f),
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : cs.onSurface.withOpacity(0.6),
                                        fontSize: 12,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildSortButton(cs),
                    ],
                  ),
                ),
              ),

              // ── Month total banner ─────────────────────────────────────
              SliverToBoxAdapter(
                child: _buildMonthBanner(provider, cs),
              ),

              // ── Grouped transactions ───────────────────────────────────
              if (provider.isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primaryStart, strokeWidth: 2),
                  ),
                )
              else if (sorted.isEmpty)
                SliverFillRemaining(child: _buildEmpty(cs))
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final keys = grouped.keys.toList();
                      if (index >= keys.length) return null;
                      final dateKey = keys[index];
                      final items = grouped[dateKey]!;
                      return _buildDateGroup(
                          dateKey, items, provider, context);
                    },
                    childCount: grouped.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSortButton(ColorScheme cs) {
    return PopupMenuButton<_Sort>(
      onSelected: (s) => setState(() => _sort = s),
      color: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.outline.withOpacity(0.3), width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sort_rounded,
                size: 15, color: cs.onSurface.withOpacity(0.6)),
            const SizedBox(width: 4),
            Text('Sort',
                style: TextStyle(
                    color: cs.onSurface.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
      itemBuilder: (_) => [
        _sortItem(_Sort.dateDesc, 'Newest first',
            Icons.arrow_downward_rounded, cs),
        _sortItem(_Sort.dateAsc, 'Oldest first',
            Icons.arrow_upward_rounded, cs),
        _sortItem(_Sort.amountDesc, 'Highest amount',
            Icons.trending_up_rounded, cs),
        _sortItem(_Sort.amountAsc, 'Lowest amount',
            Icons.trending_down_rounded, cs),
      ],
    );
  }

  PopupMenuItem<_Sort> _sortItem(
      _Sort value, String label, IconData icon, ColorScheme cs) {
    final selected = _sort == value;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon,
              size: 16,
              color: selected
                  ? AppColors.primaryStart
                  : cs.onSurface.withOpacity(0.5)),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: selected ? AppColors.primaryStart : cs.onSurface,
                  fontSize: 13,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400)),
          if (selected) ...[
            const Spacer(),
            Icon(Icons.check_rounded,
                size: 14, color: AppColors.primaryStart),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthBanner(ExpenseProvider provider, ColorScheme cs) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: Theme.of(context).brightness == Brightness.dark
              ? const [AppColors.surfaceCard, AppColors.surface]
              : [
                  AppColors.primaryStart.withOpacity(0.08),
                  AppColors.primaryEnd.withOpacity(0.04),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.primaryStart.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('This month',
                  style: TextStyle(
                      color: cs.onSurface.withOpacity(0.4),
                      fontSize: 11,
                      letterSpacing: 0.5)),
              const SizedBox(height: 4),
              ShaderMask(
                shaderCallback: (b) => AppColors.goldGradient.createShader(b),
                child: Text(
                  CurrencyFormatter.format(provider.monthlyTotal),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Transactions',
                  style: TextStyle(
                      color: cs.onSurface.withOpacity(0.4),
                      fontSize: 11,
                      letterSpacing: 0.5)),
              const SizedBox(height: 4),
              Text(
                '${provider.expenses.length}',
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateGroup(String dateKey, List<Expense> items,
      ExpenseProvider provider, BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dayTotal = items.fold<double>(0, (s, e) => s + e.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(dateKey,
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.4),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  )),
              Text(CurrencyFormatter.format(dayTotal),
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
        ...items.map((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
              child: ExpenseCard(
                expense: e,
                onDelete: () => provider.deleteExpense(e.id),
                onTap: () => _openEdit(context, e),
              ),
            )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildEmpty(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryStart.withOpacity(0.15),
                  AppColors.primaryEnd.withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                  color: AppColors.primaryStart.withOpacity(0.2)),
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.primaryStart, size: 34),
          ),
          const SizedBox(height: 20),
          Text('No transactions found',
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Try a different filter or search term',
            style: TextStyle(
                color: cs.onSurface.withOpacity(0.4), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Map<String, List<Expense>> _groupByDate(List<Expense> expenses) {
    final map = <String, List<Expense>>{};
    for (final e in expenses) {
      final key = _formatDateKey(e.date);
      map.putIfAbsent(key, () => []).add(e);
    }
    return map;
  }

  String _formatDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}'.toUpperCase();
  }
}
