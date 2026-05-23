// ── filename: lib/providers/expense_provider.dart ──
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../services/expense_service.dart';
import '../services/notification_bridge_service.dart';
import '../services/notification_parser_service.dart';
import '../services/supabase_service.dart';

/// A single month's spending total used for the trend chart.
class MonthlySpend {
  final int year;
  final int month;
  final double total;
  const MonthlySpend(this.year, this.month, this.total);

  DateTime get dateTime => DateTime(year, month);
}

/// Shared state for expenses — all screens listen to this
class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _service = ExpenseService();
  final Uuid _uuid = const Uuid();
  late final NotificationBridgeService _notificationBridge;

  List<Expense> _expenses = [];
  Map<ExpenseCategory, double> _categoryBreakdown = {};
  Map<String, double> _customCategoryBreakdown = {};
  double _monthlyTotal = 0;
  double _monthlyIncome = 0;
  bool _isLoading = true;

  bool _hasNotificationPermission = false;
  ParsedTransaction? _lastAutoTransaction;

  List<Expense> get expenses => _expenses;
  Map<ExpenseCategory, double> get categoryBreakdown => _categoryBreakdown;
  Map<String, double> get customCategoryBreakdown => _customCategoryBreakdown;
  double get monthlyTotal => _monthlyTotal;
  double get monthlyIncome => _monthlyIncome;
  bool get isLoading => _isLoading;
  bool get hasNotificationPermission => _hasNotificationPermission;
  ParsedTransaction? get lastAutoTransaction => _lastAutoTransaction;

  // ── Analytics Getters ─────────────────────────────────────────────────────

  /// Monthly totals for the last [months] calendar months (oldest first).
  List<MonthlySpend> monthlyTrend({int months = 6}) {
    final now = DateTime.now();
    final result = <MonthlySpend>[];
    for (int i = months - 1; i >= 0; i--) {
      int m = now.month - i;
      int y = now.year;
      while (m <= 0) {
        m += 12;
        y -= 1;
      }
      final total = _expenses
          .where((e) => e.date.month == m && e.date.year == y)
          .fold(0.0, (s, e) => s + e.amount);
      result.add(MonthlySpend(y, m, total));
    }
    return result;
  }

  /// Average daily spending this month (total / days passed).
  double get dailyAverage {
    final daysPassed = DateTime.now().day;
    return daysPassed > 0 ? _monthlyTotal / daysPassed : 0.0;
  }

  /// Remaining days in the current month.
  int get remainingDaysInMonth {
    final now = DateTime.now();
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    return lastDay - now.day;
  }

  /// How much is safe to spend per day given a total remaining budget.
  /// Returns null if no budget provided or nothing remaining.
  double? safeToSpendToday(double remainingBudget) {
    final days = remainingDaysInMonth + 1; // include today
    if (days <= 0 || remainingBudget <= 0) return 0;
    return remainingBudget / days;
  }

  ExpenseProvider() {
    _initNotificationListener();
    if (SupabaseService.client.auth.currentUser != null) loadData();
    SupabaseService.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedIn ||
          event.event == AuthChangeEvent.initialSession) {
        loadData();
      } else if (event.event == AuthChangeEvent.signedOut) {
        reset();
      }
    });
  }

  void reset() {
    _expenses = [];
    _categoryBreakdown = {};
    _customCategoryBreakdown = {};
    _monthlyTotal = 0.0;
    _monthlyIncome = 0.0;
    _isLoading = true;
    _hasNotificationPermission = false;
    _lastAutoTransaction = null;
    notifyListeners();
  }

  // ── Notification Listener ─────────────────────────────────────────────────

  Future<void> _initNotificationListener() async {
    _notificationBridge = NotificationBridgeService(
      onTransaction: _onAutoTransaction,
    );
    _hasNotificationPermission =
        await _notificationBridge.isPermissionGranted();
    notifyListeners();
    if (_hasNotificationPermission) _notificationBridge.startListening();
  }

  /// Returns true if a transaction with same amount+merchant was added
  /// within the last [withinMinutes] minutes (duplicate detection).
  bool _isDuplicate({
    required double amount,
    required String merchant,
    int withinMinutes = 5,
  }) {
    final cutoff = DateTime.now().subtract(Duration(minutes: withinMinutes));
    return _expenses.any((e) =>
        e.amount == amount &&
        e.merchant?.toLowerCase() == merchant.toLowerCase() &&
        e.createdAt.isAfter(cutoff));
  }

  Future<void> _onAutoTransaction(ParsedTransaction parsed) async {
    // Skip duplicates
    if (_isDuplicate(amount: parsed.amount, merchant: parsed.merchant)) {
      return;
    }

    // Skip income — don't log, don't show snackbar
    if (parsed.isIncome) return;

    await addExpense(
      title: parsed.merchant,
      amount: parsed.amount,
      category: parsed.suggestedCategory,
      date: DateTime.now(),
      notes: 'Auto-detected from notification',
      merchant: parsed.merchant,
    );
    _lastAutoTransaction = parsed;
    notifyListeners();
  }

  Future<void> requestNotificationPermission() async =>
      _notificationBridge.requestPermission();

  Future<void> recheckNotificationPermission() async {
    final granted = await _notificationBridge.isPermissionGranted();
    if (granted && !_hasNotificationPermission) {
      _notificationBridge.startListening();
    }
    _hasNotificationPermission = granted;
    notifyListeners();
  }

  void clearLastAutoTransaction() {
    _lastAutoTransaction = null;
    notifyListeners();
  }

  // ── Derived Data ──────────────────────────────────────────────────────────

  void _recomputeDerivedData() {
    final now = DateTime.now();
    final monthly = _expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year);

    _monthlyTotal = monthly
        .where((e) => e.category != ExpenseCategory.income)
        .fold(0.0, (sum, e) => sum + e.amount);

    _monthlyIncome = monthly
        .where((e) => e.category == ExpenseCategory.income)
        .fold(0.0, (sum, e) => sum + e.amount);

    final breakdown = <ExpenseCategory, double>{};
    final customBreakdown = <String, double>{};
    for (final e in monthly) {
      if (e.customCategoryId != null) {
        customBreakdown[e.customCategoryId!] =
            (customBreakdown[e.customCategoryId!] ?? 0) + e.amount;
      } else {
        breakdown[e.category] = (breakdown[e.category] ?? 0) + e.amount;
      }
    }
    _categoryBreakdown = breakdown;
    _customCategoryBreakdown = customBreakdown;
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    _expenses = await _service.getExpenses();
    _recomputeDerivedData();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String? notes,
    String? customCategoryId,
    String? merchant,
  }) async {
    final expenseId = _uuid.v4();
    final optimisticExpense = Expense(
      id: expenseId,
      title: title,
      amount: amount,
      category: category,
      date: date,
      notes: notes,
      customCategoryId: customCategoryId,
      merchant: merchant,
    );

    // Optimistic Update
    _expenses = [optimisticExpense, ..._expenses]
      ..sort((a, b) => b.date.compareTo(a.date));
    _recomputeDerivedData();
    notifyListeners();

    try {
      final newExpense = await _service.addExpense(
        id: expenseId,
        title: title,
        amount: amount,
        category: category,
        date: date,
        notes: notes,
        customCategoryId: customCategoryId,
        merchant: merchant,
      );
      // Replace optimistic item with server-confirmed item just in case
      _expenses = _expenses.map((e) => e.id == expenseId ? newExpense : e).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      _recomputeDerivedData();
      notifyListeners();
    } catch (e) {
      if (e is TimeoutException || e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        debugPrint('Network timeout/lag on addExpense. Keeping optimistic item $expenseId. Error: $e');
        return; // Resolve successfully so UI proceeds!
      }
      // Revert on hard database/validation failure
      _expenses = _expenses.where((e) => e.id != expenseId).toList();
      _recomputeDerivedData();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateExpense(Expense updated) async {
    final oldExpenseIndex = _expenses.indexWhere((e) => e.id == updated.id);
    if (oldExpenseIndex == -1) return;
    final oldExpense = _expenses[oldExpenseIndex];

    // Optimistic Update
    _expenses = _expenses.map((e) => e.id == updated.id ? updated : e).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    _recomputeDerivedData();
    notifyListeners();

    try {
      await _service.updateExpense(updated);
    } catch (e) {
      if (e is TimeoutException || e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        debugPrint('Network timeout/lag on updateExpense. Keeping optimistic update. Error: $e');
        return; // Resolve successfully so UI proceeds!
      }
      // Revert on failure
      _expenses = _expenses.map((e) => e.id == updated.id ? oldExpense : e).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      _recomputeDerivedData();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteExpense(String id) async {
    final deletedIndex = _expenses.indexWhere((e) => e.id == id);
    if (deletedIndex == -1) return;
    final deletedExpense = _expenses[deletedIndex];

    // Optimistic Update
    _expenses = _expenses.where((e) => e.id != id).toList();
    _recomputeDerivedData();
    notifyListeners();

    try {
      await _service.deleteExpense(id);
    } catch (e) {
      if (e is TimeoutException || e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        debugPrint('Network timeout/lag on deleteExpense. Keeping optimistic delete. Error: $e');
        return; // Resolve successfully so UI proceeds!
      }
      // Revert on failure
      _expenses = [..._expenses, deletedExpense]
        ..sort((a, b) => b.date.compareTo(a.date));
      _recomputeDerivedData();
      notifyListeners();
      rethrow;
    }
  }
}
