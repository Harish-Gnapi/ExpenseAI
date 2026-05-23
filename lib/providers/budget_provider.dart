// ── filename: lib/providers/budget_provider.dart ──
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';
import '../services/supabase_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _service = BudgetService();

  List<Budget> _budgets = [];
  bool _isLoading = false;

  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;

  BudgetProvider() {
    // Load if already signed in
    if (SupabaseService.client.auth.currentUser != null) loadBudgets();

    // React to sign-in / sign-out
    SupabaseService.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedIn ||
          event.event == AuthChangeEvent.initialSession) {
        loadBudgets();
      } else if (event.event == AuthChangeEvent.signedOut) {
        reset();
      }
    });
  }

  void reset() {
    _budgets = [];
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadBudgets() async {
    final now = DateTime.now();
    _isLoading = true;
    notifyListeners();
    _budgets =
        await _service.getBudgets(month: now.month, year: now.year);
    _isLoading = false;
    notifyListeners();
  }

  Budget? getBudgetFor(String category) {
    for (final b in _budgets) {
      if (b.category == category) return b;
    }
    return null;
  }

  double getBudgetAmount(String category) =>
      getBudgetFor(category)?.amount ?? 0;

  Future<void> setBudget({
    required String category,
    required double amount,
  }) async {
    final now = DateTime.now();
    final budget = await _service.setBudget(
      category: category,
      amount: amount,
      month: now.month,
      year: now.year,
    );
    if (budget == null) return;

    final idx = _budgets.indexWhere((b) => b.category == category);
    if (idx >= 0) {
      _budgets = List.from(_budgets)..[idx] = budget;
    } else {
      _budgets = [..._budgets, budget];
    }
    notifyListeners();
  }

  Future<void> removeBudget(String category) async {
    final budget = getBudgetFor(category);
    if (budget == null) return;
    await _service.deleteBudget(budget.id);
    _budgets = _budgets.where((b) => b.category != category).toList();
    notifyListeners();
  }
}
